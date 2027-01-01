#include "wallboxcharger.h"

#define EV_STATE_CHARGING           14
#define EV_PLUG_CONNECTED           2
#define EV_PLUG_READY               3

// The charge controller gets this message all the time. Its only byte is the command.
#define CAN_ID_COMMAND              0x400
#define COMMAND_INTERVAL_MS         100

// The OCPP client writes its status every 2 seconds.
#define STATUS_INTERVAL_MS          1000
#define STATUS_MAX_AGE_S            10

WallboxCharger::WallboxCharger(QObject *parent) : QObject(parent)
{
    if (!initializeDatabase(db, databasePath))
    {
        qDebug() << "Error!";
    }
    jSON_ConfigRead();

    buzzerTimer.setSingleShot(true);
    connect(&buzzerTimer, &QTimer::timeout, this, &WallboxCharger::buzzerOff);
    connect(&commandTimer, &QTimer::timeout, this, &WallboxCharger::writeCommandFrame);
    connect(&statusTimer, &QTimer::timeout, this, &WallboxCharger::readClientStatus);
    statusTimer.start(STATUS_INTERVAL_MS);
    readClientStatus();

    // The remote commands have to work without the CAN bus as well, and the other way round.
#ifdef CAN_ENABLE
    CAN_Init();
    commandTimer.start(COMMAND_INTERVAL_MS);
#endif
    openFifo();
    getNetworkInfo();
}

WallboxCharger::~WallboxCharger()
{
    delete notifier;
    if (fifoDescriptor >= 0)
    {
        ::close(fifoDescriptor);
    }
#ifdef CAN_ENABLE
    if (canDevice)
    {
        canDevice->disconnectDevice();
        delete canDevice;
    }
#endif
}

bool WallboxCharger::openFifo(void)
{
    struct stat info;

    if ((mkfifo(HMI_FIFO_PATH, 0600) != 0) && (errno != EEXIST))
    {
        qDebug() << "Error: Failed to create FIFO file";
    }
    // O_RDWR: opening does not wait for the OCPP client, and the FIFO does not signal the end of
    // the file again and again after the client has closed it.
    fifoDescriptor = ::open(HMI_FIFO_PATH, O_RDWR | O_NONBLOCK | O_CLOEXEC);
    if ((fifoDescriptor < 0) || (fstat(fifoDescriptor, &info) != 0) || !S_ISFIFO(info.st_mode))
    {
        qDebug() << "Error: Failed to open FIFO file";
        if (fifoDescriptor >= 0)
        {
            ::close(fifoDescriptor);
            fifoDescriptor = -1;
        }
        return false;
    }
    notifier = new QSocketNotifier(fifoDescriptor, QSocketNotifier::Read, this);
    connect(notifier, &QSocketNotifier::activated, this, &WallboxCharger::onDataAvailable);
    return true;
}

void WallboxCharger::onDataAvailable()
{
    char buffer[256];
    const ssize_t length = ::read(fifoDescriptor, buffer, sizeof(buffer));

    if (length > 0)
    {
        // Every command ends with a zero. Several ones can arrive together.
        const QList<QByteArray> commands = QByteArray(buffer, int(length)).split('\0');
        for (const QByteArray &command : commands)
        {
            if (!command.isEmpty())
            {
                handleRemoteCommand(QString::fromLatin1(command));
            }
        }
    }
}

void WallboxCharger::handleRemoteCommand(const QString &command)
{
    qDebug() << "Remote command : " << command;
    if (command == "RemoteStart")
    {
        // The screen starts the charging as soon as the cable is plugged in. The client sends
        // RemoteStop when nobody does that in time.
        if (EVChargeState != EV_STATE_CHARGING)
        {
            isRemoteStart = true;
            emit notify();
        }
    }
    else if (command == "RemoteStop")
    {
        // Does not depend on the screen. A stop without a session must not hit the next one.
        isRemoteStart = false;
        if ((EVChargeState == EV_STATE_CHARGING) || (activeCommand == CommandStart))
        {
            stopCharge();
        }
        emit notify();
    }
    else if (command == "CardRefused")
    {
        wrongRFID();
    }
}

bool WallboxCharger::isPlugged(void) const
{
    return (EVPlugState == EV_PLUG_CONNECTED) || (EVPlugState == EV_PLUG_READY);
}

