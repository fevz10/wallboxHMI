import QtQuick 2.12

// Top of every screen: logo, the steps of a session, network, OCPP server and time.
Item {
    id: bar

    property int step: 0
    property date now: new Date()
    signal logoTapped()

    width: 800
    height: 56

    Timer {
        interval: 1000; running: true; repeat: true
        onTriggered: bar.now = new Date()
    }

    Image {
        x: theme.margin
        anchors.verticalCenter: parent.verticalCenter
        height: 32
        width: 24
        source: "src/logo.png"
        fillMode: Image.PreserveAspectFit
        smooth: true
    }

    MouseArea {
        width: 72
        height: parent.height
        onClicked: bar.logoTapped()
    }

    Steps {
        anchors.centerIn: parent
        current: bar.step
    }

    Row {
        anchors.right: parent.right
        anchors.rightMargin: theme.margin
        anchors.verticalCenter: parent.verticalCenter
        spacing: 8

        StatusIcon {
            anchors.verticalCenter: parent.verticalCenter
            icon: "network"
            isOk: ethernetStatus
        }

        StatusIcon {
            anchors.verticalCenter: parent.verticalCenter
            icon: "cloud"
            isOk: wallboxCharger.ocppOnline
        }

        AppText {
            anchors.verticalCenter: parent.verticalCenter
            leftPadding: 6
            text: Qt.formatTime(bar.now, "HH:mm")
            weight: "bold"
        }
    }
}
