# Runs the real screens with a virtual CAN bus: qmake && make && make check
QT += testlib quick serialbus virtualkeyboard sql
CONFIG += c++11 testcase
TARGET = test_hmi
TEMPLATE = app

INCLUDEPATH += ..
SOURCES += test_hmi.cpp ../wallboxcharger.cpp
HEADERS += ../wallboxcharger.h
RESOURCES += ../qml.qrc

DEFINES += HMI_FIFO_PATH=\\\"hmi_fifo\\\" \
    HMI_STATUS_PATH=\\\"ocpp_status\\\" \
    HMI_CONFIG_PATH=\\\"config.json\\\" \
    HMI_DATABASE_PATH=\\\"cards.db\\\" \
    HMI_BUZZER_DEVICE=\\\"buzzer\\\" \
    HMI_CAN_PLUGIN=\\\"virtualcan\\\"
