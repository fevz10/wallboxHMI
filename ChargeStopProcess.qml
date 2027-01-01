import QtQuick 2.12

AppScreen {
    id: page

    step: 3
    scene: isStopping ? "connected" : ""

    property bool isStopping: false

    actions: AppButton {
        icon: "back"
        text: i18n.t("action.back")
        onClicked: mainLoader.source = "Charging.qml"
    }

    Timer {
        interval: 100; running: true; repeat: true
        onTriggered: {
            if (wallboxCharger.evChargeState !== 14) {
                mainLoader.source = "PlugDisconnect.qml"
            }
        }
    }

    // The charge controller did not stop, so the driver can try again.
    Timer {
        interval: 10000; running: isStopping
        onTriggered: isStopping = false
    }

    Timer {
        interval: 100; running: true; repeat: true
        onTriggered: {
            if ((isStopping === false) && (wallboxCharger.isRFIDTagSuccess() === true)) {
                if (wallboxCharger.searchRFID(wallboxCharger.rfidUUID) === true) {
                    wallboxCharger.trueRFID()
                    wallboxCharger.stopCharge()
                    isStopping = true
                } else if (wallboxCharger.isCardCheckedByServer === false) {
                    wallboxCharger.wrongRFID()
                }
            }
        }
    }

    AppText {
        y: 4
        width: parent.width
        height: 48
        visible: !page.isStopping
        text: i18n.t("auth.stop")
        weight: "bold"
        font.pixelSize: theme.title
    }

    AuthCards {
        y: 64
        visible: !page.isStopping
    }

    Progress {
        visible: page.isStopping
        title: i18n.t("stopping")
    }
}
