#include <QtTest>
#include <QCanBus>
#include <QCanBusDevice>
#include <QQmlApplicationEngine>
#include <QQmlContext>
#include <QTemporaryDir>

#include "wallboxcharger.h"

#define STATE_IDLE      0
#define STATE_CHARGING  14
#define PLUG_NONE       1
#define PLUG_IN         2
#define PLUG_READY      3

static const char startFrame[] = "123#01";
static const char stopFrame[] = "123#02";
static const char noCard[] = "0000000000";

// Every test runs the application in an empty folder. The charge controller, the OCPP client and
// the card reader are played by the test.
class TestHmi : public QObject
{
    Q_OBJECT

private slots:
    void init();
    void cleanup();

    void savesConfiguration();
    void refusesWrongConfiguration_data();
    void refusesWrongConfiguration();
    void readsFrames_data();
    void readsFrames();
    void startsWithoutClient();
    void remoteStartWaitsForCable();
    void remoteStartIsCancelled();
    void remoteStopWorksOnEveryScreen_data();
    void remoteStopWorksOnEveryScreen();
    void remoteStopDoesNotHitTheNextSession();
    void stopIsRepeated();
    void noCommandWithoutFrame();
    void localCard();
    void cardIsCheckedByServer();
    void leavesScreensWithoutCable();
    void showsStationStatus();

private:
    void writeFile(const QString &name, const QByteArray &text);
    void writeConfig(const QJsonObject &changes = QJsonObject());
    QJsonObject readConfig();
    void startApplication();
    void setEvse(int charge, int plug);
    void showCard(const QByteArray &id);
    void sendCommand(const char *command);
    void setStatus(const char *status) { writeFile("ocpp_status", status); }
    int count(const char *frame);
    QString page() const;
    void setPage(const char *name) { loader->setProperty("source", QUrl(QString("qrc:/") + name)); }
    void startSession();

    QScopedPointer<QTemporaryDir> folder;
    QScopedPointer<QCanBusDevice> bus;
    QScopedPointer<QQmlApplicationEngine> engine;
    QObject *loader = nullptr;
    WallboxCharger *charger = nullptr;
    QStringList sent;
};

#define COMPARE_PAGE(name) QTRY_COMPARE_WITH_TIMEOUT(page(), QString(name), 3000)

void TestHmi::init()
{
    folder.reset(new QTemporaryDir);
    QVERIFY(QDir::setCurrent(folder->path()));
    sent.clear();
    writeConfig();
    QString error;
    bus.reset(QCanBus::instance()->createDevice("virtualcan", "can0", &error));
    QVERIFY2(bus, qPrintable(error));
    QVERIFY(bus->connectDevice());
    QTRY_COMPARE(bus->state(), QCanBusDevice::ConnectedState);
    connect(bus.data(), &QCanBusDevice::framesReceived, this, [this]() {
        for (const QCanBusFrame &frame : bus->readAllFrames())
        {
            sent += QString("%1#%2").arg(frame.frameId(), frame.hasExtendedFrameFormat() ? 8 : 3, 16, QChar('0'))
                        .arg(QString::fromLatin1(frame.payload().toHex())).toUpper();
        }
    });
}

void TestHmi::cleanup()
{
    engine.reset();
    bus.reset();
    QDir::setCurrent("/");
    QSqlDatabase::removeDatabase(QLatin1String(QSqlDatabase::defaultConnection));
}

void TestHmi::writeFile(const QString &name, const QByteArray &text)
{
    QFile file(name);
    QVERIFY(file.open(QIODevice::WriteOnly));
    QCOMPARE(file.write(text), qint64(text.size()));
}

void TestHmi::writeConfig(const QJsonObject &changes)
{
    QJsonObject config{
        {"OCPP_Server_Host", "host.example"}, {"OCPP_Server_Port", 9000}, {"OCPP_Server_Path", "/ocpp/"},
        {"CP_ID", "CP1"}, {"CP_QRtext", "QR"}, {"AdminPassword", "1234"}, {"AutoCharge", false},
        {"ChargePointVendor", "Vendor"}, {"CAN_Start_Frame", startFrame}, {"CAN_Stop_Frame", stopFrame}};
    for (auto i = changes.begin(); i != changes.end(); ++i)
    {
        config[i.key()] = i.value();
    }
    writeFile("config.json", QJsonDocument(config).toJson());
}

