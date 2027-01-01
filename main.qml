import QtQuick 2.12
import QtQuick.Window 2.12
import QtQml 2.12
import com.wallboxcharger 1.0
import "Translations.js" as Translations

Window {
    id: root
    width: 800
    height: 480
    visible: true
    title: "wallboxHMI"
    color: theme.background

    property bool ethernetStatus: false

    WallboxCharger {
        id: wallboxCharger
    }

    FontLoader { id: fontRegular; source: "src/Ubuntu-R.ttf" }
    FontLoader { id: fontMedium; source: "src/Ubuntu-M.ttf" }
    FontLoader { id: customFont; source: "src/Ubuntu-B.ttf" }

    // Colours and sizes of all screens. "Theme" in config.json chooses the colours.
    QtObject {
        id: theme

        readonly property bool dark: wallboxCharger.themeName !== "light"
        // "Animations": false in config.json is for displays that are too slow for them.
        readonly property bool hasMotion: wallboxCharger.hasAnimations

        readonly property color background: dark ? "#0E1116" : "#F2F4F7"
        readonly property color surface: dark ? "#181D25" : "#FFFFFF"
        readonly property color surfaceAlt: dark ? "#242B36" : "#E4E8EE"
        readonly property color outline: dark ? "#343D4B" : "#C9D0D9"
        readonly property color text: dark ? "#F3F5F8" : "#11161C"
        readonly property color textMuted: dark ? "#A3AEBB" : "#55616E"
        readonly property color accent: dark ? "#2FD08C" : "#0A7F57"
        readonly property color accentText: dark ? "#05251A" : "#FFFFFF"
        readonly property color accentSoft: dark ? "#163A2D" : "#D7F0E5"
        readonly property color danger: dark ? "#D9404A" : "#C42F3A"
        readonly property color dangerText: "#FFFFFF"
        readonly property color warning: dark ? "#F5B83D" : "#9A6200"
        readonly property color energy: dark ? "#3BA7FF" : "#1677E0"    // Energy on its way to the car
        readonly property color scrim: "#B3000000"

        readonly property string fontRegular: fontRegular.name
        readonly property string fontMedium: fontMedium.name
        readonly property string fontBold: customFont.name

        readonly property int caption: 16
        readonly property int body: 20
        readonly property int title: 26
        readonly property int headline: 32
        readonly property int display: 88

        readonly property int margin: 24
        readonly property int radius: 20

        readonly property string connectorName: "CCS-2"
    }

    // Texts of all screens. "Language" in config.json is used after the start and between two drivers.
    QtObject {
        id: i18n

        property string language: Translations.isKnown(wallboxCharger.defaultLanguage) ? wallboxCharger.defaultLanguage : "en"
        readonly property var languages: Translations.languages
        readonly property var locale: Qt.locale(Translations.localeName(language))

        function t(key) {
            return Translations.text(key, language)
        }

        function reset() {
            language = Qt.binding(function() {
                return Translations.isKnown(wallboxCharger.defaultLanguage) ? wallboxCharger.defaultLanguage : "en"
            })
        }
    }

    Loader {
        id: mainLoader
        anchors.fill: parent
        source: "Bootloader.qml"
    }

    // One scene for all screens, so it moves on when the screen changes. Screens place it with "scene".
    ChargeScene {
        id: stage
        x: theme.margin
        y: 60
        level: wallboxCharger.evSoc
    }

    LanguageSheet {
        id: languageSheet
    }

    HelpSheet {
        id: helpSheet
    }

    Timer {
        interval: 500; running: true; repeat: true
        onTriggered: {
            ethernetStatus = wallboxCharger.checkNetworkConnection()
        }
    }
}
