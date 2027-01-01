import QtQuick 2.12

AppScreen {
    id: page

    // The charge controller keeps the values of the last session until the next one.
    readonly property bool hasSummary: parseFloat(wallboxCharger.evDeliveredEnergy) > 0

    step: 4
    scene: hasSummary ? "done" : "connected"

    actions: AppButton {
        icon: "home"
        text: i18n.t("action.home")
        onClicked: mainLoader.source = "HomePage.qml"
    }

    Timer {
        interval: 50; running: true; repeat: true
        onTriggered: {
            if ((wallboxCharger.evPlugState !== 2) && (wallboxCharger.evPlugState !== 3)) {
                mainLoader.source = "HomePage.qml"
            }
        }
    }

    Column {
        x: page.hasSummary ? 8 : 56
        y: page.hasSummary ? 214 : 220
        width: page.hasSummary ? 400 : 640
        spacing: 6

        AppText {
            width: parent.width
            visible: page.hasSummary
            text: i18n.t("done")
            color: theme.accent
            weight: "bold"
            font.pixelSize: theme.body
        }

        AppText {
            width: parent.width
            text: i18n.t("plug.disconnect")
            weight: "bold"
            font.pixelSize: page.hasSummary ? theme.title : theme.headline
            horizontalAlignment: page.hasSummary ? Text.AlignLeft : Text.AlignHCenter
            wrapMode: Text.WordWrap
            maximumLineCount: 3
            lineHeight: 1.1
        }
    }

    Metric {
        x: 452
        y: 236
        visible: page.hasSummary
        label: i18n.t("metric.energy")
        value: wallboxCharger.evDeliveredEnergy
        unit: "kWh"
        isAccent: true
        countsUp: true
        delay: 500
    }

    Metric {
        x: 598
        y: 236
        visible: page.hasSummary
        label: i18n.t("metric.time")
        text: wallboxCharger.evChargeTime
        delay: 650
    }
}
