import QtQuick 2.12

// A connection in the status bar. Without it the icon is crossed out in the warning colour.
Item {
    id: status

    property string icon: ""
    property bool isOk: false

    width: 28
    height: 28

    Icon {
        anchors.centerIn: parent
        name: status.icon
        size: 22
        color: status.isOk ? theme.textMuted : theme.warning
    }

    Rectangle {
        anchors.centerIn: parent
        visible: !status.isOk
        width: 30
        height: 3
        radius: 1.5
        rotation: 45
        color: theme.warning
        border.width: 0
    }
}
