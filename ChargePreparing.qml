import QtQuick 2.12

AppScreen {
    id: page

    step: 3
    scene: "starting"

    actions: AppButton {
        objectName: "cancelButton"
        icon: "close"
        text: i18n.t("action.cancel")
        // The charge controller must not start after the driver has given up.
        onClicked: {
            wallboxCharger.stopCharge()
            mainLoader.source = "PlugDisconnect.qml"
        }
    }

    Timer {
        interval: 100; running: true; repeat: true
        onTriggered: {
            if (wallboxCharger.evChargeState === 14) {
                mainLoader.source = "Charging.qml"
            } else if ((wallboxCharger.evPlugState !== 2) && (wallboxCharger.evPlugState !== 3)) {
                mainLoader.source = "HomePage.qml"
            } else if (wallboxCharger.isStopRequested === true) {
                mainLoader.source = "PlugDisconnect.qml"
            }
        }
    }

    // The charge controller did not start, so the driver can try again.
    Timer {
        interval: 120000; running: true
        onTriggered: wallboxCharger.stopCharge()
    }

    Progress {
        title: i18n.t("preparing")
    }
}