bool WallboxCharger::startCharge(void)
{
    isRemoteStart = false;
    if (isPlugged())
    {
        setCommand(CommandStart);
    }
    emit notify();
    return isPlugged();
}

void WallboxCharger::stopCharge(void)
{
    if (isPlugged() || (EVChargeState == EV_STATE_CHARGING))
    {
        setCommand(CommandStop);
    }
    emit notify();
}

void WallboxCharger::setCommand(Command command)
{
    if (command != activeCommand)
    {
        activeCommand = command;
        qDebug() << "Command for the charge controller : " << command;
        writeCommandFrame();
    }
}

// The start stays until the session ends, the stop until the cable is removed.
void WallboxCharger::updateChargeState(uint8_t chargeState, uint8_t plugState)
{
    const bool hasEnded = (EVChargeState == EV_STATE_CHARGING) && (chargeState != EV_STATE_CHARGING);

    EVChargeState = chargeState;
    EVPlugState = plugState;
    if (hasEnded && isPlugged())
    {
        setCommand(CommandStop);
    }
    else if (!isPlugged() && (chargeState != EV_STATE_CHARGING))
    {
        setCommand(CommandIdle);
    }
}

void WallboxCharger::writeCommandFrame(void)
{
#ifdef CAN_ENABLE
    const bool isWritten = (canDevice != nullptr) &&
                           canDevice->writeFrame(QCanBusFrame(CAN_ID_COMMAND, QByteArray(1, char(activeCommand))));

    // Not ten times per second.
    if (isWritten != isCommandWritten)
    {
        isCommandWritten = isWritten;
        if (isWritten)
        {
            qDebug() << "The CAN commands are sent.";
        }
        else
        {
            qWarning() << "CAN write error : " << (canDevice ? canDevice->errorString() : errorString);
        }
    }
#endif
}

// The file has one line, for example "Reserved Online".
void WallboxCharger::readClientStatus()
{
    const QFileInfo info(HMI_STATUS_PATH);
    QStringList words;

    if (info.exists() && (qAbs(info.lastModified().secsTo(QDateTime::currentDateTime())) <= STATUS_MAX_AGE_S))
    {
        QFile file(HMI_STATUS_PATH);
        if (file.open(QIODevice::ReadOnly))
        {
            words = QString::fromLatin1(file.read(100)).simplified().split(' ');
        }
    }

    const bool isRunning = (words.size() == 2);
    const QString status = isRunning ? words.at(0) : QString();
    const bool isOnline = isRunning && (words.at(1) == "Online");

    if ((isRunning != isClientRunning) || (status != stationStatus) || (isOnline != isServerOnline))
    {
        isClientRunning = isRunning;
        stationStatus = status;
        isServerOnline = isOnline;
        if (!isRunning)
        {
            // Nobody knows any more who asked for the start.
            isRemoteStart = false;
        }
        emit notify();
    }
}

bool WallboxCharger::isRFIDTagSuccess(void)
{
    if(RFID_uuid.compare("0000000000") == 0)
    {
        return false;
    }
    else
    {
        return true;
    }
}

bool WallboxCharger::checkNetworkConnection(void)
{
    bool retVal = false;
    QNetworkAccessManager nam;
    QNetworkRequest req(QUrl("http://www.google.com"));
    QNetworkReply* reply = nam.get(req);
    QEventLoop loop;
    QTimer timeoutTimer;

    connect(&timeoutTimer, SIGNAL(timeout()), &loop, SLOT(quit()));
    connect(reply, SIGNAL(finished()), &loop, SLOT(quit()));

    timeoutTimer.setSingleShot(true);
    timeoutTimer.start(1000);
    loop.exec();

    if (reply->bytesAvailable())
    {
        retVal = true;
    }

    return retVal;
}

void WallboxCharger::getNetworkInfo(void)
{
    QList<QNetworkInterface> interfaces = QNetworkInterface::allInterfaces();

    foreach (QNetworkInterface iface, interfaces)
    {
        if (iface.name() == "eth0")
        {
            qDebug() << "MAC Address of eth0:" << iface.hardwareAddress();
            MACaddr = iface.hardwareAddress();
            QList<QNetworkAddressEntry> entries = iface.addressEntries();
            foreach (QNetworkAddressEntry entry, entries)
            {
                if (entry.ip().protocol() == QAbstractSocket::IPv4Protocol)
                {
                    qDebug() << "IPv4 Address of eth0:" << entry.ip().toString();
                    IPaddr = entry.ip().toString();
                }
            }
            emit notify();
        }
    }
}

