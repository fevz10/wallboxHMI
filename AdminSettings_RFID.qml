import QtQuick 2.12

AdminFrame {
    id: page

    current: "cards"

    readonly property string uid: wallboxCharger.rfidUUID
    readonly property bool hasCard: uid !== "0000000000"
    property bool isRegistered: false
    property var cards: []

    function refresh() {
        cards = wallboxCharger.listRFID()
        isRegistered = (wallboxCharger.rfidUUID !== "0000000000") && wallboxCharger.searchRFID(wallboxCharger.rfidUUID)
    }

    onUidChanged: {
        message = ""
        refresh()
    }
    Component.onCompleted: refresh()

    actions: [
        AppButton {
            kind: "danger"
            icon: "trash"
            text: i18n.t("action.remove")
            enabled: page.hasCard && page.isRegistered
            onClicked: {
                page.message = i18n.t(wallboxCharger.deleteRFID(page.uid) ? "cards.removed" : "cards.notRemoved")
                page.refresh()
            }
        },
        AppButton {
            kind: "primary"
            icon: "plus"
            text: i18n.t("action.add")
            enabled: page.hasCard && !page.isRegistered
            onClicked: {
                page.message = i18n.t(wallboxCharger.addRFID(page.uid) ? "cards.added" : "cards.notAdded")
                page.refresh()
            }
        }
    ]

    Card {
        width: 270
        height: 344

        Rectangle {
            anchors.horizontalCenter: parent.horizontalCenter
            y: 32
            width: 128
            height: 128
            radius: 64
            color: page.hasCard ? theme.accentSoft : theme.surfaceAlt

            Icon {
                anchors.centerIn: parent
                name: "nfc"
                color: page.hasCard ? theme.accent : theme.textMuted
                size: 64
                strokeWidth: 1.5
            }
        }

        AppText {
            x: 16
            y: 184
            width: parent.width - 32
            height: 40
            text: page.hasCard ? page.uid : i18n.t("cards.present")
            weight: page.hasCard ? "bold" : "regular"
            font.pixelSize: page.hasCard ? theme.title : theme.body
            horizontalAlignment: Text.AlignHCenter
            fontSizeMode: Text.HorizontalFit
            minimumPixelSize: 14
        }

        Row {
            anchors.horizontalCenter: parent.horizontalCenter
            y: 236
            spacing: 8
            visible: page.hasCard

            Icon {
                anchors.verticalCenter: parent.verticalCenter
                name: page.isRegistered ? "check" : "info"
                color: page.isRegistered ? theme.accent : theme.warning
                size: 22
            }

            AppText {
                text: i18n.t(page.isRegistered ? "cards.registered" : "cards.unknown")
                color: theme.textMuted
                font.pixelSize: 18
            }
        }
    }

    Card {
        x: 282
        width: 270
        height: 344

        AppText {
            x: 20
            y: 14
            width: 180
            height: 32
            text: i18n.t("cards.list")
            color: theme.textMuted
            weight: "medium"
            font.pixelSize: theme.caption
            fontSizeMode: Text.HorizontalFit
            minimumPixelSize: 12
        }

        AppText {
            anchors.right: parent.right
            anchors.rightMargin: 20
            y: 14
            height: 32
            text: page.cards.length
            weight: "bold"
        }

        AppText {
            x: 20
            y: 64
            width: parent.width - 40
            visible: page.cards.length === 0
            text: i18n.t("cards.empty")
            color: theme.textMuted
            wrapMode: Text.WordWrap
        }

        ListView {
            x: 20
            y: 56
            width: parent.width - 40
            height: parent.height - 72
            clip: true
            model: page.cards
            boundsBehavior: Flickable.StopAtBounds

            delegate: Item {
                width: 230
                height: 44

                AppText {
                    height: parent.height
                    text: modelData
                    color: (modelData === page.uid) ? theme.accent : theme.text
                    weight: "medium"
                }

                Rectangle {
                    anchors.bottom: parent.bottom
                    width: parent.width
                    height: 1
                    color: theme.outline
                }
            }
        }
    }
}