QJsonObject TestHmi::readConfig()
{
    QFile file("config.json");
    return file.open(QIODevice::ReadOnly) ? QJsonDocument::fromJson(file.readAll()).object() : QJsonObject();
}

void TestHmi::startApplication()
{
    engine.reset(new QQmlApplicationEngine(QUrl("qrc:/main.qml")));
    QVERIFY(!engine->rootObjects().isEmpty());
    charger = engine->rootObjects().first()->findChild<WallboxCharger *>();
    QVERIFY(charger);
    for (QObject *object : engine->rootObjects().first()->findChildren<QObject *>())
    {
        if (QString(object->metaObject()->className()) == "QQuickLoader")
        {
            loader = object;
        }
    }
    QVERIFY(loader);
    setEvse(STATE_IDLE, PLUG_NONE);
    showCard(noCard);
    setPage("HomePage.qml");
    COMPARE_PAGE("HomePage.qml");
}

void TestHmi::setEvse(int charge, int plug)
{
    QByteArray payload(8, '\0');
    payload[0] = char(charge);
    payload[3] = char(plug << 3);
    // The connection of the virtual bus needs a moment after the start.
    QTRY_VERIFY(bus->writeFrame(QCanBusFrame(0x600, payload)) &&
                (QTest::qWait(20), charger->GetChargeState() == charge) && (charger->GetPlugState() == plug));
}

void TestHmi::showCard(const QByteArray &id)
{
    QTRY_VERIFY(bus->writeFrame(QCanBusFrame(0x001, QByteArray::fromHex(id))) &&
                (QTest::qWait(20), charger->GetRFIDUUID() == QString(id)));
}

// Exactly as the OCPP client does it.
void TestHmi::sendCommand(const char *command)
{
    const int fifo = ::open("hmi_fifo", O_WRONLY | O_NONBLOCK);
    QVERIFY(fifo >= 0);
    QCOMPARE(::write(fifo, command, strlen(command) + 1), ssize_t(strlen(command) + 1));
    ::close(fifo);
}

int TestHmi::count(const char *frame)
{
    return sent.count(QString(frame));
}

QString TestHmi::page() const
{
    return loader->property("source").toUrl().fileName();
}

void TestHmi::startSession()
{
    setEvse(STATE_CHARGING, PLUG_READY);
    setPage("Charging.qml");
    COMPARE_PAGE("Charging.qml");
}

void TestHmi::savesConfiguration()
{
    startApplication();
    QVERIFY(charger->jSON_ConfigUpdate("new.example", "8080", "/new/", "CP2", "New QR"));
    const QJsonObject config = readConfig();
    QCOMPARE(config["OCPP_Server_Host"].toString(), QString("new.example"));
    QCOMPARE(config["OCPP_Server_Port"].toInt(), 8080);
    QCOMPARE(config["OCPP_Server_Path"].toString(), QString("/new/"));
    QCOMPARE(config["CP_ID"].toString(), QString("CP2"));
    QCOMPARE(config["CP_QRtext"].toString(), QString("New QR"));
    QCOMPARE(config["ChargePointVendor"].toString(), QString("Vendor"));
    QCOMPARE(config["CAN_Stop_Frame"].toString(), QString(stopFrame));
    QCOMPARE(charger->GetServerHost(), QString("new.example"));
}

void TestHmi::refusesWrongConfiguration_data()
{
    QTest::addColumn<QString>("host");
    QTest::addColumn<QString>("port");
    QTest::addColumn<QString>("id");
    QTest::newRow("no host") << " " << "80" << "CP1";
    QTest::newRow("no port") << "host" << "" << "CP1";
    QTest::newRow("wrong port") << "host" << "70000" << "CP1";
    QTest::newRow("no id") << "host" << "80" << "";
}

void TestHmi::refusesWrongConfiguration()
{
    QFETCH(QString, host);
    QFETCH(QString, port);
    QFETCH(QString, id);
    const QJsonObject before = readConfig();
    startApplication();
    QVERIFY(!charger->jSON_ConfigUpdate(host, port, "/ocpp/", id, "QR"));
    QCOMPARE(readConfig(), before);
}

