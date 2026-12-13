// Sezione Info: versioni dei programmi, dove stanno configurazione e documentazione.
import QtQuick
import Quickshell
import qs.common
import qs.components
import qs.services

Column {
    spacing: Theme.spacing.xl

    Component.onCompleted: SystemInfo.refresh()

    SectionTitle {
        title: "Info"
        subtitle: "Shell Sanrio × Material 3 Expressive per Hyprland, scritta in Quickshell (QML)"
    }

    SettingsCard {
        width: parent.width
        title: "Versioni"

        Repeater {
            model: [
                {
                    icon: "deployed_code",
                    title: "Shell",
                    value: SystemInfo.shellVersion
                },
                {
                    icon: "code",
                    title: "Quickshell",
                    value: SystemInfo.quickshell
                },
                {
                    icon: "desktop_windows",
                    title: "Hyprland",
                    value: SystemInfo.hyprland
                },
                {
                    icon: "memory",
                    title: "Kernel",
                    value: SystemInfo.kernel
                },
                {
                    icon: "computer",
                    title: "Computer",
                    value: SystemInfo.hostname
                }
            ]

            SettingRow {
                id: info

                required property var modelData

                icon: modelData.icon
                title: modelData.title

                StyledText {
                    text: info.modelData.value
                    color: Theme.onSurfaceVariant
                    font.family: "monospace"
                }
            }
        }
    }

    SettingsCard {
        width: parent.width
        title: "File"

        SettingRow {
            icon: "folder"
            title: "Configurazione"
            description: Quickshell.shellPath("")
        }

        SettingRow {
            icon: "settings"
            title: "Impostazioni"
            description: Quickshell.shellPath("config/settings.json")
        }

        SettingRow {
            icon: "menu_book"
            title: "Documentazione"
            description: `${Quickshell.shellPath("docs")}  ·  scorciatoie: docs/KEYBINDS.md`
        }
    }
}
