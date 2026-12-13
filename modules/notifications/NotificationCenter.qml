// Centro notifiche: si espande dalla campanella. Interruttore Non disturbare, "Cancella tutto"
// e la cronologia raggruppata per app (gruppo più recente in alto), che scorre se è lunga.
import QtQuick
import Quickshell
import qs.common
import qs.components
import qs.services

Item {
    id: root

    implicitWidth: Theme.notifications.width + Theme.spacing.xl
    implicitHeight: content.implicitHeight

    Column {
        id: content

        width: parent.width
        spacing: Theme.spacing.md

        PanelHeader {
            width: parent.width
            title: "Notifiche"
            subtitle: NotificationService.count === 0 ? "" : NotificationService.count === 1 ? "1 notifica" : `${NotificationService.count} notifiche`
            onClicked: GlobalStates.close()

            TextButton {
                visible: NotificationService.count > 0
                tonal: true
                icon: "clear_all"
                text: "Cancella tutto"
                onClicked: NotificationService.clearAll()
            }
        }

        ListRow {
            width: parent.width
            icon: NotificationService.doNotDisturb ? "do_not_disturb_on" : "do_not_disturb_off"
            title: "Non disturbare"
            subtitle: NotificationService.doNotDisturb ? "I toast sono nascosti (tranne quelli urgenti)" : "Disattivato"
            highlighted: NotificationService.doNotDisturb
            onClicked: NotificationService.toggleDoNotDisturb()

            M3Switch {
                anchors.verticalCenter: parent.verticalCenter
                checked: NotificationService.doNotDisturb
                onToggled: NotificationService.toggleDoNotDisturb()
            }
        }

        Column {
            visible: NotificationService.count === 0
            width: parent.width
            topPadding: Theme.spacing.lg
            bottomPadding: Theme.spacing.lg
            spacing: Theme.spacing.sm

            MaterialIcon {
                anchors.horizontalCenter: parent.horizontalCenter
                icon: "notifications_none"
                size: Theme.icon.large + Theme.spacing.md
                color: Theme.onSurfaceVariant
            }

            StyledText {
                anchors.horizontalCenter: parent.horizontalCenter
                text: "Nessuna notifica"
                color: Theme.onSurfaceVariant
            }
        }

        Flickable {
            id: list

            visible: NotificationService.count > 0
            width: parent.width
            height: Math.min(contentHeight, Theme.notifications.centerMaxHeight)
            contentHeight: groups.implicitHeight
            clip: true
            boundsBehavior: Flickable.StopAtBounds

            Behavior on height {
                SpatialAnim {
                    speed: "fast"
                }
            }

            Column {
                id: groups

                width: list.width
                spacing: Theme.spacing.lg

                move: Transition {
                    SpatialAnim {
                        property: "y"
                        speed: "fast"
                    }
                }

                Repeater {
                    // objectProp: i gruppi sono oggetti ricreati a ogni cambio; si riconoscono
                    // dal nome dell'app, così quelli già mostrati non vengono ricostruiti.
                    model: ScriptModel {
                        values: NotificationService.groups
                        objectProp: "appName"
                    }

                    NotificationGroup {
                        width: groups.width
                    }
                }
            }
        }
    }
}
