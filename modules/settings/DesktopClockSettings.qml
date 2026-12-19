// Scheda "Orologio" della sezione Desktop: stile, dimensione, colori, font e data.
import QtQuick
import qs.common
import qs.components

SettingsCard {
    id: root

    readonly property var d: Settings.desktop

    title: "Orologio"

    SettingRow {
        icon: "view_agenda"
        title: "Stile"
        description: "Pixel: ore sopra i minuti, cifre enormi"

        SegmentedButtons {
            current: root.d.clockStyle
            options: [
                {
                    value: "stacked",
                    label: "Pixel"
                },
                {
                    value: "inline",
                    label: "Una riga"
                },
                {
                    value: "classic",
                    label: "Classico"
                }
            ]
            onSelected: value => root.d.clockStyle = value
        }
    }

    SettingRow {
        icon: "format_size"
        title: "Dimensione"

        SegmentedButtons {
            current: root.d.clockSize
            options: [
                {
                    value: "s",
                    label: "S"
                },
                {
                    value: "m",
                    label: "M"
                },
                {
                    value: "l",
                    label: "L"
                }
            ]
            onSelected: value => root.d.clockSize = value
        }
    }

    SettingRow {
        enabled: root.d.clockStyle !== "classic"
        opacity: enabled ? 1 : Theme.opacity.disabled
        icon: "palette"
        title: "Colore"
        description: "Dal tema del personaggio (cambia con lui)"

        SegmentedButtons {
            current: root.d.clockColor
            options: [
                {
                    value: "accent",
                    label: "Tema"
                },
                {
                    value: "duo",
                    label: "Due toni"
                },
                {
                    value: "white",
                    label: "Bianco"
                }
            ]
            onSelected: value => root.d.clockColor = value
        }
    }

    SettingRow {
        icon: "font_download"
        title: "Font"

        SegmentedButtons {
            current: root.d.clockFont
            options: [
                {
                    value: "flex",
                    label: "Pixel"
                },
                {
                    value: "character",
                    label: "Personaggio"
                }
            ]
            onSelected: value => root.d.clockFont = value
        }
    }

    SettingRow {
        enabled: root.d.clockStyle !== "classic"
        opacity: enabled ? 1 : Theme.opacity.disabled
        icon: "calendar_today"
        title: "Data sotto l'ora"
        clickable: true
        onClicked: root.d.clockDate = !root.d.clockDate

        M3Switch {
            checked: root.d.clockDate
            onToggled: root.d.clockDate = !root.d.clockDate
        }
    }
}