void TestHmi::readsFrames_data()
{
    QTest::addColumn<QString>("text");
    QTest::addColumn<bool>("isValid");
    QTest::newRow("11 bits") << "7FF#0102030405060708" << true;
    QTest::newRow("29 bits") << "18FF50E5#AB" << true;
    QTest::newRow("no data") << "123#" << true;
    QTest::newRow("missing") << "" << false;
    QTest::newRow("id too large") << "800#01" << false;
    QTest::newRow("not hexadecimal") << "123#0G" << false;
    QTest::newRow("odd digits") << "123#012" << false;
    QTest::newRow("too long") << "123#010203040506070809" << false;
}

void TestHmi::readsFrames()
{
    QFETCH(QString, text);
    QFETCH(bool, isValid);
    writeConfig({{"CAN_Start_Frame", text}});
    startApplication();
    setEvse(STATE_IDLE, PLUG_IN);
    QCOMPARE(charger->startCharge(), isValid);
    if (isValid)
    {
        QTRY_VERIFY(sent.contains(text));
    }
}

// The FIFO does not exist yet and nobody writes to it.
void TestHmi::startsWithoutClient()
{
    QElapsedTimer timer;
    timer.start();
    startApplication();
    QVERIFY(timer.elapsed() < 5000);
    QVERIFY(QFile::exists("hmi_fifo"));
    QVERIFY(!charger->isOCPPOnline());
    setStatus("Available Online\n");
    QTRY_VERIFY(charger->isOCPPOnline());
    setStatus("Available Offline\n");
    QTRY_VERIFY(!charger->isOCPPOnline());
}

void TestHmi::remoteStartWaitsForCable()
{
    setStatus("Available Online\n");
    startApplication();
    sendCommand("RemoteStart");
    QTest::qWait(1500);
    QCOMPARE(count(startFrame), 0);
    setEvse(STATE_IDLE, PLUG_IN);
    COMPARE_PAGE("ChargePreparing.qml");
    QTRY_COMPARE(count(startFrame), 1);
    setEvse(STATE_CHARGING, PLUG_READY);
    COMPARE_PAGE("Charging.qml");
    QTest::qWait(1500);
    QCOMPARE(count(startFrame), 1);
}

void TestHmi::remoteStartIsCancelled()
{
    setStatus("Available Online\n");
    startApplication();
    sendCommand("RemoteStart");
    QTRY_COMPARE(int(charger->GetRemoteStart()), 1);
    sendCommand("RemoteStop");
    QTRY_COMPARE(int(charger->GetRemoteStart()), 0);
    // The client is gone.
    sendCommand("RemoteStart");
    QTRY_COMPARE(int(charger->GetRemoteStart()), 1);
    QFile::remove("ocpp_status");
    QTRY_COMPARE(int(charger->GetRemoteStart()), 0);
    setEvse(STATE_IDLE, PLUG_IN);
    COMPARE_PAGE("ChargeStartProcess.qml");
    QTest::qWait(500);
    QCOMPARE(page(), QString("ChargeStartProcess.qml"));
    QCOMPARE(sent.size(), 0);
}

void TestHmi::remoteStopWorksOnEveryScreen_data()
{
    QTest::addColumn<QString>("name");
    QTest::newRow("charging") << "Charging.qml";
    QTest::newRow("home") << "HomePageCharging.qml";
    QTest::newRow("stop") << "ChargeStopProcess.qml";
}

void TestHmi::remoteStopWorksOnEveryScreen()
{
    QFETCH(QString, name);
    startApplication();
    startSession();
    setPage(qPrintable(name));
    sendCommand("RemoteStop");
    QTRY_COMPARE(count(stopFrame), 1);
    // The screen shows the truth: the charging goes on until the controller has stopped.
    QCOMPARE(page(), name);
    setEvse(5, PLUG_IN);
    COMPARE_PAGE("PlugDisconnect.qml");
}

void TestHmi::remoteStopDoesNotHitTheNextSession()
{
    startApplication();
    sendCommand("RemoteStop");
    QTest::qWait(300);
    startSession();
    setPage("ChargeStopProcess.qml");
    QTest::qWait(1500);
    QCOMPARE(page(), QString("ChargeStopProcess.qml"));
    QCOMPARE(count(stopFrame), 0);
}

