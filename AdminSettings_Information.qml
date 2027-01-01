import QtQuick 2.12

AdminFrame {
    current: "information"

    Component.onCompleted: {
        wallboxCharger.jSON_ConfigRead()
        wallboxCharger.getNetworkInfo()
    }

    Card {
        width: 552
        height: 344

        Column {
            x: 24
            y: 16

            InfoRow {
                label: i18n.t("info.id")
                value: wallboxCharger.cpID
            }

            InfoRow {
                label: i18n.t("info.ip")
                value: wallboxCharger.ipAddress
            }

            InfoRow {
                label: i18n.t("info.mac")
                value: wallboxCharger.macAddress
            }

            InfoRow {
                label: i18n.t("info.server")
                value: (wallboxCharger.ocppServerHost === "") ? "" :
                       (wallboxCharger.ocppServerHost + ":" + wallboxCharger.ocppServerPort + wallboxCharger.ocppServerPath)
            }

            InfoRow {
                label: i18n.t("info.connection")
                value: i18n.t(wallboxCharger.ocppOnline ? "online" : "offline")
            }

            InfoRow {
                label: i18n.t("info.status")
                value: (wallboxCharger.stationStatus === "Unavailable") ? i18n.t("status.unavailable") :
                       ((wallboxCharger.stationStatus === "Reserved") ? i18n.t("status.reserved") :
                        ((wallboxCharger.stationStatus === "Available") ? i18n.t("status.available") : wallboxCharger.stationStatus))
                hasLine: false
            }
        }
    }
}
