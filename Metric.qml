import QtQuick 2.12

// A measured value without a frame: the name above, the number and its unit below.
Column {
    id: metric

    property string label: ""
    property var value: 0
    property string text: ""                // Shown instead of the number, for example a time
    property string unit: ""
    property int decimals: 2
    property bool isAccent: false
    property bool countsUp: false
    property int size: 34
    property int delay: 0                   // The values of a screen appear one after the other

    spacing: 2

    SequentialAnimation {
        running: theme.hasMotion
        PropertyAction { target: metric; property: "opacity"; value: 0 }
        PauseAnimation { duration: metric.delay }
        NumberAnimation { target: metric; property: "opacity"; to: 1; duration: 320 }
    }

    AppText {
        text: metric.label
        color: theme.textMuted
        weight: "medium"
        font.pixelSize: theme.caption
    }

    Row {
        spacing: 6

        AnimatedNumber {
            id: number
            visible: metric.text === ""
            value: metric.value
            decimals: metric.decimals
            countsUp: metric.countsUp
            color: metric.isAccent ? theme.accent : theme.text
            weight: "bold"
            font.pixelSize: metric.size
        }

        AppText {
            id: plain
            visible: metric.text !== ""
            text: metric.text
            weight: "bold"
            font.pixelSize: metric.size
        }

        AppText {
            anchors.baseline: (metric.text === "") ? number.baseline : plain.baseline
            text: metric.unit
            color: theme.textMuted
            weight: "medium"
            font.pixelSize: Math.round(metric.size * 0.55)
        }
    }
}
