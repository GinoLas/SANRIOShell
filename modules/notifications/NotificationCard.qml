// Contenuto di una notifica, usato sia dai toast sia dal centro notifiche: icona, app e ora,
// titolo, testo (con formattazione semplice), azioni e risposta in linea se l'app la supporta.
// Clic sul corpo = azione predefinita; pulsante ✕ = chiudi. `compact` accorcia il testo (centro).
import QtQuick
import Quickshell.Services.Notifications
import qs.common
import qs.components
import qs.services

Item {
    id: root

    required property Notification notification
    property bool compact: false
    // Il toast nasconde la riga dell'app (c'è già nell'intestazione del gruppo nel centro).
    property bool showApp: true

    signal closeRequested

    readonly property NotificationAction defaultAction: NotificationService.defaultAction(notification)
    readonly property list<NotificationAction> buttons: notification.actions.filter(a => a.identifier !== "default" && a.text !== "")
    readonly property bool critical: notification.urgency === NotificationUrgency.Critical
    property bool replying: false

    implicitHeight: column.implicitHeight

    // Clic sul corpo: azione predefinita, se esiste.
    MouseArea {
        anchors.fill: parent
        enabled: root.defaultAction !== null
        cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
        onClicked: NotificationService.invoke(root.notification, root.defaultAction)
    }

    Column {
        id: column

        width: parent.width
        spacing: Theme.spacing.sm

        Row {
            width: parent.width
            spacing: Theme.spacing.md

            NotificationIcon {
                id: icon

                notification: root.notification
                size: root.compact ? Theme.notifications.iconSize - Theme.spacing.sm : Theme.notifications.iconSize
            }

            Column {
                width: parent.width - icon.width - close.width - parent.spacing * 2
                spacing: Theme.spacing.xxs

                // App · ora
                StyledText {
                    visible: root.showApp
                    width: parent.width
                    elide: Text.ElideRight
                    text: [root.notification.appName, NotificationService.relativeTime(root.notification)].filter(s => s !== "").join(" · ")
                    color: root.critical ? Theme.error : Theme.onSurfaceVariant
                    font.pixelSize: Theme.font.labelMedium
                }

                StyledText {
                    width: parent.width
                    visible: text !== ""
                    text: root.notification.summary
                    wrapMode: Text.Wrap
                    maximumLineCount: 2
                    elide: Text.ElideRight
                    font.pixelSize: Theme.font.titleSmall
                    font.weight: Theme.weight.bold
                }

                StyledText {
                    width: parent.width
                    visible: text !== ""
                    text: root.notification.body
                    textFormat: Text.StyledText
                    wrapMode: Text.Wrap
                    maximumLineCount: root.compact ? Theme.notifications.compactBodyLines : Theme.notifications.bodyLines
                    elide: Text.ElideRight
                    color: Theme.onSurfaceVariant
                    font.pixelSize: Theme.font.bodyMedium
                    linkColor: Theme.primary
                    onLinkActivated: link => Qt.openUrlExternally(link)
                }

                StyledText {
                    visible: !root.showApp && text !== ""
                    text: NotificationService.relativeTime(root.notification)
                    color: Theme.onSurfaceVariant
                    font.pixelSize: Theme.font.labelSmall
                }
            }

            IconButton {
                id: close

                flat: true
                size: Theme.iconButtonSize - Theme.spacing.sm
                icon: "close"
                onClicked: root.closeRequested()
            }
        }

        // Azioni dell'app + "Rispondi" se supporta la risposta in linea.
        Flow {
            visible: (root.buttons.length > 0 || root.notification.hasInlineReply) && !root.replying
            width: parent.width
            spacing: Theme.spacing.sm
            leftPadding: icon.width + Theme.spacing.md

            TextButton {
                visible: root.notification.hasInlineReply
                text: "Rispondi"
                icon: "reply"
                onClicked: root.replying = true
            }

            Repeater {
                model: root.buttons

                TextButton {
                    required property NotificationAction modelData

                    text: modelData.text
                    tonal: true
                    onClicked: NotificationService.invoke(root.notification, modelData)
                }
            }
        }

        Row {
            visible: root.replying
            width: parent.width
            spacing: Theme.spacing.sm

            function send(): void {
                if (reply.text === "")
                    return;
                root.notification.sendInlineReply(reply.text);
                root.replying = false;
                NotificationService.dismiss(root.notification);
            }

            StyledTextField {
                id: reply

                width: parent.width - sendButton.width - parent.spacing
                placeholder: root.notification.inlineReplyPlaceholder || "Scrivi una risposta"
                onAccepted: parent.send()
                onVisibleChanged: if (visible)
                    focusInput()
                Keys.onEscapePressed: root.replying = false
            }

            IconButton {
                id: sendButton

                anchors.verticalCenter: parent.verticalCenter
                icon: "send"
                checkable: true
                checked: true
                onClicked: parent.send()
            }
        }
    }
}
