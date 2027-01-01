import QtQuick 2.12

// Frame of every screen: status bar, content (752 x 344) and a bar with the language, the help,
// a message and the buttons given as "actions".
Rectangle {
    id: screen

    property string message: ""
    property int step: 0                    // Step of the session for the status bar, 0: none
    property bool hasTools: true
    property string scene: ""               // Mode of the scene above the content (see ChargeScene.qml), "": none
    property bool isSceneDimmed: false
    property alias actions: actionRow.data
    property alias overlay: overlayLayer.data
    default property alias content: body.data
    signal logoTapped()

    function placeScene() {
        stage.isShown = (scene !== "")
        stage.isDimmed = isSceneDimmed
        if (scene !== "") {
            stage.mode = scene
        }
    }

    width: 800
    height: 480
    color: theme.background
    onSceneChanged: placeScene()
    onIsSceneDimmedChanged: placeScene()
    Component.onCompleted: placeScene()

    Item {
        id: body
        x: theme.margin
        y: 56
        width: 752
        height: 344
    }

    // A new screen does not jump in: its content rises a little and becomes visible.
    ParallelAnimation {
        running: theme.hasMotion
        NumberAnimation { target: body; property: "opacity"; from: 0; to: 1; duration: 260 }
        NumberAnimation { target: body; property: "y"; from: 76; to: 56; duration: 380; easing.type: Easing.OutCubic }
    }

    // Covers content that moves up for the keyboard.
    Rectangle {
        width: parent.width
        height: 56
        color: theme.background
    }

    StatusBar {
        step: screen.step
        onLogoTapped: screen.logoTapped()
    }

    Rectangle {
        y: 400
        width: parent.width
        height: 80
        color: theme.background

        Row {
            id: tools
            x: theme.margin
            anchors.verticalCenter: parent.verticalCenter
            spacing: 12
            visible: screen.hasTools

            AppButton {
                kind: "quiet"
                icon: "globe"
                text: i18n.language.toUpperCase()
                onClicked: languageSheet.open()
            }

            AppButton {
                kind: "quiet"
                icon: "help"
                onClicked: helpSheet.open()
            }
        }

        AppText {
            anchors.left: screen.hasTools ? tools.right : parent.left
            anchors.right: actionRow.left
            anchors.leftMargin: screen.hasTools ? 20 : theme.margin
            anchors.rightMargin: 20
            anchors.verticalCenter: parent.verticalCenter
            height: 56
            text: screen.message
            color: theme.textMuted
            wrapMode: Text.WordWrap
            maximumLineCount: 2
            fontSizeMode: Text.Fit
            minimumPixelSize: 14
            elide: Text.ElideRight
        }

        Row {
            id: actionRow
            anchors.right: parent.right
            anchors.rightMargin: theme.margin
            anchors.verticalCenter: parent.verticalCenter
            spacing: 12
        }
    }

    Item {
        id: overlayLayer
        anchors.fill: parent
    }
}
