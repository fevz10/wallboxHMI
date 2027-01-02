#include <QtTest>
#include <QCanBus>
#include <QCanBusDevice>
#include <QQmlApplicationEngine>
#include <QQmlContext>
#include <QQmlExpression>
#include <QTemporaryDir>

#include "wallboxcharger.h"

#define STATE_IDLE      0
#define STATE_CHARGING  14
#define PLUG_NONE       1
#define PLUG_IN         2
#define PLUG_READY      3

static const char idleFrame[] = "400#00";
static const char startFrame[] = "400#01";
static const char stopFrame[] = "400#02";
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
    void commandIsSentAllTheTime();
    void startNeedsCable();
    void startIsGivenUp();
    void remoteStopWhilePreparing();
    void refusedCardDoesNotBlock();
    void startsWithoutClient();
    void remoteStartWaitsForCable();
    void remoteStartIsCancelled();
    void remoteStopWorksOnEveryScreen_data();
    void remoteStopWorksOnEveryScreen();
    void remoteStopDoesNotHitTheNextSession();
    void localCard();
    void cardIsCheckedByServer();
    void leavesScreensWithoutCable();
    void showsStationStatus();
    void savesDisplaySettings();
    void listsCards();
    void changesLanguage();
    void unknownLanguageIsEnglish();
    void opensAdminPanelWithPassword();
    void keepsAdminPanelClosedWithoutPassword();
    void doesNotLogAdminPassword();
    void cancelStopsTheStart();
    void chargeTimeIgnoresTimeZone();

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
    void expectCommand(const char *frame);
    QString page() const;
    QVariant evaluate(QObject *object, const QString &expression);
    QString message();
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
        {"ChargePointVendor", "Vendor"}};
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

// Nothing else is sent any more, and the message comes about ten times per second.
void TestHmi::expectCommand(const char *frame)
{
    QTRY_VERIFY(!sent.isEmpty() && (sent.last() == frame));
    sent.clear();
    QTest::qWait(1000);
    QCOMPARE(count(frame), sent.size());
    QVERIFY2((sent.size() >= 7) && (sent.size() <= 11), qPrintable(QString::number(sent.size())));
}

QString TestHmi::page() const
{
    return loader->property("source").toUrl().fileName();
}

// Runs JavaScript where the object was created, so the names of its file are known.
QVariant TestHmi::evaluate(QObject *object, const QString &expression)
{
    QQmlExpression script(qmlContext(object), object, expression);
    const QVariant result = script.evaluate();
    if (script.hasError())
    {
        qWarning() << script.error();
    }
    return result;
}