bool WallboxCharger::jSON_ConfigUpdate(QVariant domain, QVariant port, QVariant path, QVariant cpId, QVariant qrText)
{
    bool isNumber = false;
    const int portNumber = port.toString().trimmed().toInt(&isNumber);
    const QString host = domain.toString().trimmed();
    const QString id = cpId.toString().trimmed();

    // The OCPP client does not start with an incomplete configuration.
    if (host.isEmpty() || id.isEmpty() || path.toString().trimmed().isEmpty() ||
        !isNumber || (portNumber < 1) || (portNumber > 65535))
    {
        qDebug() << "Error: The configuration is not valid";
        return false;
    }

    QJsonObject changes;
    changes["OCPP_Server_Host"] = host;
    changes["OCPP_Server_Port"] = portNumber;
    changes["OCPP_Server_Path"] = path.toString().trimmed();
    changes["CP_ID"] = id;
    changes["CP_QRtext"] = qrText.toString();
    return writeConfig(changes);
}

bool WallboxCharger::saveDisplaySettings(QVariant language, QVariant theme, QVariant animations)
{
    const QString code = language.toString().trimmed();
    const QString name = theme.toString().trimmed();

    if (code.isEmpty() || ((name != "dark") && (name != "light")))
    {
        qDebug() << "Error: The display settings are not valid";
        return false;
    }

    QJsonObject changes;
    changes["Language"] = code;
    changes["Theme"] = name;
    changes["Animations"] = animations.toBool();
    return writeConfig(changes);
}

// All other values stay as they are.
bool WallboxCharger::writeConfig(const QJsonObject &changes)
{
    QFile file(configJSONFilename);
    if (!file.open(QIODevice::ReadOnly | QIODevice::Text))
    {
        qDebug() << "Error: Cannot read" << configJSONFilename;
        return false;
    }
    const QJsonDocument jsonDocument = QJsonDocument::fromJson(file.readAll());
    file.close();

    if (!jsonDocument.isObject())
    {
        qDebug() << "Error: The configuration is not valid";
        return false;
    }

    QJsonObject rootObject = jsonDocument.object();
    for (auto change = changes.begin(); change != changes.end(); ++change)
    {
        rootObject[change.key()] = change.value();
    }

    // Replaces the file only after everything has been written.
    QSaveFile newFile(configJSONFilename);
    if (!newFile.open(QIODevice::WriteOnly) || (newFile.write(QJsonDocument(rootObject).toJson()) < 0) ||
        !newFile.commit())
    {
        qDebug() << "Error: Cannot write" << configJSONFilename;
        return false;
    }
    jSON_ConfigRead();
    return true;
}

void WallboxCharger::jSON_ConfigRead()
{
    QString val;
    QFile file;
    file.setFileName(configJSONFilename);
    file.open(QIODevice::ReadOnly | QIODevice::Text);
    val = file.readAll();

    file.close();
    QJsonDocument d = QJsonDocument::fromJson(val.toUtf8());
    QJsonObject rootJSON = d.object();

    QJsonValue ocppServerHostJSON = rootJSON.value(QString("OCPP_Server_Host"));
    qDebug() << "OCPP_Server_Host : " << ocppServerHostJSON.toString();
    serverHost = ocppServerHostJSON.toString();

    QJsonValue ocppServerPortJSON = rootJSON.value(QString("OCPP_Server_Port"));
    qDebug() << "OCPP_Server_Port : " << ocppServerPortJSON.toInt();
    serverPort = ocppServerPortJSON.toInt();

    QJsonValue ocppServerPathJSON = rootJSON.value(QString("OCPP_Server_Path"));
    qDebug() << "OCPP_Server_Path : " << ocppServerPathJSON.toString();
    serverPath = ocppServerPathJSON.toString();

    QJsonValue offlineModeJSON = rootJSON.value(QString("OfflineMode"));
    qDebug() << "OfflineMode : " << offlineModeJSON.toBool();
    offlineMode = offlineModeJSON.toBool();

    QJsonValue autoChargeJSON = rootJSON.value(QString("AutoCharge"));
    qDebug() << "AutoCharge : " << autoChargeJSON.toBool();
    autoCharge = autoChargeJSON.toBool();

    QJsonValue qrTextJSON = rootJSON.value(QString("CP_QRtext"));
    qDebug() << "QR Text : " << qrTextJSON.toString();
    qrText = qrTextJSON.toString();

    QJsonValue adminPasswordJSON = rootJSON.value(QString("AdminPassword"));
    qDebug() << "Admin Password : " << adminPasswordJSON.toString();
    adminPassword = adminPasswordJSON.toString();

    QJsonValue CPIDJSON = rootJSON.value(QString("CP_ID"));
    qDebug() << "CP ID : " << CPIDJSON.toString();
    CP_ID = CPIDJSON.toString();

    useCardId = rootJSON.value(QString("Use_Card_Id")).toBool();

    defaultLanguage = rootJSON.value(QString("Language")).toString("tr");
    themeName = (rootJSON.value(QString("Theme")).toString() == "light") ? "light" : "dark";
    hasAnimations = rootJSON.value(QString("Animations")).toBool(true);

    emit notify();
}

