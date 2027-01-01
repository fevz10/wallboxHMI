import QtQuick 2.12

// Three dots that light up one after the other. Only the opacity changes, which is cheap without a GPU.
Row {
    id: dots

    property color color: theme.accent
    property int size: 14

    spacing: size

    Repeater {
        model: 3

        Rectangle {
            width: dots.size
            height: dots.size
            radius: dots.size / 2
            color: dots.color
            opacity: 0.25

            SequentialAnimation on opacity {
                loops: Animation.Infinite
                PauseAnimation { duration: index * 250 }
                NumberAnimation { to: 1.0; duration: 250 }
                NumberAnimation { to: 0.25; duration: 500 }
                PauseAnimation { duration: (2 - index) * 250 + 250 }
            }
        }
    }
}
