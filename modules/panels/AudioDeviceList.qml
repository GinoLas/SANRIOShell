// Elenco dei dispositivi di uscita: quello attivo è evidenziato (primaryContainer, icona
// piena); clic su un altro per spostarci l'audio.
import QtQuick
import qs.common
import qs.components
import qs.services

Column {
    id: root

    spacing: Theme.spacing.xxs

    Repeater {
        model: Audio.sinks

        Rectangle {
            id: entry

            required property var modelData
            readonly property bool current: modelData === Audio.sink

            width: root.width
            height: Theme.menu.itemHeight
            radius: mouse.pressed ? Theme.shape.small : current ? height / 2 : Theme.shape.medium
            color: current ? Theme.primaryContainer : "transparent"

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
                anchors.left: parent.left
                anchors.leftMargin: Theme.spacing.md
                anchors.right: parent.right
                anchors.rightMargin: Theme.spacing.md
                anchors.verticalCenter: parent.verticalCenter
                spacing: Theme.spacing.md

                MaterialIcon {
                    anchors.verticalCenter: parent.verticalCenter
                    icon: Audio.deviceIcon(entry.modelData)
                    fill: entry.current ? 1 : 0
                    size: Theme.icon.small
                    color: entry.current ? Theme.onPrimaryContainer : Theme.onSurfaceVariant
                }

                StyledText {
                    anchors.verticalCenter: parent.verticalCenter
                    width: parent.width - Theme.icon.small - parent.spacing
                    text: Audio.nodeName(entry.modelData)
                    elide: Text.ElideRight
                    color: entry.current ? Theme.onPrimaryContainer : Theme.onSurface
                    font.weight: entry.current ? Theme.weight.semibold : Theme.weight.regular
                }
            }

            MouseArea {
                id: mouse

                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: Audio.setDefaultSink(entry.modelData)
            }
        }
    }
}
