import QtQuick 2.12

// Text in the font and the colours of the theme. weight: "regular", "medium" or "bold".
Text {
    property string weight: "regular"

    color: theme.text
    font.family: (weight === "bold") ? theme.fontBold : ((weight === "medium") ? theme.fontMedium : theme.fontRegular)
    font.weight: (weight === "bold") ? Font.Bold : ((weight === "medium") ? Font.Medium : Font.Normal)
    font.pixelSize: theme.body
    verticalAlignment: Text.AlignVCenter
}
