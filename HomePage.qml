import QtQuick 2.12

AppScreen {
    id: page

    property int clickCount: 0
    readonly property string status: wallboxCharger.stationStatus
    readonly property bool isUnavailable: status === "Unavailable"
    readonly property bool isReserved: status === "Reserved"
    readonly property string language: i18n.language

    // The OCPP server can take the station out of service or reserve it.
    function getMessage() {
        if (wallboxCharger.stationStatus === "Unavailable") {
            return i18n.t("home.unavailable")
        }
        if (wallboxCharger.stationStatus === "Reserved") {
            return i18n.t("home.reserved")
        }
        return i18n.t("home.plug")
    }

    // With animations the car arrives and the plug goes in before the next screen.
    property bool isArriving: false

    function next() {
        if (wallboxCharger.autoChargeVal === true) {
            wallboxCharger.startCharge()
            mainLoader.source = "ChargePreparing.qml"
        } else {
            mainLoader.source = "ChargeStartProcess.qml"
        }
    }

    step: (isUnavailable || isReserved) ? 0 : 1
    scene: isArriving ? "connected" : "idle"
    isSceneDimmed: isUnavailable || isReserved
    onLogoTapped: clickCount = clickCount + 1
    onLanguageChanged: languageTimer.restart()

    Timer {
        interval: 50; running: true; repeat: true
        onTriggered: {
            if (((wallboxCharger.evPlugState === 2) || (wallboxCharger.evPlugState === 3)) &&
                (wallboxCharger.stationStatus !== "Unavailable")) {
                if (theme.hasMotion === false) {
                    page.next()
                } else {
                    page.isArriving = true
                }
            } else {
                page.isArriving = false
            }
        }
    }

    Timer {
        interval: 1500; running: page.isArriving
        onTriggered: page.next()
    }

    // Four taps on the logo within a second open the admin panel.
    Timer {
        interval: 1000; running: true; repeat: true
        onTriggered: {
            if (clickCount > 3) {
                clickCount = 0
                mainLoader.source = "AdminPanelLogin.qml"
            } else {
                clickCount = 0
            }
        }
    }

    // The next driver gets the language of the station again.
    Timer {
        id: languageTimer
        interval: 60000; running: true
        onTriggered: i18n.reset()
    }

    MouseArea {
        width: parent.width
        height: 200
        onClicked: mainLoader.source = "PlugConnect.qml"
    }

    Row {
        anchors.horizontalCenter: parent.horizontalCenter
        y: 206
        height: 36
        spacing: 10
        visible: page.isUnavailable || page.isReserved

        Icon {
            anchors.verticalCenter: parent.verticalCenter
            name: page.isUnavailable ? "blocked" : "reserved"
            color: page.isUnavailable ? theme.danger : theme.warning
            size: 28
        }

        AppText {
            height: parent.height
            text: i18n.t(page.isUnavailable ? "status.unavailable" : "status.reserved")
            color: page.isUnavailable ? theme.danger : theme.warning
            weight: "bold"
        }
    }

    AppText {
        x: 56
        y: (page.isUnavailable || page.isReserved) ? 246 : 212
        width: 640
        height: 96
        text: page.getMessage()
        weight: "bold"
        font.pixelSize: theme.headline
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignTop
        wrapMode: Text.WordWrap
        maximumLineCount: 3
        fontSizeMode: Text.Fit
        minimumPixelSize: 20
        lineHeight: 1.1
    }
}
