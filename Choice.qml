import QtQuick 2.12

// One of several options. The chosen one has a frame and a check mark.
Rectangle {
    id: choice

    property string text: ""
    property string icon: ""
    property bool isChosen: false
    signal clicked()

    width: 130
    height: 56
    radius: 14
    color: isChosen ? theme.accentSoft : theme.surface
    border.width: isChosen ? 2 : 0
    border.color: theme.accent

    Row {
        anchors.centerIn: parent
        spacing: 8

        Icon {
            anchors.verticalCenter: parent.verticalCenter
            name: choice.isChosen ? "check" : choice.icon
            visible: name !== ""
            color: choice.isChosen ? theme.accent : theme.textMuted
            size: 22
            strokeWidth: 2.5
        }

        AppText {
            text: choice.text
            weight: "medium"
            font.pixelSize: 18
        }
    }

    MouseArea {
        anchors.fill: parent
        onClicked: choice.clicked()
    }
}
