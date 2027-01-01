import QtQuick 2.12
import "Artwork.js" as Artwork

// The station, its cable and the car. There is one scene for all screens (see main.qml), so the car
// arrives once and the cable stays where it is when the screen changes.
// mode: "idle" (the plug waits), "connected", "starting", "charging" or "done".
Item {
    id: scene

    property string mode: "idle"
    property real level: 0                  // State of charge, 0 to 100
    property bool isShown: false            // The current screen has a place for the scene
    property bool isDimmed: false
    property int lastStep: 0                // Step that the status bar showed last, see Steps.qml
    readonly property bool isPlugged: mode !== "idle"
    readonly property bool isFlowing: (mode === "charging") || (mode === "starting")
    readonly property bool isAttached: reach > 0.98
    // Colours of the drawings, see Artwork.js
    readonly property var colors: theme.dark ? {
        body: "#4B5A73", bodyLight: "#7688A6", bodyDark: "#2A3445", glass: "#121821", glassLight: "#2F3D54",
        tyre: "#1B212C", rim: "#AEB9C9", rubber: "#56637A", shell: "#EEF2F7", shellDark: "#AEB8C6",
        screen: "#0A0F17", shadow: 0.45
    } : {
        body: "#B7C2D1", bodyLight: "#DDE4ED", bodyDark: "#8C99AB", glass: "#364254", glassLight: "#6B7A90",
        tyre: "#2A313C", rim: "#E3E8EF", rubber: "#39424F", shell: "#566273", shellDark: "#2F3844",
        screen: "#1F2937", shadow: 0.15
    }
    readonly property color statusColor: isAttached ? (isFlowing ? theme.energy : theme.accent) : theme.textMuted

    // Animated by the states below
    property real carX: 860                 // 350: in front of the station, 860: not on the screen
    property real reach: 0                  // 0: the plug hangs at the station, 1: it is in the car
    property real bob: 0                    // The waiting plug moves a little

    readonly property color rubberColor: colors.rubber

    // "end" is the tip of the CCS-2 plug. The cable hangs from the station (start) to its handle.
    readonly property point start: Qt.point(104, 104)
    readonly property point end: Qt.point(262 + (394 - 262) * reach, 100 + bob + (118 - 100 - bob) * reach)
    readonly property point handle: Qt.point(end.x - 66, end.y + 42)
    readonly property point control1: Qt.point(start.x + 30, start.y + 80)
    readonly property point control2: Qt.point(handle.x - 6, handle.y + 30)

    width: 752
    height: 190
    opacity: isShown ? (isDimmed ? 0.35 : 1.0) : 0.0
    visible: opacity > 0

    Behavior on opacity {
        enabled: theme.hasMotion
        NumberAnimation { duration: 220 }
    }

    states: State {
        name: "plugged"
        when: scene.isPlugged
        PropertyChanges { target: scene; carX: 350; reach: 1 }
    }

    transitions: [
        // The car arrives, then the plug goes into its port.
        Transition {
            to: "plugged"
            enabled: theme.hasMotion
            SequentialAnimation {
                NumberAnimation { target: scene; property: "carX"; duration: 800; easing.type: Easing.OutCubic }
                NumberAnimation { target: scene; property: "reach"; duration: 420; easing.type: Easing.InOutCubic }
                ScriptAction { script: click.restart() }
            }
        },
        // The plug goes back, then the car leaves.
        Transition {
            from: "plugged"
            enabled: theme.hasMotion
            SequentialAnimation {
                NumberAnimation { target: scene; property: "reach"; duration: 350; easing.type: Easing.InOutCubic }
                NumberAnimation { target: scene; property: "carX"; duration: 650; easing.type: Easing.InCubic }
            }
        }
    ]

    SequentialAnimation on bob {
        running: theme.hasMotion && scene.visible && !scene.isPlugged
        loops: Animation.Infinite
        NumberAnimation { to: -5; duration: 900; easing.type: Easing.InOutSine }
        NumberAnimation { to: 0; duration: 900; easing.type: Easing.InOutSine }
    }

    Image {
        x: 22
        y: 6
        width: 92
        height: 170
        sourceSize.width: 92
        sourceSize.height: 170
        source: Artwork.station(scene.colors)

        // Screen of the station
        Icon {
            x: 36
            y: 26
            name: "zap"
            size: 20
            strokeWidth: 2.5
            color: scene.isAttached ? theme.accent : theme.textMuted
        }

        // Lamp: green when a car is connected, blue while energy runs
        Rectangle {
            x: 28
            y: 60
            width: 36
            height: 4
            radius: 2
            color: scene.isFlowing ? theme.energy : theme.accent
            opacity: scene.isAttached ? 1.0 : 0.35

            SequentialAnimation on opacity {
                running: theme.hasMotion && scene.visible && scene.isFlowing
                loops: Animation.Infinite
                NumberAnimation { to: 0.3; duration: 700; easing.type: Easing.InOutSine }
                NumberAnimation { to: 1.0; duration: 700; easing.type: Easing.InOutSine }
            }
        }
    }

    // Ground
    Rectangle {
        x: 130
        y: 170
        width: 610
        height: 2
        radius: 1
        color: scene.colors.bodyDark
        opacity: 0.5
    }

    Item {
        id: car
        x: scene.carX
        y: 28
        width: 390
        height: 150

        Image {
            anchors.fill: parent
            sourceSize.width: 390
            sourceSize.height: 150
            source: Artwork.car(scene.colors)
        }

        // The wheels turn as far as the car moves.
        Repeater {
            model: [98, 296]

            Image {
                x: modelData - 20
                y: 96
                width: 40
                height: 40
                sourceSize.width: 40
                sourceSize.height: 40
                source: Artwork.rim(scene.colors)
                rotation: scene.carX * 2.1
                smooth: true
            }
        }

        // Battery between the wheels
        Rectangle {
            x: 140
            y: 78
            width: 112
            height: 22
            radius: 7
            color: scene.colors.glass
            clip: true

            Rectangle {
                x: 3
                y: 3
                height: parent.height - 6
                width: scene.isAttached ? Math.max(0, (parent.width - 6) * Math.min(100, scene.level) / 100) : 0
                radius: 4
                color: theme.accent
                visible: width > 4
                clip: true

                Behavior on width {
                    enabled: theme.hasMotion
                    NumberAnimation { duration: 800; easing.type: Easing.OutCubic }
                }

                // Light that runs through the battery while it is charged
                Rectangle {
                    id: shine
                    width: 26
                    height: parent.height
                    color: "#FFFFFF"
                    opacity: 0.35
                    visible: theme.hasMotion && scene.visible && (scene.mode === "charging")

                    NumberAnimation on x {
                        running: shine.visible
                        loops: Animation.Infinite
                        from: -30
                        to: 110
                        duration: 1600
                    }
                }
            }
        }

        // Charging port with its open flap
        Rectangle {
            x: 26
            y: 76
            width: 5
            height: 28
            radius: 2
            color: scene.colors.bodyLight
        }

        Rectangle {
            x: 31
            y: 78
            width: 24
            height: 24
            radius: 8
            color: scene.colors.glass
        }
    }

    // Cable, and the energy that runs through it
    Canvas {
        id: cable
        width: parent.width
        height: 210
        antialiasing: true

        property point end: scene.handle
        property color color: scene.rubberColor
        property color coreColor: theme.energy
        property color flowColor: theme.dark ? "#E4F3FF" : "#CFE8FF"
        property real charge: (scene.isFlowing && scene.isAttached) ? 1 : 0     // 1: energy in the cable

        onChargeChanged: requestPaint()
        onCoreColorChanged: requestPaint()

        Behavior on charge {
            enabled: theme.hasMotion
            NumberAnimation { duration: 500 }
        }

        property bool isFlowing: theme.hasMotion && scene.visible && scene.isFlowing && scene.isAttached
        property real phase: 0

        onEndChanged: requestPaint()
        onColorChanged: requestPaint()
        onPhaseChanged: requestPaint()
        onIsFlowingChanged: requestPaint()

        NumberAnimation on phase {
            running: cable.isFlowing
            loops: Animation.Infinite
            from: 0
            to: 1
            duration: 700
        }

        function along(t) {
            var u = 1 - t
            return Qt.point(
                u * u * u * scene.start.x + 3 * u * u * t * scene.control1.x + 3 * u * t * t * scene.control2.x + t * t * t * scene.handle.x,
                u * u * u * scene.start.y + 3 * u * u * t * scene.control1.y + 3 * u * t * t * scene.control2.y + t * t * t * scene.handle.y)
        }

        function trace(ctx) {
            ctx.beginPath()
            ctx.moveTo(scene.start.x, scene.start.y)
            ctx.bezierCurveTo(scene.control1.x, scene.control1.y, scene.control2.x, scene.control2.y, scene.handle.x, scene.handle.y)
            ctx.stroke()
        }

        onPaint: {
            var ctx = getContext("2d")
            ctx.reset()
            ctx.lineCap = "round"
            ctx.lineWidth = 10
            ctx.strokeStyle = cable.color
            trace(ctx)
            if (cable.charge > 0) {
                // The cable glows blue from inside while energy runs through it.
                ctx.globalAlpha = cable.charge
                ctx.lineWidth = 4
                ctx.strokeStyle = cable.coreColor
                trace(ctx)
            }
            if (!cable.isFlowing) {
                return
            }
            // Three short lights run from the station to the car. Each is brightest at its head.
            ctx.lineWidth = 4
            ctx.strokeStyle = cable.flowColor
            for (var light = 0; light < 3; light++) {
                var head = (cable.phase + light) / 3
                for (var part = 0; part < 6; part++) {
                    var from = head - (part + 1) * 0.02
                    var to = head - part * 0.02
                    if (from < 0) {
                        continue
                    }
                    var a = along(from)
                    var b = along(to)
                    ctx.globalAlpha = cable.charge * (1 - part / 6) * Math.min(1, (1 - head) * 8)
                    ctx.beginPath()
                    ctx.moveTo(a.x, a.y)
                    ctx.lineTo(b.x, b.y)
                    ctx.stroke()
                }
            }
        }
    }

    // What fits here: the face of the connector and its name, where the car will stand
    Row {
        x: 380
        y: 40
        spacing: 16
        opacity: scene.isPlugged ? 0 : 1

        Behavior on opacity {
            enabled: theme.hasMotion
            NumberAnimation { duration: 200 }
        }

        Image {
            width: 56
            height: 76
            sourceSize.width: 56
            sourceSize.height: 76
            source: "data:image/svg+xml;utf8," + encodeURIComponent(
                '<svg xmlns="http://www.w3.org/2000/svg" width="56" height="76" viewBox="0 0 56 76" fill="none" stroke="' + theme.textMuted + '" stroke-width="2.5">' +
                '<path d="M12 6 L44 6 A23 23 0 1 1 12 6 Z"/>' +
                '<rect x="7" y="51" width="42" height="22" rx="11"/>' +
                '<g fill="' + theme.textMuted + '" stroke="none">' +
                '<circle cx="21" cy="14" r="3"/><circle cx="35" cy="14" r="3"/>' +
                '<circle cx="14" cy="24" r="3.4"/><circle cx="28" cy="24" r="3.4"/><circle cx="42" cy="24" r="3.4"/>' +
                '<circle cx="21" cy="35" r="3.4"/><circle cx="35" cy="35" r="3.4"/>' +
                '<circle cx="19" cy="62" r="6"/><circle cx="37" cy="62" r="6"/></g></svg>')
        }

        Column {
            anchors.verticalCenter: parent.verticalCenter

            AppText {
                text: theme.connectorName
                weight: "bold"
                font.pixelSize: theme.title
            }

            AppText {
                text: "DC"
                color: theme.textMuted
                weight: "medium"
                font.pixelSize: theme.caption
            }
        }
    }

    // CCS-2 plug at the end of the cable: its tip is at "end", the cable leaves the handle.
    Image {
        x: scene.end.x - 77
        y: scene.end.y - 24
        width: 77
        height: 69
        sourceSize.width: 77
        sourceSize.height: 69
        source: Artwork.plug({
            rubber: scene.colors.rubber, shell: scene.colors.shell, shellDark: scene.colors.shellDark,
            status: scene.statusColor.toString()
        })
    }

    // "Take me": rings around the waiting plug
    Ripple {
        x: scene.end.x - 96
        y: scene.end.y - 46
        size: 116
        visible: scene.visible && (scene.mode === "idle") && !scene.isDimmed
    }

    // The plug clicks into the port
    Rectangle {
        id: ring
        x: scene.end.x - 30
        y: scene.end.y - 30
        width: 60
        height: 60
        radius: 30
        color: "transparent"
        border.width: 3
        border.color: scene.isFlowing ? theme.energy : theme.accent
        opacity: 0

        ParallelAnimation {
            id: click
            NumberAnimation { target: ring; property: "scale"; from: 0.3; to: 1.3; duration: 450; easing.type: Easing.OutCubic }
            NumberAnimation { target: ring; property: "opacity"; from: 0.9; to: 0; duration: 450 }
        }
    }

    // The session has ended
    Rectangle {
        id: badge
        x: car.x + 170
        y: 0
        width: 52
        height: 52
        radius: 26
        color: theme.accent
        visible: scene.mode === "done"

        onVisibleChanged: {
            if (visible && theme.hasMotion) {
                pop.restart()
            } else {
                badge.scale = 1
                mark.progress = 1
            }
        }

        SequentialAnimation {
            id: pop
            PropertyAction { target: mark; property: "progress"; value: 0 }
            NumberAnimation { target: badge; property: "scale"; from: 0; to: 1; duration: 420; easing.type: Easing.OutBack }
            NumberAnimation { target: mark; property: "progress"; from: 0; to: 1; duration: 320; easing.type: Easing.OutCubic }
        }

        // The check mark is drawn like with a pen.
        Canvas {
            id: mark
            anchors.fill: parent
            antialiasing: true

            property real progress: 1
            property color color: theme.accentText

            onProgressChanged: requestPaint()
            onColorChanged: requestPaint()

            onPaint: {
                var ctx = getContext("2d")
                ctx.reset()
                if (progress <= 0) {
                    return
                }
                ctx.lineWidth = 4
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.strokeStyle = mark.color
                // 15,27 -> 23,35 -> 38,19: the first part is a third of the way.
                var first = Math.min(1, progress * 3)
                var second = Math.max(0, (progress - 1 / 3) * 1.5)
                ctx.beginPath()
                ctx.moveTo(15, 27)
                ctx.lineTo(15 + 8 * first, 27 + 8 * first)
                if (second > 0) {
                    ctx.lineTo(23 + 15 * second, 35 - 16 * second)
                }
                ctx.stroke()
            }
        }
    }
}
