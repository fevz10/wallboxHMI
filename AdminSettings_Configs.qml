import QtQuick 2.12
import QtQuick.VirtualKeyboard 2.2

AdminFrame {
    id: page

    current: "server"

    // The field that is edited stays above the keyboard.
    readonly property Item activeField: host.isActive ? host : (port.isActive ? port : (path.isActive ? path :
                                        (chargePoint.isActive ? chargePoint : (qr.isActive ? qr : null))))
    readonly property real shift: (keyboard.active && (activeField !== null)) ?
                                  Math.max(0, 56 + activeField.y + activeField.height + 12 - keyboard.y) : 0

    actions: AppButton {
        kind: "primary"
        icon: "save"
        text: i18n.t("action.save")
        onClicked: {
            page.forceActiveFocus()
            page.message = i18n.t(wallboxCharger.jSON_ConfigUpdate(host.text, port.text, path.text, chargePoint.text, qr.text) ?
                                  "config.saved" : "config.failed")
        }
    }

    Component.onCompleted: {
        wallboxCharger.jSON_ConfigRead()
        host.text = wallboxCharger.ocppServerHost
        port.text = wallboxCharger.ocppServerPort
        path.text = wallboxCharger.ocppServerPath
        chargePoint.text = wallboxCharger.cpID
        qr.text = wallboxCharger.qrCodeText
    }

    Column {
        y: 8 - page.shift
        spacing: 16

        FormField {
            id: host
            label: i18n.t("config.host")
            inputMethodHints: Qt.ImhUrlCharactersOnly | Qt.ImhNoAutoUppercase | Qt.ImhNoPredictiveText
        }

        FormField {
            id: port
            label: i18n.t("config.port")
            inputMethodHints: Qt.ImhDigitsOnly
        }

        FormField {
            id: path
            label: i18n.t("config.path")
            inputMethodHints: Qt.ImhUrlCharactersOnly | Qt.ImhNoAutoUppercase | Qt.ImhNoPredictiveText
        }

        FormField {
            id: chargePoint
            label: i18n.t("info.id")
            inputMethodHints: Qt.ImhNoAutoUppercase | Qt.ImhNoPredictiveText
        }

        FormField {
            id: qr
            label: i18n.t("config.qr")
            inputMethodHints: Qt.ImhNoAutoUppercase | Qt.ImhNoPredictiveText
        }
    }

    overlay: InputPanel {
        id: keyboard
        width: 800
        y: 480 - height
        visible: active
    }
}
