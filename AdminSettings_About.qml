import QtQuick 2.12

AdminFrame {
    current: "about"

    // The picture has its own dark background.
    Rectangle {
        width: 552
        height: 344
        radius: theme.radius
        color: "#1C1919"

        Image {
            anchors.centerIn: parent
            width: 520
            height: 260
            source: "src/about.png"
            fillMode: Image.PreserveAspectFit
            smooth: true
        }
    }
}
