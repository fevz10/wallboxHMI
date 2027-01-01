import QtQuick 2.12

Rectangle {
    width: 800
    height: 480
    color: theme.background

    Timer {
        interval: 5000; running: true
        onTriggered: mainLoader.source = "HomePage.qml"
    }

    Image {
        id: logo
        anchors.horizontalCenter: parent.horizontalCenter
        y: 120
        width: 104
        height: 140
        source: "src/logo.png"
        fillMode: Image.PreserveAspectFit
        smooth: true

        ParallelAnimation {
            running: theme.hasMotion
            NumberAnimation { target: logo; property: "opacity"; from: 0; to: 1; duration: 600 }
            NumberAnimation { target: logo; property: "scale"; from: 0.85; to: 1; duration: 800; easing.type: Easing.OutCubic }
        }
    }

    AppText {
        anchors.horizontalCenter: parent.horizontalCenter
        y: 296
        text: i18n.t("boot")
        weight: "medium"
        font.pixelSize: theme.title
    }

    Dots {
        anchors.horizontalCenter: parent.horizontalCenter
        y: 356
    }
}
