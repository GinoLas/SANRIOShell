// Pagina Suono e luminosità dei quick settings (si apre dalla freccia del volume o cliccando
// l'icona del volume nella barra).
// Volume e muto dell'uscita, microfono, luminosità, dispositivo di uscita, volume per app.
import QtQuick
import qs.common
import qs.components
import qs.services

Item {
    id: root

    implicitWidth: Theme.quickSettings.width
    implicitHeight: content.implicitHeight

    Column {
        id: content

        width: parent.width

        spacing: Theme.panel.sectionGap

        PanelHeader {
            width: parent.width
            title: "Suono"
            subtitle: Audio.muted ? "Audio disattivato" : `Volume al ${Math.round(Audio.volume * 100)}%`
            showBack: true
            onBackClicked: GlobalStates.open("quicksettings", GlobalStates.panelScreen)
            onClicked: GlobalStates.close()
        }

        Column {
            width: parent.width
            spacing: Theme.spacing.xs

            SectionLabel {
                text: "Volume"
            }

            Row {
                width: parent.width
                spacing: Theme.spacing.sm

                IconButton {
                    anchors.verticalCenter: parent.verticalCenter
                    icon: Audio.muted ? "volume_off" : "volume_up"
                    checkable: true
                    checked: !Audio.muted
                    onClicked: Audio.toggleMute()
                }

                M3Slider {
                    anchors.verticalCenter: parent.verticalCenter
                    width: parent.width - Theme.iconButtonSize - parent.spacing
                    value: Audio.muted ? 0 : Audio.volume
                    icon: Audio.icon
                    onMoved: v => Audio.setVolume(v)
                }
            }
        }

        Column {
            visible: Audio.source !== null
            width: parent.width
            spacing: Theme.spacing.xs

            SectionLabel {
                text: "Microfono"
            }

            Row {
                width: parent.width
                spacing: Theme.spacing.sm
                visible: Audio.source !== null

                IconButton {
                    anchors.verticalCenter: parent.verticalCenter
                    icon: Audio.micIcon
                    checkable: true
                    checked: !Audio.micMuted
                    onClicked: Audio.toggleMicMute()
                }

                M3Slider {
                    anchors.verticalCenter: parent.verticalCenter
                    width: parent.width - Theme.iconButtonSize - parent.spacing
                    value: Audio.micMuted ? 0 : Audio.micVolume
                    icon: "mic"
                    activeColor: Theme.tertiary
                    activeContentColor: Theme.onTertiary
                    inactiveColor: Theme.tertiaryContainer
                    inactiveContentColor: Theme.onTertiaryContainer
                    onMoved: v => Audio.setMicVolume(v)
                }
            }
        }

        Column {
            visible: Brightness.available
            width: parent.width
            spacing: Theme.spacing.xs

            SectionLabel {
                text: "Luminosità"
            }

            M3Slider {
                width: parent.width
                visible: Brightness.available
                value: Brightness.brightness
                icon: Brightness.icon
                activeColor: Theme.secondary
                activeContentColor: Theme.onSecondary
                onMoved: v => Brightness.setBrightness(v)
            }
        }

        Column {
            width: parent.width
            spacing: Theme.spacing.xs
            visible: Audio.sinks.length > 0

            SectionLabel {
                text: "Uscita"
            }

            AudioDeviceList {
                width: parent.width
            }
        }

        Column {
            visible: Audio.appStreams.length > 0
            width: parent.width
            spacing: Theme.spacing.xs

            SectionLabel {
                text: "App"
            }

            AppVolumeList {
                width: parent.width
            }
        }
    }
}
