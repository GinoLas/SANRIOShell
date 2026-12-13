// Sezione Barra: altezza delle pill e quali elementi mostrare.
import QtQuick
import qs.common
import qs.components

Column {
    id: root

    readonly property var items: [
        {
            key: "showWorkspaces",
            icon: "grid_view",
            title: "Workspace",
            description: "Le icone delle app aperte a sinistra"
        },
        {
            key: "tintAppIcons",
            icon: "palette",
            title: "Icone dei workspace a tinta unita",
            description: "Col colore del personaggio invece che con i colori originali delle app"
        },
        {
            key: "showSearch",
            icon: "search",
            title: "Lente del launcher",
            description: "Il launcher resta comunque su SUPER+Spazio"
        },
        {
            key: "showMedia",
            icon: "music_note",
            title: "Musica",
            description: "Compare solo quando un lettore è attivo"
        },
        {
            key: "showTray",
            icon: "apps",
            title: "Icone delle app (tray)",
            description: ""
        },
        {
            key: "showStatus",
            icon: "wifi",
            title: "Stato (rete, Bluetooth, volume, batteria)",
            description: "I quick settings restano su SUPER+A"
        },
        {
            key: "showNotifications",
            icon: "notifications",
            title: "Campanella delle notifiche",
            description: "Il centro notifiche resta su SUPER+N"
        }
    ]

    spacing: Theme.spacing.xl

    SectionTitle {
        title: "Barra"
        subtitle: "La barra resta in alto: i pannelli si espandono verso il basso dalle pill"
    }

    SettingsCard {
        width: parent.width
        title: "Dimensioni"

        SettingRow {
            icon: "height"
            title: `Altezza delle pill: ${Settings.bar.height} px`

            M3Slider {
                width: Theme.settings.navWidth
                value: (Settings.bar.height - 36) / 20
                step: 0.1
                onMoved: v => Settings.bar.height = Math.round(36 + v * 20)
            }
        }
    }

    SettingsCard {
        width: parent.width
        title: "Elementi"

        Repeater {
            model: root.items

            SettingRow {
                id: row

                required property var modelData

                icon: modelData.icon
                title: modelData.title
                description: modelData.description
                clickable: true
                onClicked: Settings.bar[modelData.key] = !Settings.bar[modelData.key]

                M3Switch {
                    checked: Settings.bar[row.modelData.key]
                    onToggled: Settings.bar[row.modelData.key] = !Settings.bar[row.modelData.key]
                }
            }
        }
    }
}
