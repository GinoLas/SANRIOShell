// Pannello "angolo dei temi": a sinistra i personaggi (cambiano colori e forme della shell),
// a destra gli sfondi di ~/Pictures/Wallpapers e il pulsante per usare quello del personaggio.
// Le due colonne hanno altezza fissa e scorrono da sole.
import QtQuick
import qs.common
import qs.components
import qs.services

Item {
    id: root

    readonly property string wallpaperLabel: {
        if (Wallpaper.mode === "character")
            return "sfondo del personaggio";
        if (Wallpaper.customPath !== "")
            return Wallpaper.customPath.split("/").pop();
        return "sfondo di sistema";
    }

    implicitWidth: Theme.themes.characterColumnWidth + Theme.themes.columnGap + Theme.themes.wallpaperColumnWidth
    implicitHeight: content.implicitHeight

    // Aggiorna l'elenco degli sfondi dei personaggi (potresti averne aggiunto uno).
    Component.onCompleted: Wallpaper.scan()

    Column {
        id: content

        width: parent.width
        spacing: Theme.spacing.md

        PanelHeader {
            width: parent.width
            title: "Temi"
            subtitle: `${Characters.name} · ${root.wallpaperLabel}`
            onClicked: GlobalStates.close()

            // Chiara/scura: la stessa scelta di Impostazioni → Aspetto (Auto = quella del personaggio).
            SegmentedButtons {
                current: Settings.colorMode
                options: [
                    {
                        value: "auto",
                        label: "Auto",
                        icon: "brightness_auto"
                    },
                    {
                        value: "light",
                        label: "Chiara",
                        icon: "light_mode"
                    },
                    {
                        value: "dark",
                        label: "Scura",
                        icon: "dark_mode"
                    }
                ]
                onSelected: value => Settings.colorMode = value
            }
        }

        Row {
            spacing: Theme.themes.columnGap

            Column {
                width: Theme.themes.characterColumnWidth
                spacing: Theme.spacing.sm

                SectionLabel {
                    text: "Personaggi"
                }

                CharacterGrid {
                    width: parent.width
                    height: Theme.themes.listHeight
                }
            }

            Column {
                id: wallpapers

                width: Theme.themes.wallpaperColumnWidth
                spacing: Theme.spacing.sm

                SectionLabel {
                    text: "Sfondi"
                }

                CharacterWallpaperButton {
                    id: characterButton

                    width: parent.width
                }

                WallpaperGrid {
                    width: parent.width
                    height: Theme.themes.listHeight - characterButton.height - parent.spacing
                }
            }
        }
    }
}
