import QtQuick 2.12

// A name on the left and its value on the right, with a line below.
Item {
    property string label: ""
    property string value: ""
    property bool hasLine: true

    width: 504
    height: 52

    AppText {
        height: parent.height
        text: label
        color: theme.textMuted
    }

    AppText {
        anchors.right: parent.right
        width: 320
        height: parent.height
        text: (value === "") ? "–" : value
        weight: "medium"
        horizontalAlignment: Text.AlignRight
        fontSizeMode: Text.HorizontalFit
        minimumPixelSize: 13
        elide: Text.ElideMiddle
    }

    Rectangle {
        anchors.bottom: parent.bottom
        width: parent.width
        height: 1
        color: theme.outline
        visible: hasLine
    }
}
