import QtQuick 2.12

// "Please wait" below the scene of the station and the car.
Item {
    property string title: ""
    property string text: i18n.t("wait")

    width: 752
    height: 344

    AppText {
        y: 212
        width: parent.width
        height: 44
        text: parent.title
        weight: "bold"
        font.pixelSize: theme.headline
        horizontalAlignment: Text.AlignHCenter
        fontSizeMode: Text.HorizontalFit
        minimumPixelSize: 22
    }

    Row {
        anchors.horizontalCenter: parent.horizontalCenter
        y: 264
        spacing: 14

        AppText {
            text: parent.parent.text
            color: theme.textMuted
        }

        Dots {
            anchors.verticalCenter: parent.verticalCenter
            size: 10
        }
    }
}