bool WallboxCharger::initializeDatabase(QSqlDatabase &db, const QString &dbPath)
{
    db = QSqlDatabase::addDatabase("QSQLITE"); // Using SQLite as the database
    db.setDatabaseName(dbPath);

    if (!db.open()) {
        qDebug() << "Error: Unable to open database!";
        return false;
    }

    QSqlQuery query;
    QString createTableQuery = "CREATE TABLE IF NOT EXISTS rfid_table ("
                                "id INTEGER PRIMARY KEY AUTOINCREMENT,"
                                "uid TEXT UNIQUE NOT NULL)";

    if (!query.exec(createTableQuery)) {
        qDebug() << "Error creating table:" << query.lastError().text();
        return false;
    }

    return true;
}

bool WallboxCharger::addRFID(const QVariant uid)
{
    QSqlQuery query;
    query.prepare("INSERT INTO rfid_table (uid) VALUES (:uid)");
    query.bindValue(":uid", uid);

    if (!query.exec())
    {
        qDebug() << "Error adding RFID:" << query.lastError().text();
        return false;
    }

    qDebug() << "RFID added successfully!";
    return true;
}

bool WallboxCharger::searchRFID(const QVariant uid)
{
    QSqlQuery query;
    query.prepare("SELECT * FROM rfid_table WHERE uid = :uid");
    query.bindValue(":uid", uid);

    if (!query.exec())
    {
        qDebug() << "Error searching RFID:" << query.lastError().text();
        return false;
    }

    if (query.next())
    {
        qDebug() << "RFID found:" << query.value("uid").toString();
        return true;
    }
    else
    {
        qDebug() << "RFID not found.";
        return false;
    }
}

bool WallboxCharger::deleteRFID(const QVariant uid)
{
    QSqlQuery query;
    query.prepare("DELETE FROM rfid_table WHERE uid = :uid");
    query.bindValue(":uid", uid);

    if (!query.exec())
    {
        qDebug() << "Error deleting RFID:" << query.lastError().text();
        return false;
    }

    qDebug() << "RFID deleted successfully!";
    return true;
}

QStringList WallboxCharger::listRFID(void)
{
    QStringList cards;
    QSqlQuery query;

    if (query.exec("SELECT uid FROM rfid_table ORDER BY id"))
    {
        while (query.next())
        {
            cards += query.value(0).toString();
        }
    }
    return cards;
}

void WallboxCharger::buzzerOff(void)
{
    const char* command = "echo -e -n \"\\x5A\\xA5\\x03\\x03\\x00\\x06\" > " HMI_BUZZER_DEVICE;
    std::system(command);
}

void WallboxCharger::buzzerOn(void)
{
    const char* command = "echo -e -n \"\\x5A\\xA5\\x03\\x03\\xFF\\x05\" > " HMI_BUZZER_DEVICE;
    std::system(command);
}

void WallboxCharger::wrongRFID(void)
{
    // Does not wait, because the charge controller needs its messages.
    if (!buzzerTimer.isActive())
    {
        buzzerOn();
        buzzerTimer.start(1000);
    }
}

void WallboxCharger::trueRFID(void)
{
    buzzerOn();
    QThread::msleep(50);
    buzzerOff();
    QThread::msleep(50);
    buzzerOn();
    QThread::msleep(50);
    buzzerOff();
    QThread::msleep(50);
}