// The text of the home screen.
QString TestHmi::message()
{
    QVariant text;
    QMetaObject::invokeMethod(loader->property("item").value<QObject *>(), "getMessage", Q_RETURN_ARG(QVariant, text));
    return text.toString();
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

void TestHmi::commandIsSentAllTheTime()
{
    startApplication();
    expectCommand(idleFrame);
    setEvse(STATE_IDLE, PLUG_IN);
    expectCommand(idleFrame);
    QVERIFY(charger->startCharge());
    expectCommand(startFrame);
    setEvse(STATE_CHARGING, PLUG_READY);
    expectCommand(startFrame);
    // The car ends the session.
    setEvse(5, PLUG_IN);
    expectCommand(stopFrame);
    setEvse(STATE_IDLE, PLUG_NONE);
    expectCommand(idleFrame);
}

void TestHmi::startNeedsCable()
{
    startApplication();
    QVERIFY(!charger->startCharge());
    charger->stopCharge();
    expectCommand(idleFrame);
    setEvse(STATE_IDLE, PLUG_IN);
    QVERIFY(charger->startCharge());
    setEvse(STATE_IDLE, PLUG_NONE);
    expectCommand(idleFrame);
}

void TestHmi::startIsGivenUp()
{
    startApplication();
    setEvse(STATE_IDLE, PLUG_IN);
    setPage("ChargePreparing.qml");
    COMPARE_PAGE("ChargePreparing.qml");
    QVERIFY(charger->startCharge());
    QObject *item = loader->property("item").value<QObject *>();
    for (QObject *timer : item->findChildren<QObject *>())
    {
        // Do not wait for two minutes.
        if (timer->property("interval").toInt() == 120000)
        {
            timer->setProperty("interval", 200);
        }
    }
    COMPARE_PAGE("PlugDisconnect.qml");
    expectCommand(stopFrame);
}

void TestHmi::remoteStopWhilePreparing()
{
    startApplication();
    setEvse(STATE_IDLE, PLUG_IN);
    QVERIFY(charger->startCharge());
    setPage("ChargePreparing.qml");
    COMPARE_PAGE("ChargePreparing.qml");
    sendCommand("RemoteStop");
    COMPARE_PAGE("PlugDisconnect.qml");
    expectCommand(stopFrame);
}

void TestHmi::refusedCardDoesNotBlock()
{
    startApplication();
    sendCommand("CardRefused");
    QTRY_VERIFY(QFile::exists("buzzer"));
    expectCommand(idleFrame);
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
    expectCommand(startFrame);
    setEvse(STATE_CHARGING, PLUG_READY);
    COMPARE_PAGE("Charging.qml");
    expectCommand(startFrame);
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
    QCOMPARE(count(idleFrame), sent.size());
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
    expectCommand(stopFrame);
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
    expectCommand(startFrame);
    showCard(noCard);
    setEvse(STATE_CHARGING, PLUG_READY);
    COMPARE_PAGE("Charging.qml");
    setPage("ChargeStopProcess.qml");
    showCard("0102030405");
    expectCommand(stopFrame);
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
    QCOMPARE(count(idleFrame), sent.size());
    sendCommand("CardRefused");
    QTRY_VERIFY(QFile::exists("buzzer"));
    QCOMPARE(page(), QString("ChargeStartProcess.qml"));
    sendCommand("RemoteStart");
    COMPARE_PAGE("ChargePreparing.qml");
    expectCommand(startFrame);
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
    QCOMPARE(count(idleFrame), sent.size());
    setStatus("Available Online\n");
    COMPARE_PAGE("ChargePreparing.qml");
    expectCommand(startFrame);
}

void TestHmi::savesDisplaySettings()
{
    startApplication();
    QCOMPARE(charger->GetDefaultLanguage(), QString("tr"));
    QCOMPARE(charger->GetThemeName(), QString("dark"));
    const QJsonObject before = readConfig();
    QVERIFY(!charger->saveDisplaySettings("en", "pink"));
    QVERIFY(!charger->saveDisplaySettings("", "light"));
    QCOMPARE(readConfig(), before);
    QVERIFY(charger->saveDisplaySettings("en", "light"));
    const QJsonObject config = readConfig();
    QCOMPARE(config["Language"].toString(), QString("en"));
    QCOMPARE(config["Theme"].toString(), QString("light"));
    QCOMPARE(config["CP_ID"].toString(), QString("CP1"));
    QCOMPARE(charger->GetDefaultLanguage(), QString("en"));
    QCOMPARE(charger->GetThemeName(), QString("light"));
    // The screen follows the new settings.
    QCOMPARE(message(), QString("Plug the charging cable into your EV to start charging."));
    QCOMPARE(evaluate(engine->rootObjects().first(), "theme.dark").toBool(), false);
    // Animations are on until somebody turns them off.
    QCOMPARE(config["Animations"].toBool(), true);
    QCOMPARE(evaluate(engine->rootObjects().first(), "theme.hasMotion").toBool(), true);
    QVERIFY(charger->saveDisplaySettings("en", "light", false));
    QCOMPARE(readConfig()["Animations"].toBool(), false);
    QCOMPARE(evaluate(engine->rootObjects().first(), "theme.hasMotion").toBool(), false);
}

void TestHmi::listsCards()
{
    startApplication();
    QCOMPARE(charger->listRFID(), QStringList());
    QVERIFY(charger->addRFID("0102030405"));
    QVERIFY(charger->addRFID("0A0B0C0D0E"));
    QCOMPARE(charger->listRFID(), QStringList({"0102030405", "0A0B0C0D0E"}));
    QVERIFY(charger->deleteRFID("0102030405"));
    QCOMPARE(charger->listRFID(), QStringList({"0A0B0C0D0E"}));
}

void TestHmi::changesLanguage()
{
    QObject *window = nullptr;
    startApplication();
    window = engine->rootObjects().first();
    QCOMPARE(message(), QString::fromUtf8("Şarjı başlatmak için şarj kablosunu aracınıza takınız."));
    // Every language has all the texts.
    QCOMPARE(evaluate(window, "(function() { var missing = [];"
                              "  for (var key in Translations.texts) {"
                              "    for (var i = 0; i < i18n.languages.length; i++) {"
                              "      if (!Translations.texts[key][i18n.languages[i].code]) { missing.push(key) } } }"
                              "  return missing.join(' ') })()").toString(), QString());
    evaluate(window, "i18n.language = 'de'");
    QCOMPARE(message(), QString("Stecken Sie das Ladekabel in Ihr Fahrzeug, um den Ladevorgang zu starten."));
    evaluate(window, "i18n.language = 'ru'");
    QVERIFY(message().startsWith(QString::fromUtf8("Подключите")));
    // The next driver gets the language of the station again.
    evaluate(window, "i18n.reset()");
    QCOMPARE(evaluate(window, "i18n.language").toString(), QString("tr"));
}

void TestHmi::unknownLanguageIsEnglish()
{
    writeConfig({{"Language", "xx"}});
    startApplication();
    QCOMPARE(message(), QString("Plug the charging cable into your EV to start charging."));
}

void TestHmi::opensAdminPanelWithPassword()
{
    QObject *item = nullptr;
    startApplication();
    setPage("AdminPanelLogin.qml");
    COMPARE_PAGE("AdminPanelLogin.qml");
    item = loader->property("item").value<QObject *>();
    evaluate(item, "press('1'); press('2'); press('3'); press('5'); press('check')");
    QCOMPARE(page(), QString("AdminPanelLogin.qml"));
    QCOMPARE(item->property("isWrong").toBool(), true);
    // A fifth digit is ignored, and a digit can be taken back.
    evaluate(item, "press('1'); press('2'); press('3'); press('9'); press('9'); press('backspace'); press('4')");
    QCOMPARE(item->property("entry").toString(), QString("1234"));
    evaluate(item, "press('check')");
    COMPARE_PAGE("AdminSettings.qml");
    // Every section can be opened.
    for (const char *name : {"AdminSettings_Information.qml", "AdminSettings_Configs.qml", "AdminSettings_RFID.qml",
                             "AdminSettings_Display.qml", "AdminSettings_About.qml"})
    {
        setPage(name);
        QTRY_VERIFY(loader->property("item").value<QObject *>() != nullptr);
        QCOMPARE(loader->property("status").toInt(), 1);
    }
}

void TestHmi::keepsAdminPanelClosedWithoutPassword()
{
    writeConfig({{"AdminPassword", ""}});
    startApplication();
    setPage("AdminPanelLogin.qml");
    COMPARE_PAGE("AdminPanelLogin.qml");
    QObject *item = loader->property("item").value<QObject *>();
    evaluate(item, "press('check')");
    QCOMPARE(page(), QString("AdminPanelLogin.qml"));
    QCOMPARE(item->property("isWrong").toBool(), true);
}

static QStringList loggedMessages;

static void keepMessage(QtMsgType, const QMessageLogContext &, const QString &text)
{
    loggedMessages.append(text);
}

void TestHmi::doesNotLogAdminPassword()
{
    writeConfig({{"AdminPassword", "7351"}});
    loggedMessages.clear();
    const QtMessageHandler previous = qInstallMessageHandler(keepMessage);
    startApplication();
    charger->jSON_ConfigRead();
    qInstallMessageHandler(previous);
    QVERIFY(!loggedMessages.isEmpty());
    QVERIFY(!loggedMessages.join('\n').contains("7351"));
}

void TestHmi::cancelStopsTheStart()
{
    startApplication();
    setEvse(STATE_IDLE, PLUG_IN);
    QVERIFY(charger->startCharge());
    setPage("ChargePreparing.qml");
    COMPARE_PAGE("ChargePreparing.qml");
    expectCommand(startFrame);
    QObject *button = loader->property("item").value<QObject *>()->findChild<QObject *>("cancelButton");
    QVERIFY(button);
    QVERIFY(QMetaObject::invokeMethod(button, "clicked"));
    COMPARE_PAGE("PlugDisconnect.qml");
    expectCommand(stopFrame);
}

void TestHmi::chargeTimeIgnoresTimeZone()
{
    qputenv("TZ", "Europe/Istanbul");
    tzset();
    startApplication();
    QByteArray payload(8, '\0');
    qToLittleEndian<quint32>(1110, payload.data());
    QTRY_VERIFY(bus->writeFrame(QCanBusFrame(0x602, payload)) &&
                (QTest::qWait(20), charger->GetElapsedTime() == QString("00:18:30")));
}

int main(int argc, char *argv[])
{
    qputenv("QT_QPA_PLATFORM", "offscreen");
    qputenv("QT_QUICK_BACKEND", "software");
    qputenv("QT_IM_MODULE", "qtvirtualkeyboard");     // As in main.cpp, for the keyboard of the admin panel.
    QGuiApplication app(argc, argv);
    qmlRegisterType<WallboxCharger>("com.wallboxcharger", 1, 0, "WallboxCharger");
    TestHmi test;
    return QTest::qExec(&test, argc, argv);
}

#include "test_hmi.moc"
