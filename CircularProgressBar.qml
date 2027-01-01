import QtQuick 2.12

// A ring that fills with "value" from 0 to 100.
Item {
    id: ring

    property int size: 280
    property int lineWidth: 22
    property real value: 0
    property color progressColor: theme.accent
    property color trackColor: theme.surfaceAlt
    property int animationDuration: 1000

    width: size
    height: size

    onValueChanged: canvas.degree = Math.max(0, Math.min(100, value)) / 100 * 360
    onProgressColorChanged: canvas.requestPaint()
    onTrackColorChanged: canvas.requestPaint()

    Canvas {
        id: canvas

        property real degree: 0

        anchors.fill: parent
        antialiasing: true

        onDegreeChanged: requestPaint()

        onPaint: {
            var ctx = getContext("2d")
            var center = ring.size / 2
            var radius = (ring.size - ring.lineWidth) / 2
            var start = -Math.PI / 2

            ctx.reset()
            ctx.lineCap = "round"
            ctx.lineWidth = ring.lineWidth

            ctx.beginPath()
            ctx.arc(center, center, radius, 0, 2 * Math.PI)
            ctx.strokeStyle = ring.trackColor
            ctx.stroke()

            if (degree > 0) {
                ctx.beginPath()
                ctx.arc(center, center, radius, start, start + degree * Math.PI / 180)
                ctx.strokeStyle = ring.progressColor
                ctx.stroke()
            }
        }

        Behavior on degree {
            NumberAnimation { duration: ring.animationDuration }
        }
    }
}
