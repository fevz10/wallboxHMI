import QtQuick 2.12

AppScreen {
    id: page

    step: 3
    scene: "charging"

    actions: AppButton {
        kind: "danger"
        icon: "blocked"
        text: i18n.t("action.stop")
        onClicked: mainLoader.source = "ChargeStopProcess.qml"
    }

    Timer {
        interval: 50; running: true; repeat: true
        onTriggered: {
            if (wallboxCharger.evChargeState !== 14) {
                mainLoader.source = "PlugDisconnect.qml"
            }
        }
    }

    Timer {
        interval: 15000; running: true; repeat: true
        onTriggered: mainLoader.source = "HomePageCharging.qml"
    }

    // State of charge
    Row {
        x: 8
        y: 216
        spacing: 4

        AnimatedNumber {
            id: soc
            value: wallboxCharger.evSoc
            decimals: 0
            weight: "bold"
            font.pixelSize: theme.display
            height: 96
        }

        AppText {
            anchors.baseline: soc.baseline
            text: "%"
            color: theme.textMuted
            weight: "bold"
            font.pixelSize: 40
        }
    }

    AppText {
        x: 10
        y: 312
        text: i18n.t("charging")
        color: theme.accent
        weight: "medium"
    }

    Rectangle {
        x: 236
        y: 232
        width: 2
        height: 96
        radius: 1
        color: theme.outline
    }

    Metric {
        x: 268
        y: 226
        label: i18n.t("metric.power")
        value: wallboxCharger.evPower
        unit: "kW"
        isAccent: true
        size: 44
        delay: 80
    }

    AppText {
        x: 268
        y: 308
        text: wallboxCharger.evVoltage + " V  ·  " + wallboxCharger.evCurrent + " A"
        color: theme.textMuted
        font.pixelSize: theme.caption
    }

    Metric {
        x: 452
        y: 236
        label: i18n.t("metric.energy")
        value: wallboxCharger.evDeliveredEnergy
        unit: "kWh"
        delay: 160
    }

    Metric {
        x: 598
        y: 236
        label: i18n.t("metric.time")
        text: wallboxCharger.evChargeTime
        delay: 240
    }
}
