import QtQuick 2.12
import "Icons.js" as Icons

// An outline icon in any colour. The names are listed in Icons.js.
Image {
    property string name: ""
    property color color: theme.text
    property int size: 24
    property real strokeWidth: 2

    width: size
    height: size
    sourceSize.width: size
    sourceSize.height: size
    source: (name === "") ? "" : Icons.source(name, color, strokeWidth)
}
