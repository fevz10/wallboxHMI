import QtQuick 2.12

// A panel above the current screen. A tap next to it closes it.
Rectangle {
    id: sheet

    property string title: ""
    property int panelWidth: 560
    property int panelHeight: 360
    default property alias content: body.data

    function open() {
        visible = true
        closeTimer.restart()
    }

    function close() {
        visible = false
    }

    anchors.fill: parent
    visible: false
    color: theme.scrim

    // Nobody closes it for the next driver.
    Timer {
        id: closeTimer
        interval: 60000
        onTriggered: sheet.close()
    }

    MouseArea {
        anchors.fill: parent
        onClicked: sheet.close()
    }

    Card {
        anchors.centerIn: parent
        width: sheet.panelWidth
        height: sheet.panelHeight

        MouseArea {
            anchors.fill: parent
        }

        AppText {
            x: 28
            y: 20
            height: 48
            text: sheet.title
            weight: "bold"
            font.pixelSize: theme.title
        }

        AppButton {
            anchors.right: parent.right
            anchors.rightMargin: 16
            y: 16
            kind: "secondary"
            icon: "close"
            onClicked: sheet.close()
        }

        Item {
            id: body
            x: 28
            y: 84
            width: parent.width - 56
            height: parent.height - 108
        }
    }
}
