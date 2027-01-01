import QtQuick 2.12

// kind: "primary", "danger", "secondary" or "quiet". The button is at least 56 pixels high and wide.
Rectangle {
    id: button

    property string text: ""
    property string icon: ""
    property string kind: "secondary"
    readonly property color foreground: (kind === "primary") ? theme.accentText :
                                        ((kind === "danger") ? theme.dangerText : theme.text)
    signal clicked()

    width: Math.max(56, content.width + 44)
    height: 56
    radius: 28
    color: (kind === "primary") ? theme.accent :
           ((kind === "danger") ? theme.danger : ((kind === "quiet") ? theme.surface : theme.surfaceAlt))
    opacity: enabled ? (mouse.pressed ? 0.8 : 1.0) : 0.4
    scale: mouse.pressed ? 0.94 : 1.0

    // The button gives way under the finger.
    Behavior on scale {
        enabled: theme.hasMotion
        NumberAnimation { duration: 110; easing.type: Easing.OutCubic }
    }

    Row {
        id: content
        anchors.centerIn: parent
        spacing: 10

        Icon {
            anchors.verticalCenter: parent.verticalCenter
            visible: button.icon !== ""
            name: button.icon
            color: button.foreground
            size: 26
        }

        AppText {
            anchors.verticalCenter: parent.verticalCenter
            visible: button.text !== ""
            text: button.text
            color: button.foreground
            weight: "medium"
        }
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        onClicked: button.clicked()
    }
}
