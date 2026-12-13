// Gruppo di notifiche di una stessa app nel centro: intestazione (icona, nome, quante, cancella
// il gruppo) e le schede una sotto l'altra, unite come un'unica pila (angoli grandi solo in cima
// e in fondo, stile Expressive). Oltre Theme.notifications.perGroup c'è "Mostra altre".
import QtQuick
import Quickshell
import Quickshell.Services.Notifications
import qs.common
import qs.components
import qs.services

Column {
    id: root

    required property var modelData
    readonly property string appName: modelData.appName
    readonly property list<Notification> notifications: modelData.notifications
    property bool showAll: false
    // Array JS, non list<>: ScriptModel accetta solo array JavaScript (con una list<> resta vuoto).
    readonly property var shown: showAll ? Array.from(notifications) : notifications.slice(0, Theme.notifications.perGroup)

    spacing: Theme.spacing.xxs

    Item {
        width: parent.width
        height: Theme.iconButtonSize

        NotificationIcon {
            id: appIcon

            anchors.left: parent.left
            anchors.verticalCenter: parent.verticalCenter
            notification: root.notifications[0]
            size: Theme.icon.medium + Theme.spacing.xs
        }

        StyledText {
            anchors.left: appIcon.right
            anchors.leftMargin: Theme.spacing.sm
            anchors.right: clear.left
            anchors.verticalCenter: parent.verticalCenter
            elide: Text.ElideRight
            text: root.notifications.length > 1 ? `${root.appName} · ${root.notifications.length}` : root.appName
            color: Theme.primary
            font.pixelSize: Theme.font.labelLarge
            font.weight: Theme.weight.semibold
        }

        IconButton {
            id: clear

            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            flat: true
            size: Theme.iconButtonSize - Theme.spacing.sm
            icon: "clear_all"
            onClicked: NotificationService.dismissGroup(root.appName)
        }
    }

    Repeater {
        model: ScriptModel {
            values: root.shown
        }

        Rectangle {
            id: item

            required property Notification modelData
            required property int index
            readonly property bool first: index === 0
            readonly property bool last: index === root.shown.length - 1

            width: root.width
            height: card.implicitHeight + Theme.spacing.md * 2
            color: Theme.surfaceContainerHigh
            topLeftRadius: first ? Theme.shape.large : Theme.shape.extraSmall
            topRightRadius: first ? Theme.shape.large : Theme.shape.extraSmall
            bottomLeftRadius: last ? Theme.shape.large : Theme.shape.extraSmall
            bottomRightRadius: last ? Theme.shape.large : Theme.shape.extraSmall

            NotificationCard {
                id: card

                anchors.fill: parent
                anchors.margins: Theme.spacing.md
                notification: item.modelData
                compact: true
                showApp: false
                onCloseRequested: NotificationService.dismiss(item.modelData)
            }
        }
    }

    TextButton {
        visible: root.notifications.length > Theme.notifications.perGroup
        anchors.horizontalCenter: parent.horizontalCenter
        tonal: true
        icon: root.showAll ? "expand_less" : "expand_more"
        text: root.showAll ? "Mostra meno" : `Mostra altre ${root.notifications.length - Theme.notifications.perGroup}`
        onClicked: root.showAll = !root.showAll
    }
}
