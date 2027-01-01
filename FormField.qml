import QtQuick 2.12
import QtQuick.Controls 2.12

// A name and a line of text to edit.
Item {
    id: field

    property string label: ""
    property alias text: input.text
    property alias inputMethodHints: input.inputMethodHints
    readonly property alias isActive: input.activeFocus

    width: 552
    height: 52

    AppText {
        width: 168
        height: parent.height
        text: field.label
        color: theme.textMuted
        fontSizeMode: Text.HorizontalFit
        minimumPixelSize: 14
    }

    TextField {
        id: input
        x: 176
        width: parent.width - 176
        height: parent.height
        leftPadding: 16
        rightPadding: 16
        color: theme.text
        selectionColor: theme.accent
        selectedTextColor: theme.accentText
        font.family: theme.fontMedium
        font.weight: Font.Medium
        font.pixelSize: theme.body
        verticalAlignment: TextInput.AlignVCenter

        background: Rectangle {
            radius: 14
            color: theme.surface
            border.width: input.activeFocus ? 2 : 1
            border.color: input.activeFocus ? theme.accent : theme.outline
        }
    }
}