#ifdef CAN_ENABLE

bool WallboxCharger::CAN_Init(void)
{
    canDevice = QCanBus::instance()->createDevice(QStringLiteral(HMI_CAN_PLUGIN), QStringLiteral("can0"), &errorString);
    if(!canDevice)
    {
        qDebug() << "CAN INIT ERROR : " << errorString;
        return false;
    }
    else
    {
        canDevice->connectDevice();
        qDebug() << "CAN INIT OK!";
    }
    connect(canDevice, &QCanBusDevice::framesReceived, this, &WallboxCharger::CANReceive);
    qDebug() << "CAN Receiving Slot is started";
    return true;
}

void WallboxCharger::CANReceive(void)
{
    if(!canDevice)
    {
        return;
    }
    while( canDevice->framesAvailable() )
    {
        const QCanBusFrame frame = canDevice->readFrame();
        quint32 id;
        if( frame.frameType() == QCanBusFrame::DataFrame )
        {
            id = frame.frameId();
            const auto &payload = frame.payload();
            // qDebug() << "Received frame id : " << id;
            switch(id)
            {
            /*
            case 291:
                EVPresentVoltage = (uint16_t)( ( (uint8_t)payload[1] << 8) | (uint8_t)payload[0] );
                EVSOC = (uint16_t)( ( (uint8_t)payload[3] << 8) | (uint8_t)payload[2] );
                EVSOC = mapValue(EVSOC, 0, 4095, 0, 100);
                EVPresentVoltage = mapValue(EVPresentVoltage, 0, 4095, 0, 400);
                EVPresentCurrent = 100.6;
                EVPower = EVPresentVoltage * EVPresentCurrent;
                EVChargeState = payload[4] & 0x01;
                EVPlugState = payload[5] & 0x01;

                EVElapsedChargeTime = 0;
                EVDeliveredEnergy = 1002.5;

                voltage_str = QString::number(EVPresentVoltage, 'f', 2);
                current_str = QString::number(EVPresentCurrent, 'f', 2);
                power_str = QString::number(EVPower/1000, 'f', 2);
                energy_str = QString::number(EVDeliveredEnergy, 'f', 2);
                timestamp_str = QDateTime::fromTime_t(EVElapsedChargeTime).toString("hh:mm:ss");

                emit notify();
                break;
            */
            case 1:
                if (payload.size() >= 5)
                {
                    RFID_uuid = QString::fromLatin1(payload.left(5).toHex()).toUpper();
                }
                emit notify();
                break;
            case 1536:
                if (payload.size() >= 4)
                {
                    updateChargeState((uint8_t)payload[0], ((uint8_t)(payload[3] & 0x38)>>3));
                }
                emit notify();
                break;
            case 1537:
                EVPresentVoltage = ( (uint16_t)( ( (uint8_t)payload[1] << 8) | (uint8_t)payload[0] ) * 0.1 );
                EVPresentCurrent = ( (uint16_t)( ( (uint8_t)payload[3] << 8) | (uint8_t)payload[2] ) * 0.1 ) - 1000;
                EVPower = EVPresentVoltage * EVPresentCurrent;
                voltage_str = QString::number(EVPresentVoltage, 'f', 2);
                current_str = QString::number(EVPresentCurrent, 'f', 2);
                power_str = QString::number(EVPower/1000, 'f', 2);
                emit notify();
                break;
            case 1538:
                EVElapsedChargeTime = (uint32_t)( ((uint8_t)payload[3] << 24) | ((uint8_t)payload[2] << 16) | ((uint8_t)payload[1] << 8) | ((uint8_t)payload[0]) );
                EVDeliveredEnergy = ( (uint32_t)( ((uint8_t)payload[7] << 24) | ((uint8_t)payload[6] << 16) | ((uint8_t)payload[5] << 8) | ((uint8_t)payload[4]) ) * 0.001);
                energy_str = QString::number(EVDeliveredEnergy, 'f', 2);
                // A duration, so the time zone of the station must not change it.
                timestamp_str = QDateTime::fromSecsSinceEpoch(EVElapsedChargeTime, Qt::UTC).toString("hh:mm:ss");
                emit notify();
                break;
            case 353435655:
                EVSOC = payload[2];
                emit notify();
                break;
            }
        }
    }
}

#endif
