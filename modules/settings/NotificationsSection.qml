// Sezione Notifiche: Non disturbare, durata dei toast, cronologia.
import QtQuick
import qs.common
import qs.components
import qs.services

Column {
    spacing: Theme.spacing.xl

    SectionTitle {
        title: "Notifiche"
        subtitle: "Il centro notifiche si apre con SUPER+N o con la campanella"
    }

    SettingsCard {
        width: parent.width

        SettingRow {
            icon: "do_not_disturb_on"
            title: "Non disturbare"
            description: "Niente toast; passano solo le notifiche critiche. Restano nella cronologia"
            clickable: true
            onClicked: NotificationService.toggleDoNotDisturb()

            M3Switch {
                checked: NotificationService.doNotDisturb
                onToggled: NotificationService.toggleDoNotDisturb()
            }
        }

        SettingRow {
            icon: "timer"
            title: `Durata dei toast: ${Settings.notifications.toastSeconds.toFixed(1).replace(".", ",")} s`
            description: "Quelli a bassa priorità durano poco più della metà; i critici restano finché non li chiudi"

            M3Slider {
                width: Theme.settings.navWidth
                value: (Settings.notifications.toastSeconds - 3) / 12
                step: 1 / 24
                onMoved: v => Settings.notifications.toastSeconds = Math.round((3 + v * 12) * 2) / 2
            }
        }

        SettingRow {
            icon: "clear_all"
            title: "Cronologia"
            description: NotificationService.groups.length === 0 ? "Vuota" : `${NotificationService.groups.length} app con notifiche`

            TextButton {
                tonal: true
                text: "Cancella tutto"
                enabledButton: NotificationService.groups.length > 0
                onClicked: NotificationService.clearAll()
            }
        }
    }
}
