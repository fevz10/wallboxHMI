import QtQuick 2.12

AdminFrame {
    id: page

    current: "display"

    property string language: wallboxCharger.defaultLanguage
    property string themeName: wallboxCharger.themeName
    property bool hasAnimations: wallboxCharger.hasAnimations

    actions: AppButton {
        kind: "primary"
        icon: "save"
        text: i18n.t("action.save")
        onClicked: {
            var isSaved = wallboxCharger.saveDisplaySettings(page.language, page.themeName, page.hasAnimations)
            if (isSaved) {
                i18n.reset()
            }
            page.message = i18n.t(isSaved ? "display.saved" : "display.failed")
        }
    }

    Component.onCompleted: {
        wallboxCharger.jSON_ConfigRead()
        language = wallboxCharger.defaultLanguage
        themeName = wallboxCharger.themeName
        hasAnimations = wallboxCharger.hasAnimations
    }

    AppText {
        y: 8
        height: 32
        text: i18n.t("display.language")
        color: theme.textMuted
        weight: "medium"
    }

    Grid {
        y: 52
        columns: 4
        spacing: 10

        Repeater {
            model: i18n.languages

            Choice {
                text: modelData.name
                isChosen: modelData.code === page.language
                onClicked: page.language = modelData.code
            }
        }
    }

    AppText {
        y: 128
        height: 32
        text: i18n.t("display.theme")
        color: theme.textMuted
        weight: "medium"
    }

    Row {
        y: 168
        spacing: 10

        Choice {
            width: 172
            icon: "moon"
            text: i18n.t("display.dark")
            isChosen: page.themeName === "dark"
            onClicked: page.themeName = "dark"
        }

        Choice {
            width: 172
            icon: "sun"
            text: i18n.t("display.light")
            isChosen: page.themeName === "light"
            onClicked: page.themeName = "light"
        }
    }

    AppText {
        y: 244
        height: 32
        text: i18n.t("display.motion")
        color: theme.textMuted
        weight: "medium"
    }

    Row {
        y: 284
        spacing: 10

        Choice {
            width: 172
            text: i18n.t("display.on")
            isChosen: page.hasAnimations
            onClicked: page.hasAnimations = true
        }

        Choice {
            width: 172
            text: i18n.t("display.off")
            isChosen: !page.hasAnimations
            onClicked: page.hasAnimations = false
        }
    }
}
