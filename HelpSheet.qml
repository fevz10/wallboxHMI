import QtQuick 2.12

Sheet {
    title: i18n.t("help.title")
    panelWidth: 640
    panelHeight: 376

    Column {
        width: parent.width
        spacing: 12

        Repeater {
            model: ["help.1", "help.2", "help.3", "help.4"]

            Row {
                width: parent.width
                spacing: 16

                Rectangle {
                    width: 40
                    height: 40
                    radius: 20
                    color: theme.accentSoft

                    AppText {
                        anchors.centerIn: parent
                        text: index + 1
                        color: theme.accent
                        weight: "bold"
                    }
                }

                AppText {
                    width: parent.width - 56
                    height: 56
                    text: i18n.t(modelData)
                    wrapMode: Text.WordWrap
                    maximumLineCount: 2
                    fontSizeMode: Text.Fit
                    minimumPixelSize: 15
                }
            }
        }
    }
}
