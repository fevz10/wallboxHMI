#ifndef WALLBOXCHARGER_H
#define WALLBOXCHARGER_H

#define CAN_ENABLE
//#define HOST_DEBUG

// The tests replace these values.
#ifndef HMI_FIFO_PATH
    #define HMI_FIFO_PATH "/tmp/myfifo"
#endif
#ifndef HMI_STATUS_PATH
    #define HMI_STATUS_PATH "/tmp/ocpp_status"
#endif
#ifndef HMI_CAN_PLUGIN
    #define HMI_CAN_PLUGIN "socketcan"
#endif
#ifndef HMI_BUZZER_DEVICE
    #define HMI_BUZZER_DEVICE "/dev/ttyS1"
#endif
#ifndef HMI_CONFIG_PATH
    #ifndef HOST_DEBUG
        #define HMI_CONFIG_PATH "/root/config.json"
        #define HMI_DATABASE_PATH "/root/rfid_database.db"
    #else
        #define HMI_CONFIG_PATH "/home/fdereli/config.json"
        #define HMI_DATABASE_PATH "/home/fdereli/rfid_database.db"
    #endif
#endif

#include <QObject>
#include <QNetworkAccessManager>
#include <QNetworkReply>
#include <QNetworkRequest>
#include <QTimer>
#include <QDebug>
#include <QEventLoop>
#include <QDateTime>
#include <QNetworkInterface>
#include <QJsonDocument>
#include <QJsonObject>
#include <QFile>
#include <QFileInfo>
#include <QSaveFile>
#include <QSocketNotifier>
#include <QTextStream>
#include <iostream>
#include <sys/stat.h>
#include <fcntl.h>
#include <unistd.h>

#include <QSqlDatabase>
#include <QSqlQuery>
#include <QSqlError>

#include <QProcess>
#include <QThread>

#ifdef CAN_ENABLE
    #include <QCanBus>
    #include <QCanBusDevice>
    #include <QCanBusFrame>
    #include <QtEndian>
#endif

class WallboxCharger : public QObject
{
    Q_OBJECT

    Q_PROPERTY(int evSoc READ GetSoC NOTIFY notify)
    Q_PROPERTY(QString evVoltage READ GetVoltage NOTIFY notify)
    Q_PROPERTY(QString evCurrent READ GetCurrent NOTIFY notify)
    Q_PROPERTY(quint8 evChargeState READ GetChargeState NOTIFY notify)
    Q_PROPERTY(quint8 evPlugState READ GetPlugState NOTIFY notify)
    Q_PROPERTY(QString evChargeTime READ GetElapsedTime NOTIFY notify)
    Q_PROPERTY(QString evDeliveredEnergy READ GetEnergy NOTIFY notify)
    Q_PROPERTY(qint8 evState READ GetState NOTIFY notify)
    Q_PROPERTY(QString evPower READ GetPower NOTIFY notify)
    Q_PROPERTY(quint8 isRemoteStart READ GetRemoteStart NOTIFY notify)
    Q_PROPERTY(bool isStopRequested READ GetStopRequested NOTIFY notify)
    Q_PROPERTY(QString stationStatus READ GetStationStatus NOTIFY notify)
    Q_PROPERTY(bool isCardCheckedByServer READ GetCardCheckedByServer NOTIFY notify)
    Q_PROPERTY(QString rfidUUID READ GetRFIDUUID NOTIFY notify)
    Q_PROPERTY(QString macAddress READ GetMACaddress NOTIFY notify)
    Q_PROPERTY(QString ipAddress READ GetIPaddress NOTIFY notify)
    Q_PROPERTY(QString cpID READ GetCPID NOTIFY notify)
    Q_PROPERTY(bool autoChargeVal READ GetAutoCharge NOTIFY notify)
    Q_PROPERTY(bool offlineModeVal READ GetOfflineMode NOTIFY notify)
    Q_PROPERTY(QString qrCodeText READ GetQRText NOTIFY notify)
    Q_PROPERTY(QString adminPasswd READ GetAdminPassword NOTIFY notify)
    Q_PROPERTY(QString ocppServerHost READ GetServerHost NOTIFY notify)
    Q_PROPERTY(QString ocppServerPath READ GetServerPath NOTIFY notify)
    Q_PROPERTY(int ocppServerPort READ GetServerPort NOTIFY notify)
    Q_PROPERTY(bool ocppOnline READ isOCPPOnline NOTIFY notify)
    Q_PROPERTY(QString defaultLanguage READ GetDefaultLanguage NOTIFY notify)
    Q_PROPERTY(QString themeName READ GetThemeName NOTIFY notify)
    Q_PROPERTY(bool hasAnimations READ GetAnimations NOTIFY notify)

public:
    explicit WallboxCharger(QObject *parent = nullptr);
    ~WallboxCharger();

