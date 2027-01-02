import QtQuick 2.12

AppScreen {
    id: page

    property string entry: ""
    property bool isWrong: false
    readonly property int maximumLength: 4

    function press(key) {
        isWrong = false
        if (key === "backspace") {
            entry = entry.slice(0, -1)
        } else if (key === "check") {
            // Without a password in the configuration, the panel stays closed.
            if (entry !== "" && entry === wallboxCharger.adminPasswd) {
                mainLoader.source = "AdminSettings.qml"
            } else {
                isWrong = true
                entry = ""
            }
        } else if (entry.length < maximumLength) {
            entry = entry + key
        }
    }

    actions: AppButton {
        icon: "close"
        text: i18n.t("action.close")
        onClicked: mainLoader.source = "HomePage.qml"
    }

    Component.onCompleted: wallboxCharger.jSON_ConfigRead()

    // Nobody leaves the password screen open.
    Timer {
        interval: 60000; running: true
        onTriggered: mainLoader.source = "HomePage.qml"
    }

    Column {
        y: 40
        width: 400
        spacing: 24

        Rectangle {
            width: 72
            height: 72
            radius: 36
            color: theme.surface

            Icon {
                anchors.centerIn: parent
                name: "lock"
                size: 36
            }
        }

        AppText {
            width: parent.width
            text: i18n.t("admin.password")
            weight: "bold"
            font.pixelSize: theme.title
            wrapMode: Text.WordWrap
        }

        Row {
            spacing: 16

            Repeater {
                model: page.maximumLength

                Rectangle {
                    width: 24
                    height: 24
                    radius: 12
                    color: (index < page.entry.length) ? theme.accent : "transparent"
                    border.width: (index < page.entry.length) ? 0 : 2
                    border.color: page.isWrong ? theme.danger : theme.outline
                }
            }
        }

        Row {
            spacing: 8
            visible: page.isWrong

            Icon {
                anchors.verticalCenter: parent.verticalCenter
                name: "blocked"
                color: theme.danger
                size: 22
            }

            AppText {
                text: i18n.t("admin.wrongPassword")
                color: theme.danger
                weight: "medium"
            }
        }
    }

    Grid {
        x: 440
        y: 8
        columns: 3
        spacing: 10

        Repeater {
            model: ["1", "2", "3", "4", "5", "6", "7", "8", "9", "backspace", "0", "check"]

            Rectangle {
                readonly property bool isDigit: modelData.length === 1

                width: 96
                height: 74
                radius: 16
                color: (modelData === "check") ? theme.accent : (isDigit ? theme.surface : theme.surfaceAlt)
                opacity: keyArea.pressed ? 0.7 : 1.0

                AppText {
                    anchors.centerIn: parent
                    visible: parent.isDigit
                    text: modelData
                    weight: "medium"
                    font.pixelSize: 30
                }

                Icon {
                    anchors.centerIn: parent
                    visible: !parent.isDigit
                    name: modelData
                    color: (modelData === "check") ? theme.accentText : theme.text
                    size: 30
                    strokeWidth: 2.5
                }

                MouseArea {
                    id: keyArea
                    anchors.fill: parent
                    onClicked: page.press(modelData)
                }
            }
        }
    }
}
