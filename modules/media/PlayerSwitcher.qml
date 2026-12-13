// Selettore della fonte MPRIS: un "chip" per ogni lettore (icona + nome). Quello attivo è
// pieno; clic su un altro per controllarlo. Mostrato solo se c'è più di un lettore.
import QtQuick
import Quickshell.Widgets
import qs.common
import qs.components
import qs.services

Flow {
    id: root

    // Sopra la copertina: chip bianchi traslucidi.
    property bool onImage: false

    spacing: Theme.spacing.xs

    Repeater {
        model: Media.players

        Rectangle {
            id: chip

            required property var modelData
            readonly property bool current: modelData === Media.active
            readonly property string iconName: Media.playerIcon(modelData)

            implicitWidth: row.implicitWidth + Theme.spacing.md * 2
            implicitHeight: Theme.iconButtonSize - Theme.spacing.sm
            radius: mouse.pressed ? Theme.shape.small : current ? height / 2 : Theme.shape.small
            readonly property color fg: root.onImage ? Theme.media.onImage : current ? Theme.onSecondaryContainer : Theme.onSurfaceVariant

            color: current ? (root.onImage ? Theme.media.imageButton : Theme.secondaryContainer) : "transparent"
            border.width: current ? 0 : 1
            border.color: root.onImage ? Theme.media.imageTrack : Theme.outlineVariant

            Behavior on radius {
                SpatialAnim {
                    speed: "fast"
                }
            }
            Behavior on color {
                ColorAnim {}
            }

            StateLayer {
                hovered: mouse.containsMouse
                pressed: mouse.pressed
            }

            Row {
                id: row

                anchors.centerIn: parent
                spacing: Theme.spacing.sm

                IconImage {
                    anchors.verticalCenter: parent.verticalCenter
                    visible: chip.iconName !== ""
                    implicitSize: Theme.icon.small
                    source: chip.iconName !== "" ? `image://icon/${chip.iconName}` : ""
                }

                MaterialIcon {
                    anchors.verticalCenter: parent.verticalCenter
                    visible: chip.iconName === ""
                    icon: chip.modelData.isPlaying ? "graphic_eq" : "music_note"
                    size: Theme.icon.small
                    color: chip.fg
                }

                StyledText {
                    anchors.verticalCenter: parent.verticalCenter
                    text: Media.playerName(chip.modelData)
                    color: chip.fg
                    font.pixelSize: Theme.font.labelLarge
                    font.weight: Theme.weight.medium
                }
            }

            MouseArea {
                id: mouse

                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: Media.select(chip.modelData)
            }
        }
    }
}
