// Griglia degli sfondi di ~/Pictures/Wallpapers (2 per riga, 16:9, scorre in verticale).
// Miniature caricate in background e ridotte (sourceSize) per non pesare in memoria.
// Quello in uso ha un bordo primary e un segno di spunta.
import QtQuick
import Quickshell.Widgets
import qs.common
import qs.components
import qs.services

GridView {
    id: root

    cellWidth: width / Theme.themes.wallpaperColumns
    cellHeight: (cellWidth - Theme.spacing.sm) * 9 / 16 + Theme.spacing.sm
    clip: true
    boundsBehavior: Flickable.StopAtBounds
    model: Wallpaper.images

    StyledText {
        anchors.centerIn: parent
        visible: root.count === 0
        width: parent.width
        wrapMode: Text.WordWrap
        horizontalAlignment: Text.AlignHCenter
        text: `Nessuna immagine in ${Wallpaper.directory.replace(/^.*\/(Pictures)/, "~/$1")}`
        color: Theme.onSurfaceVariant
    }

    delegate: Item {
        id: cell

        required property string filePath
        required property string fileName
        readonly property bool current: Wallpaper.mode === "custom" && Wallpaper.customPath === filePath

        width: root.cellWidth
        height: root.cellHeight

        ClippingRectangle {
            id: thumb

            anchors.fill: parent
            anchors.margins: Theme.spacing.xs
            radius: mouse.pressed ? Theme.shape.small : cell.current ? Theme.shape.extraLarge : Theme.themes.thumbRadius
            color: Theme.surfaceContainerHighest
            scale: mouse.pressed ? Theme.pressedScale : 1

            Behavior on radius {
                SpatialAnim {
                    speed: "fast"
                }
            }
            Behavior on scale {
                SpatialAnim {
                    speed: "fast"
                }
            }

            Image {
                anchors.fill: parent
                source: `file://${cell.filePath}`
                fillMode: Image.PreserveAspectCrop
                asynchronous: true
                sourceSize.width: thumb.width * 2
                opacity: status === Image.Ready ? 1 : 0

                Behavior on opacity {
                    EffectAnim {}
                }
            }

            StateLayer {
                hovered: mouse.containsMouse
                pressed: mouse.pressed
                color: Theme.media.onImage
            }
        }

        // Bordo e spunta dello sfondo in uso (fuori dal ritaglio, così il bordo è intero).
        Rectangle {
            anchors.fill: thumb
            scale: thumb.scale
            radius: thumb.radius
            color: "transparent"
            border.width: Theme.themes.selectionWidth
            border.color: Theme.primary
            visible: cell.current
        }

        Rectangle {
            visible: cell.current
            anchors.top: thumb.top
            anchors.right: thumb.right
            anchors.margins: Theme.spacing.sm
            width: Theme.icon.medium + Theme.spacing.xs
            height: width
            radius: width / 2
            color: Theme.primary

            MaterialIcon {
                anchors.centerIn: parent
                icon: "check"
                size: Theme.icon.small
                color: Theme.onPrimary
            }
        }

        MouseArea {
            id: mouse

            anchors.fill: thumb
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: Wallpaper.setCustom(cell.filePath)
        }
    }
}
