// Sezione Barra: altezza delle pill, quali elementi mostrare e i widget del desktop
// (nei workspace vuoti orologio, meteo e musica scendono sullo sfondo e le loro pill lasciano la barra).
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
            description: "I pallini a sinistra"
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

    readonly property var widgets: [
        {
            key: "clock",
            icon: "schedule",
            title: "Orologio",
            description: "Ora grande e data; clic = calendario"
        },
        {
            key: "weather",
            icon: "partly_cloudy_day",
            title: "Meteo",
            description: "Serve una località scelta nel pannello meteo"
        },
        {
            key: "media",
            icon: "music_note",
            title: "Musica",
            description: "Solo quando un lettore è attivo"
        }
    ]
    readonly property bool hasPositions: Object.keys(Settings.desktop.positions ?? {}).length > 0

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

    SettingsCard {
        width: parent.width
        title: "Widget del desktop"

        SettingRow {
            icon: "widgets"
            title: "Widget nei workspace vuoti"
            description: "Le loro pill lasciano la barra e tornano appena apri un'app. Si spostano trascinandoli."
            clickable: true
            onClicked: Settings.desktop.widgets = !Settings.desktop.widgets

            M3Switch {
                checked: Settings.desktop.widgets
                onToggled: Settings.desktop.widgets = !Settings.desktop.widgets
            }
        }

        // I singoli widget: attenuati (e inattivi) se l'interruttore generale è spento.
        Repeater {
            model: root.widgets

            SettingRow {
                id: widgetRow

                required property var modelData

                enabled: Settings.desktop.widgets
                opacity: enabled ? 1 : Theme.opacity.disabled
                icon: modelData.icon
                title: modelData.title
                description: modelData.description
                clickable: true
                onClicked: Settings.desktop[modelData.key] = !Settings.desktop[modelData.key]

                M3Switch {
                    checked: Settings.desktop[widgetRow.modelData.key]
                    onToggled: Settings.desktop[widgetRow.modelData.key] = !Settings.desktop[widgetRow.modelData.key]
                }
            }
        }

        SettingRow {
            enabled: Settings.desktop.widgets && root.hasPositions
            opacity: enabled ? 1 : Theme.opacity.disabled
            icon: "restart_alt"
            title: "Posizioni dei widget"
            description: root.hasPositions ? "Spostati a mano" : "Quelle predefinite"

            TextButton {
                text: "Ripristina"
                tonal: true
                enabledButton: parent.enabled
                onClicked: Settings.desktop.positions = {}
            }
        }
    }
}
