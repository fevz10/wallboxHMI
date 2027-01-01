import QtQuick 2.12

// Frame of the admin panel: the sections on the left, the chosen one (552 x 344) on the right.
AppScreen {
    id: frame

    property string current: ""
    default property alias panel: panelArea.data

    hasTools: false

    Item {
        id: panelArea
        x: 200
        width: 552
        height: 344
    }

    // Hides a section that has moved up for the keyboard.
    Rectangle {
        x: -theme.margin
        width: 200 + theme.margin
        height: 344
        color: theme.background
    }

    Column {
        width: 184
        spacing: 7

        Repeater {
            model: [
                { key: "information", icon: "info", page: "AdminSettings_Information.qml" },
                { key: "server", icon: "cloud", page: "AdminSettings_Configs.qml" },
                { key: "cards", icon: "card", page: "AdminSettings_RFID.qml" },
                { key: "display", icon: "display", page: "AdminSettings_Display.qml" },
                { key: "about", icon: "zap", page: "AdminSettings_About.qml" },
                { key: "home", icon: "home", page: "HomePage.qml" }
            ]

            Rectangle {
                readonly property bool isCurrent: modelData.key === frame.current

                width: 184
                height: 51
                radius: 14
                color: isCurrent ? theme.accentSoft : (itemArea.pressed ? theme.surfaceAlt : theme.surface)

                Icon {
                    x: 16
                    anchors.verticalCenter: parent.verticalCenter
                    name: modelData.icon
                    color: parent.isCurrent ? theme.accent : theme.textMuted
                    size: 24
                }

                AppText {
                    x: 52
                    width: parent.width - 60
                    anchors.verticalCenter: parent.verticalCenter
                    text: i18n.t(((modelData.key === "home") ? "action." : "admin.") + modelData.key)
                    weight: "medium"
                    font.pixelSize: 18
                    fontSizeMode: Text.HorizontalFit
                    minimumPixelSize: 14
                }

                MouseArea {
                    id: itemArea
                    anchors.fill: parent
                    onClicked: mainLoader.source = modelData.page
                }
            }
        }
    }
}