    int GetSoC() const { return EVSOC; }
    QString GetVoltage() const { return voltage_str; }
    QString GetCurrent() const { return current_str; }
    QString GetPower() const { return power_str; }
    quint8 GetChargeState() const { return EVChargeState; }
    quint8 GetPlugState() const { return EVPlugState; }
    QString GetElapsedTime() const { return timestamp_str; }
    QString GetEnergy() const { return energy_str; }
    qint8 GetState() const { return EV_STATE; }
    quint8 GetRemoteStart() const { return isRemoteStart; }
    bool GetStopRequested() const { return activeCommand == CommandStop; }
    QString GetStationStatus() const { return stationStatus; }
    bool GetCardCheckedByServer() const { return useCardId && isClientRunning; }
    QString GetRFIDUUID() const { return RFID_uuid; }
    QString GetMACaddress() const { return MACaddr; }
    QString GetIPaddress() const { return IPaddr; }
    QString GetServerHost() const { return serverHost; }
    int GetServerPort() const { return serverPort; }
    QString GetServerPath() const { return serverPath; }
    bool GetOfflineMode() const { return offlineMode; }
    QString GetCPID() const { return CP_ID; }
    QString GetQRText() const { return qrText; }
    bool GetAutoCharge() const { return autoCharge; }
    QString GetAdminPassword() const { return adminPassword; }
    QString GetDefaultLanguage() const { return defaultLanguage; }
    QString GetThemeName() const { return themeName; }
    bool GetAnimations() const { return hasAnimations; }
#ifdef CAN_ENABLE
    bool CAN_Init(void);
#endif
    bool openFifo(void);

public slots:
    bool checkNetworkConnection(void);
    // Tell the charge controller to start or to stop. The start returns false without a cable.
    // The screens follow the real charge state.
    bool startCharge(void);
    void stopCharge(void);
    // The OCPP client runs and its server can be reached.
    bool isOCPPOnline(void) const { return isServerOnline; }
    bool isRFIDTagSuccess(void);
    void getNetworkInfo(void);
    bool jSON_ConfigUpdate(QVariant domain, QVariant port, QVariant path, QVariant cpId, QVariant qrText);
    void jSON_ConfigRead(void);
    // Language of the screen after a session, its colours ("dark" or "light") and if it shows animations.
    bool saveDisplaySettings(QVariant language, QVariant theme, QVariant animations = true);
    bool initializeDatabase(QSqlDatabase &db, const QString &dbPath);
    bool addRFID(const QVariant uid);
    bool searchRFID(const QVariant uid);
    bool deleteRFID(const QVariant uid);
    QStringList listRFID(void);
    void trueRFID(void);
    void wrongRFID(void);
    void buzzerOn(void);
    void buzzerOff(void);
signals:
    void notify();
    void notice(QVariant data);

private slots:
#ifdef CAN_ENABLE
    void CANReceive(void);
#endif
    void onDataAvailable();
    void writeCommandFrame(void);
    void readClientStatus();

private:
    // The values of the CAN message.
    enum Command { CommandIdle = 0, CommandStart = 1, CommandStop = 2 };

    void handleRemoteCommand(const QString &command);
    bool isPlugged(void) const;
    void setCommand(Command command);
    void updateChargeState(uint8_t chargeState, uint8_t plugState);
    bool writeConfig(const QJsonObject &changes);

#ifdef CAN_ENABLE
    QString errorString;
    QCanBusDevice *canDevice = nullptr;
    bool isCommandWritten = true;
#endif
    double EVPresentVoltage = 0;
    double EVPresentCurrent = 0;
    double EVSOC = 0;
    uint8_t EVChargeState = 0;
    uint8_t EVPlugState = 0;
    uint32_t EVElapsedChargeTime = 0;
    double EVDeliveredEnergy = 0;
    int EV_STATE = 0;
    double EVPower = 0;

    QString RFID_uuid = "0000000000";
    QString IPaddr;
    QString MACaddr;

    QString EVElapsedChargeTime_str;
    QString voltage_str, current_str, energy_str, power_str, timestamp_str;

    bool isRemoteStart = false;
    int fifoDescriptor = -1;
    QSocketNotifier *notifier = nullptr;

    Command activeCommand = CommandIdle;
    QTimer commandTimer;
    QTimer buzzerTimer;

    QTimer statusTimer;
    QString stationStatus;
    bool isClientRunning = false;
    bool isServerOnline = false;
    bool useCardId = false;

    const QString configJSONFilename = HMI_CONFIG_PATH;
    QString databasePath = HMI_DATABASE_PATH;

    QString serverHost;
    int serverPort = 0;
    QString serverPath;
    bool offlineMode = false;
    bool autoCharge = false;
    QString qrText;
    QString adminPassword;
    QString CP_ID;
    QString defaultLanguage = "tr";
    QString themeName = "dark";
    bool hasAnimations = true;

    QSqlDatabase db;
};

#endif // WALLBOXCHARGER_H
