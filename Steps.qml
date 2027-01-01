import QtQuick 2.12

// Where the driver is: 1 plug in, 2 identify, 3 charge, 4 unplug. Only the current step has its name.
// Every screen has its own status bar, so the bar starts at the step of the screen before and moves on.
Row {
    id: steps

    property int current: 0
    property int shown: theme.hasMotion ? stage.lastStep : current

    function follow() {
        shown = current
        stage.lastStep = current
    }

    spacing: 6
    opacity: (current > 0) ? 1 : 0
    onCurrentChanged: follow()
    Component.onCompleted: follow()

    Repeater {
        model: 4

        Row {
            readonly property int number: index + 1
            readonly property bool isDone: number < steps.shown
            readonly property bool isCurrent: number === steps.shown

            anchors.verticalCenter: parent.verticalCenter
            spacing: 6

            Rectangle {
                anchors.verticalCenter: parent.verticalCenter
                visible: index > 0
                width: 22
                height: 3
                radius: 1.5
                color: (number <= steps.shown) ? theme.accent : theme.outline

                Behavior on color {
                    enabled: theme.hasMotion
                    ColorAnimation { duration: 300 }
                }
            }

            Rectangle {
                anchors.verticalCenter: parent.verticalCenter
                width: isCurrent ? (label.width + 52) : 30
                height: 30
                radius: 15
                color: isCurrent ? theme.accent : (isDone ? theme.accentSoft : theme.background)
                border.width: (isCurrent || isDone) ? 0 : 2
                border.color: theme.outline
                clip: true

                Behavior on width {
                    enabled: theme.hasMotion
                    NumberAnimation { duration: 350; easing.type: Easing.OutCubic }
                }

                Behavior on color {
                    enabled: theme.hasMotion
                    ColorAnimation { duration: 300 }
                }

                Icon {
                    x: 6
                    anchors.verticalCenter: parent.verticalCenter
                    name: "check"
                    color: theme.accent
                    size: 18
                    strokeWidth: 3
                    scale: isDone ? 1 : 0

                    Behavior on scale {
                        enabled: theme.hasMotion
                        NumberAnimation { duration: 350; easing.type: Easing.OutBack }
                    }
                }

                AppText {
                    x: isCurrent ? 12 : 0
                    width: isCurrent ? implicitWidth : 30
                    height: 30
                    visible: !isDone
                    text: number
                    color: isCurrent ? theme.accentText : theme.textMuted
                    weight: "bold"
                    font.pixelSize: theme.caption
                    horizontalAlignment: Text.AlignHCenter
                }

                AppText {
                    id: label
                    x: 32
                    height: 30
                    opacity: isCurrent ? 1 : 0
                    text: i18n.t("step." + number)
                    color: theme.accentText
                    weight: "bold"
                    font.pixelSize: theme.caption

                    Behavior on opacity {
                        enabled: theme.hasMotion
                        NumberAnimation { duration: 300 }
                    }
                }
            }
        }
    }
}
