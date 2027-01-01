import QtQuick 2.12

AppScreen {
    id: page

    step: 2

    actions: AppButton {
        icon: "close"
        text: i18n.t("action.cancel")
        onClicked: mainLoader.source = "PlugDisconnect.qml"
    }

    Timer {
        interval: 100; running: true; repeat: true
        onTriggered: {
            // With Use_Card_Id the OCPP client asks the server and answers with RemoteStart.
            if ((wallboxCharger.isCardCheckedByServer === false) && (wallboxCharger.isRFIDTagSuccess() === true)) {
                if (wallboxCharger.searchRFID(wallboxCharger.rfidUUID) === true) {
                    wallboxCharger.trueRFID()
                    wallboxCharger.startCharge()
                    mainLoader.source = "ChargePreparing.qml"
                } else {
                    wallboxCharger.wrongRFID()
                }
            }
        }
    }

    Timer {
        interval: 100; running: true; repeat: true
        onTriggered: {
            if (wallboxCharger.evChargeState === 14) {
                mainLoader.source = "Charging.qml"
            } else if ((wallboxCharger.evPlugState !== 2) && (wallboxCharger.evPlugState !== 3)) {
                mainLoader.source = "HomePage.qml"
            } else if (wallboxCharger.isRemoteStart === 1) {
                wallboxCharger.startCharge()
                mainLoader.source = "ChargePreparing.qml"
            }
        }
    }

    AppText {
        y: 4
        width: parent.width
        height: 48
        text: i18n.t("auth.start")
        weight: "bold"
        font.pixelSize: theme.title
    }

    AuthCards {
        y: 64
    }
}
