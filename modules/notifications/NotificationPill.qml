// Campanella all'estrema destra della barra: piena con il numero se sono arrivate notifiche
// da quando hai aperto il centro l'ultima volta; barrata con "Non disturbare".
// Clic (o SUPER+N) = si espande nel centro notifiche. Clic destro = Non disturbare on/off.
import QtQuick
import Quickshell
import qs.common
import qs.components
import qs.services

ExpandingPill {
    id: root

    required property ShellScreen screen
    readonly property int unread: NotificationService.unread

    expanded: GlobalStates.isOpen("notifications", screen)
    anchorSide: "right"
    hoverable: true
    padding: Theme.spacing.sm
    spacing: Theme.spacing.xs
    panel: Component {
        NotificationCenter {}
    }
    onPillClicked: GlobalStates.toggle("notifications", screen)

    MaterialIcon {
        anchors.verticalCenter: parent.verticalCenter
        icon: NotificationService.doNotDisturb ? "notifications_off" : root.unread > 0 ? "notifications_unread" : "notifications"
        fill: root.unread > 0 || NotificationService.doNotDisturb ? 1 : 0
        size: Theme.icon.medium
        color: root.unread > 0 && !NotificationService.doNotDisturb ? Theme.primary : Theme.onSurface
    }

    StyledText {
        anchors.verticalCenter: parent.verticalCenter
        visible: root.unread > 0
        text: root.unread > 99 ? "99+" : root.unread
        color: Theme.primary
        font.pixelSize: Theme.font.labelLarge
        font.weight: Theme.weight.bold
    }

    TapHandler {
        acceptedButtons: Qt.RightButton
        onTapped: NotificationService.toggleDoNotDisturb()
    }
}
