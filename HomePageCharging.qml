import QtQuick 2.12

// The quiet view of a running session. A tap shows all values.
AppScreen {
    id: page

    step: 3
    scene: "charging"

    Timer {
        interval: 100; running: true; repeat: true
        onTriggered: {
            if (wallboxCharger.evChargeState !== 14) {
                mainLoader.source = "PlugDisconnect.qml"
            }
        }
    }

    Row {
        anchors.horizontalCenter: parent.horizontalCenter
        y: 204
        spacing: 6

        AnimatedNumber {
            id: soc
            value: wallboxCharger.evSoc
            decimals: 0
            weight: "bold"
            font.pixelSize: 104
            height: 112
        }

        AppText {
            anchors.baseline: soc.baseline
            text: "%"
            color: theme.textMuted
            weight: "bold"
            font.pixelSize: 48
        }
    }

    Row {
        anchors.horizontalCenter: parent.horizontalCenter
        y: 314
        spacing: 12

        Dots {
            anchors.verticalCenter: parent.verticalCenter
            size: 8
        }

        AppText {
            text: i18n.t("charging") + "  ·  " + wallboxCharger.evPower + " kW"
            color: theme.accent
            weight: "medium"
        }
    }

    MouseArea {
        anchors.fill: parent
        onClicked: mainLoader.source = "Charging.qml"
    }
}
