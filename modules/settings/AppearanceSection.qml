// Sezione Aspetto: modalità chiara/scura, ora (formato, ora automatica, fuso), sfondo e luce notturna.
import QtQuick
import qs.common
import qs.components
import qs.services

Column {
    id: root

    // Elenco dei fusi orari aperto sotto la riga "Fuso orario".
    property bool timezoneOpen: false

    spacing: Theme.spacing.xl

    SectionTitle {
        title: "Aspetto"
        subtitle: "Colori, ora, sfondo"
    }

    SettingsCard {
        width: parent.width
        title: "Colori"

        SettingRow {
            icon: "contrast"
            title: "Modalità"
            description: "Automatica = quella del personaggio"

            SegmentedButtons {
                current: Settings.colorMode
                options: [
                    {
                        value: "auto",
                        label: "Auto"
                    },
                    {
                        value: "light",
                        label: "Chiara"
                    },
                    {
                        value: "dark",
                        label: "Scura"
                    }
                ]
                onSelected: value => Settings.colorMode = value
            }
        }
    }

    SettingsCard {
        width: parent.width
        title: "Ora"

        SettingRow {
            icon: "schedule"
            title: "Formato"
            description: "Nella barra, nel calendario e nel blocco schermo"

            SegmentedButtons {
                current: Settings.clock.use24h ? "24" : "12"
                options: [
                    {
                        value: "24",
                        label: "24 ore"
                    },
                    {
                        value: "12",
                        label: "12 ore"
                    }
                ]
                onSelected: value => Settings.clock.use24h = value === "24"
            }
        }

        // Ora e fuso del sistema (non solo della shell): cambiarli chiede la password.
        SettingRow {
            icon: "sync"
            title: "Ora automatica"
            description: !DateTime.ntp ? "Disattivata: con Windows sullo stesso PC l'ora può sfasarsi di un'ora" : DateTime.synced ? "Sincronizzata da internet" : "In attesa della sincronizzazione…"
            clickable: !DateTime.busy
            onClicked: DateTime.setNtp(!DateTime.ntp)

            M3Switch {
                checked: DateTime.ntp
                enabled: !DateTime.busy
                onToggled: DateTime.setNtp(!DateTime.ntp)
            }
        }

        SettingRow {
            icon: "public"
            title: "Fuso orario"
            description: DateTime.errorText || DateTime.timezone.replace(/_/g, " ")
            clickable: true
            onClicked: root.timezoneOpen = !root.timezoneOpen

            MaterialIcon {
                icon: root.timezoneOpen ? "expand_less" : "expand_more"
                size: Theme.icon.medium
                color: Theme.onSurfaceVariant
            }
        }

        Loader {
            x: Theme.spacing.lg
            width: parent.width - Theme.spacing.lg * 2
            height: item ? item.implicitHeight + Theme.spacing.sm : 0
            active: root.timezoneOpen
            visible: active
            sourceComponent: TimezonePicker {}
        }
    }

    SettingsCard {
        width: parent.width
        title: "Sfondo"

        SettingRow {
            icon: "wallpaper"
            title: "Origine"
            description: Wallpaper.mode === "character" && Wallpaper.characterWallpaper === "" ? `${Characters.name} non ha uno sfondo: resta quello attuale` : "Lo sfondo del personaggio cambia insieme a lui"

            SegmentedButtons {
                current: Wallpaper.mode
                options: [
                    {
                        value: "custom",
                        label: "Immagine"
                    },
                    {
                        value: "character",
                        label: "Personaggio"
                    }
                ]
                onSelected: value => value === "character" ? Wallpaper.useCharacter() : Wallpaper.setCustom(Wallpaper.customPath)
            }
        }

        SettingRow {
            icon: "photo_library"
            title: "Scegli un'immagine"
            description: "Dall'angolo dei temi (SUPER+.), immagini di ~/Pictures/Wallpapers"
            clickable: true
            onClicked: GlobalStates.toggle("themes", null)

            MaterialIcon {
                icon: "chevron_right"
                size: Theme.icon.medium
                color: Theme.onSurfaceVariant
            }
        }
    }

    SettingsCard {
        width: parent.width
        title: "Luce notturna"

        SettingRow {
            icon: "nightlight"
            title: "Luce notturna"
            description: "Colori più caldi la sera (hyprsunset)"
            clickable: true
            onClicked: NightLight.toggle()

            M3Switch {
                checked: NightLight.enabled
                onToggled: NightLight.toggle()
            }
        }

        SettingRow {
            icon: "thermostat"
            title: `Temperatura: ${Settings.nightLight.temperature} K`
            description: "Più bassa = più calda"

            M3Slider {
                width: Theme.settings.navWidth
                value: (Settings.nightLight.temperature - 2500) / 4000
                step: 0.05
                onMoved: v => Settings.nightLight.temperature = Math.round((2500 + v * 4000) / 100) * 100
            }
        }
    }
}
