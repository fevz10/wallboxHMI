import QtQuick 2.12

// A number that moves to its new value instead of jumping. "value" can be the text of the backend.
AppText {
    id: number

    property var value: 0
    property int decimals: 2
    property bool countsUp: false           // Starts at zero when the screen opens
    property real shown: countsUp ? 0 : target
    readonly property real target: isNaN(parseFloat(value)) ? 0 : parseFloat(value)

    text: shown.toFixed(decimals)
    onTargetChanged: shown = target
    Component.onCompleted: shown = target

    Behavior on shown {
        enabled: theme.hasMotion
        NumberAnimation { duration: number.countsUp ? 900 : 500; easing.type: Easing.OutCubic }
    }
}
