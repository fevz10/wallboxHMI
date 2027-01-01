import QtQuick 2.12

// The steps of a session, for a driver who taps the picture instead of plugging in.
AppScreen {
    id: page

    step: 1

    actions: AppButton {
        icon: "back"
        text: i18n.t("action.back")
        onClicked: mainLoader.source = "HomePage.qml"
    }

    Timer {
        interval: 50; running: true; repeat: true
        onTriggered: {
            if (((wallboxCharger.evPlugState === 2) || (wallboxCharger.evPlugState === 3)) &&
                (wallboxCharger.stationStatus !== "Unavailable")) {
                if (wallboxCharger.autoChargeVal === true) {
                    wallboxCharger.startCharge()
                    mainLoader.source = "ChargePreparing.qml"
                } else {
                    mainLoader.source = "ChargeStartProcess.qml"
                }
            }
        }
    }

    Timer {
        interval: 15000; running: true; repeat: true
        onTriggered: mainLoader.source = "HomePage.qml"
    }

    AppText {
        y: 4
        height: 48
        text: i18n.t("help.title")
        weight: "bold"
        font.pixelSize: theme.title
    }

    Column {
        y: 68
        width: parent.width
        spacing: 10

        Repeater {
            model: ["help.1", "help.2", "help.3", "help.4"]

            Row {
                id: line
                width: parent.width
                spacing: 18
                opacity: theme.hasMotion ? 0 : 1

                // One line after the other
                SequentialAnimation {
                    running: theme.hasMotion
                    PauseAnimation { duration: 150 + index * 140 }
                    NumberAnimation { target: line; property: "opacity"; to: 1; duration: 300 }
                }

                Rectangle {
                    width: 52
                    height: 52
                    radius: 26
                    color: (index === 0) ? theme.accent : theme.surface

                    AppText {
                        anchors.centerIn: parent
                        text: index + 1
                        color: (index === 0) ? theme.accentText : theme.textMuted
                        weight: "bold"
                        font.pixelSize: 22
                    }
                }

                AppText {
                    width: parent.width - 70
                    height: 52
                    text: i18n.t(modelData)
                    weight: (index === 0) ? "bold" : "regular"
                    font.pixelSize: 22
                    wrapMode: Text.WordWrap
                    maximumLineCount: 2
                    fontSizeMode: Text.Fit
                    minimumPixelSize: 15
                }
            }
        }
    }
}