void TestHmi::stopIsRepeated()
{
    startApplication();
    startSession();
    sendCommand("RemoteStop");
    sendCommand("RemoteStop");
    QTRY_COMPARE_WITH_TIMEOUT(count(stopFrame), 3, 4000);
    setEvse(5, PLUG_IN);
    const int number = count(stopFrame);
    QTest::qWait(1500);
    QCOMPARE(count(stopFrame), number);
}

void TestHmi::noCommandWithoutFrame()
{
    writeConfig({{"CAN_Start_Frame", ""}, {"CAN_Stop_Frame", ""}});
    startApplication();
    startSession();
    sendCommand("RemoteStop");
    QTest::qWait(500);
    QCOMPARE(sent.size(), 0);
    QCOMPARE(page(), QString("Charging.qml"));
}

void TestHmi::localCard()
{
    startApplication();
    QVERIFY(charger->addRFID("0102030405"));
    setEvse(STATE_IDLE, PLUG_IN);
    COMPARE_PAGE("ChargeStartProcess.qml");
    showCard("0102030406");
    QTest::qWait(300);
    QCOMPARE(page(), QString("ChargeStartProcess.qml"));
    showCard("0102030405");
    COMPARE_PAGE("ChargePreparing.qml");
    QTRY_COMPARE(count(startFrame), 1);
    showCard(noCard);
    setEvse(STATE_CHARGING, PLUG_READY);
    COMPARE_PAGE("Charging.qml");
    setPage("ChargeStopProcess.qml");
    showCard("0102030405");
    QTRY_COMPARE(count(stopFrame), 1);
    setEvse(5, PLUG_IN);
    COMPARE_PAGE("PlugDisconnect.qml");
}

void TestHmi::cardIsCheckedByServer()
{
    writeConfig({{"Use_Card_Id", true}});
    setStatus("Available Online\n");
    startApplication();
    QVERIFY(charger->addRFID("0102030405"));
    setEvse(STATE_IDLE, PLUG_IN);
    COMPARE_PAGE("ChargeStartProcess.qml");
    showCard("0102030405");
    QTest::qWait(500);
    QCOMPARE(sent.size(), 0);
    sendCommand("CardRefused");
    QTRY_VERIFY(QFile::exists("buzzer"));
    QCOMPARE(page(), QString("ChargeStartProcess.qml"));
    sendCommand("RemoteStart");
    COMPARE_PAGE("ChargePreparing.qml");
    QTRY_COMPARE(count(startFrame), 1);
}

void TestHmi::leavesScreensWithoutCable()
{
    startApplication();
    for (const char *name : {"ChargeStartProcess.qml", "ChargePreparing.qml"})
    {
        setEvse(STATE_IDLE, PLUG_IN);
        setPage(name);
        QTest::qWait(300);
        QCOMPARE(page(), QString(name));
        setEvse(STATE_IDLE, PLUG_NONE);
        COMPARE_PAGE("HomePage.qml");
    }
}

void TestHmi::showsStationStatus()
{
    writeConfig({{"AutoCharge", true}});
    setStatus("Unavailable Online\n");
    startApplication();
    QTRY_COMPARE(charger->GetStationStatus(), QString("Unavailable"));
    setEvse(STATE_IDLE, PLUG_IN);
    QTest::qWait(1200);
    QCOMPARE(page(), QString("HomePage.qml"));
    QObject *item = loader->property("item").value<QObject *>();
    QVariant message;
    QVERIFY(QMetaObject::invokeMethod(item, "getMessage", Q_RETURN_ARG(QVariant, message)));
    QCOMPARE(message.toString(), QString::fromUtf8("İstasyon şu anda hizmet dışıdır."));
    QCOMPARE(sent.size(), 0);
    setStatus("Available Online\n");
    COMPARE_PAGE("ChargePreparing.qml");
    QTRY_COMPARE(count(startFrame), 1);
}

int main(int argc, char *argv[])
{
    qputenv("QT_QPA_PLATFORM", "offscreen");
    qputenv("QT_QUICK_BACKEND", "software");
    QGuiApplication app(argc, argv);
    qmlRegisterType<WallboxCharger>("com.wallboxcharger", 1, 0, "WallboxCharger");
    TestHmi test;
    return QTest::qExec(&test, argc, argv);
}

#include "test_hmi.moc"
