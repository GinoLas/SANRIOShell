// Sezione Desktop: i widget che compaiono sullo sfondo nei workspace vuoti (le loro pill
// lasciano la barra). Quali mostrare, stile dell'orologio (Pixel, una riga, classico; dimensione,
// colori, font, data), il santino (immagine e forma) e ripristino di posizioni e dimensioni.
import QtQuick
import qs.common
import qs.components

Column {
    id: root

    readonly property var d: Settings.desktop
    readonly property bool hasPositions: Object.keys(d.positions ?? {}).length > 0 || Object.keys(d.sizes ?? {}).length > 0
    readonly property var widgets: [
        {
            key: "clock",
            icon: "schedule",
            title: "Orologio",
            description: "Clic = calendario"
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
            description: "Il pannello della pill, quando un lettore è attivo"
        },
        {
            key: "santino",
            icon: "photo_frame",
            title: "Santino",
            description: "Un'immagine a scelta (sotto)"
        }
    ]

    spacing: Theme.spacing.xl

    SectionTitle {
        title: "Desktop"
        subtitle: "Nei workspace vuoti i widget compaiono sullo sfondo. Trascinali per spostarli; rotellina o angolo in basso a destra per cambiarne la dimensione (a scatti, uguali per tutti)"
    }

    SettingsCard {
        width: parent.width
        title: "Widget"

        SettingRow {
            icon: "widgets"
            title: "Widget nei workspace vuoti"
            description: "Le loro pill lasciano la barra e tornano appena apri un'app"
            clickable: true
            onClicked: root.d.widgets = !root.d.widgets

            M3Switch {
                checked: root.d.widgets
                onToggled: root.d.widgets = !root.d.widgets
            }
        }

        Repeater {
            model: root.widgets

            SettingRow {
                id: widgetRow

                required property var modelData

                enabled: root.d.widgets
                opacity: enabled ? 1 : Theme.opacity.disabled
                icon: modelData.icon
                title: modelData.title
                description: modelData.description
                clickable: true
                onClicked: root.d[modelData.key] = !root.d[modelData.key]

                M3Switch {
                    checked: root.d[widgetRow.modelData.key]
                    onToggled: root.d[widgetRow.modelData.key] = !root.d[widgetRow.modelData.key]
                }
            }
        }

        SettingRow {
            enabled: root.d.widgets && root.hasPositions
            opacity: enabled ? 1 : Theme.opacity.disabled
            icon: "restart_alt"
            title: "Posizioni e dimensioni"
            description: root.hasPositions ? "Scelte a mano" : "Quelle predefinite"

            TextButton {
                text: "Ripristina"
                tonal: true
                enabledButton: parent.enabled
                onClicked: {
                    root.d.positions = {};
                    root.d.sizes = {};
                }
            }
        }
    }

    DesktopClockSettings {
        width: parent.width
        enabled: root.d.widgets && root.d.clock
        opacity: enabled ? 1 : Theme.opacity.disabled
    }

    DesktopSantinoSettings {
        width: parent.width
        enabled: root.d.widgets && root.d.santino
        opacity: enabled ? 1 : Theme.opacity.disabled
    }
}
