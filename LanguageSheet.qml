import QtQuick 2.12

Sheet {
    id: sheet

    title: i18n.t("language.title")
    panelHeight: 108 + Math.ceil(i18n.languages.length / 2) * 76 - 12

    Grid {
        columns: 2
        spacing: 12

        Repeater {
            model: i18n.languages

            Rectangle {
                readonly property bool isCurrent: modelData.code === i18n.language

                width: 246
                height: 64
                radius: 16
                color: isCurrent ? theme.accentSoft : theme.surfaceAlt
                border.width: isCurrent ? 2 : 0
                border.color: theme.accent

                AppText {
                    x: 20
                    anchors.verticalCenter: parent.verticalCenter
                    text: modelData.name
                    weight: "medium"
                    font.pixelSize: 22
                }

                Icon {
                    anchors.right: parent.right
                    anchors.rightMargin: 18
                    anchors.verticalCenter: parent.verticalCenter
                    visible: parent.isCurrent
                    name: "check"
                    color: theme.accent
                    size: 28
                    strokeWidth: 2.5
                }

                MouseArea {
                    anchors.fill: parent
                    onClicked: {
                        i18n.language = modelData.code
                        sheet.close()
                    }
                }
            }
        }
    }
}
