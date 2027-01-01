import QtQuick 2.12

// The two ways to identify: the QR code for the app and the membership card.
Item {
    property string qrText: wallboxCharger.qrCodeText

    width: 752
    height: 272

    QRGenerator {
        id: qrCode
        content: qrText
        join: true
    }

    Card {
        width: 352
        height: parent.height

        Rectangle {
            anchors.horizontalCenter: parent.horizontalCenter
            y: 20
            width: 180
            height: 180
            radius: 12
            color: "#FFFFFF"

            Image {
                anchors.centerIn: parent
                width: 160
                height: 160
                sourceSize.width: 160
                sourceSize.height: 160
                source: (qrCode.svgString === "") ? "" : ("data:image/svg+xml;utf8," + qrCode.svgString)
            }
        }

        AppText {
            x: 16
            y: 208
            width: parent.width - 32
            height: 56
            text: i18n.t("auth.qr")
            weight: "medium"
            horizontalAlignment: Text.AlignHCenter
            wrapMode: Text.WordWrap
            maximumLineCount: 2
            fontSizeMode: Text.Fit
            minimumPixelSize: 15
        }
    }

    Card {
        x: 400
        width: 352
        height: parent.height

        Rectangle {
            anchors.horizontalCenter: parent.horizontalCenter
            y: 20
            width: 180
            height: 180
            radius: 90
            color: theme.accentSoft

            Ripple {
                x: 84
                y: 40
                size: 100
            }

            // The card moves to the reader and back
            Icon {
                id: card
                x: 26
                anchors.verticalCenter: parent.verticalCenter
                name: "card"
                color: theme.accent
                size: 76
                strokeWidth: 1.5

                SequentialAnimation on x {
                    running: theme.hasMotion
                    loops: Animation.Infinite
                    NumberAnimation { from: 14; to: 34; duration: 700; easing.type: Easing.OutCubic }
                    PauseAnimation { duration: 500 }
                    NumberAnimation { to: 14; duration: 600; easing.type: Easing.InOutSine }
                    PauseAnimation { duration: 300 }
                }
            }

            Icon {
                x: 108
                anchors.verticalCenter: parent.verticalCenter
                name: "nfc"
                color: theme.accent
                size: 56
                strokeWidth: 1.5
            }
        }

        AppText {
            x: 16
            y: 208
            width: parent.width - 32
            height: 56
            text: i18n.t("auth.card")
            weight: "medium"
            horizontalAlignment: Text.AlignHCenter
            wrapMode: Text.WordWrap
            maximumLineCount: 2
            fontSizeMode: Text.Fit
            minimumPixelSize: 15
        }
    }

    Rectangle {
        anchors.centerIn: parent
        width: 64
        height: 64
        radius: 32
        color: theme.background

        AppText {
            anchors.centerIn: parent
            text: i18n.t("auth.or")
            color: theme.textMuted
            weight: "medium"
            font.pixelSize: theme.caption
        }
    }
}
