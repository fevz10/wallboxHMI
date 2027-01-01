import QtQuick 2.12

// Rings that grow and fade, to draw the eye to something.
Item {
    id: ripple

    property int size: 120
    property color color: theme.accent

    width: size
    height: size

    Repeater {
        model: theme.hasMotion ? 2 : 1

        Rectangle {
            id: ring
            anchors.centerIn: parent
            width: ripple.size
            height: ripple.size
            radius: ripple.size / 2
            color: "transparent"
            border.width: 3
            border.color: ripple.color
            scale: theme.hasMotion ? 0.3 : 0.7
            opacity: theme.hasMotion ? 0 : 0.5

            SequentialAnimation {
                running: theme.hasMotion && ripple.visible
                loops: Animation.Infinite

                PauseAnimation { duration: index * 900 }
                ParallelAnimation {
                    NumberAnimation { target: ring; property: "scale"; from: 0.3; to: 1.0; duration: 1800; easing.type: Easing.OutCubic }
                    SequentialAnimation {
                        NumberAnimation { target: ring; property: "opacity"; from: 0; to: 0.7; duration: 300 }
                        NumberAnimation { target: ring; property: "opacity"; to: 0; duration: 1500 }
                    }
                }
                PauseAnimation { duration: (1 - index) * 900 }
            }
        }
    }
}
