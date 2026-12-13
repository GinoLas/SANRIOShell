// Griglia dei personaggi (colonne da Theme, scorre in verticale): avatar nella forma del
// personaggio, nome e anteprima della palette. Usata dall'angolo dei temi e dal menu della shell. Quello attivo è su primaryContainer con angoli più squadrati; clic = attivalo
// (tutta la shell cambia colori con una transizione).
import QtQuick
import qs.common
import qs.components

GridView {
    id: root

    cellWidth: width / Theme.themes.characterColumns
    cellHeight: Theme.themes.characterCellHeight
    clip: true
    boundsBehavior: Flickable.StopAtBounds
    model: Characters.list

    delegate: Item {
        id: cell

        required property var modelData
        readonly property bool current: modelData.id === Characters.currentId

        width: root.cellWidth
        height: root.cellHeight

        Rectangle {
            anchors.fill: parent
            anchors.margins: Theme.spacing.xxs
            radius: mouse.pressed ? Theme.shape.medium : cell.current ? Theme.shape.extraLarge : Theme.shape.large
            color: cell.current ? Theme.primaryContainer : "transparent"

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

            Column {
                anchors.centerIn: parent
                spacing: Theme.spacing.sm

                CharacterAvatar {
                    anchors.horizontalCenter: parent.horizontalCenter
                    width: Theme.themes.characterAvatarSize
                    height: width
                    characterId: cell.modelData.id
                    name: cell.modelData.name
                    shape: cell.modelData.shape ?? "cookie9"
                    scale: mouse.pressed ? Theme.pressedScale : 1

                    Behavior on scale {
                        SpatialAnim {
                            speed: "fast"
                        }
                    }
                }

                StyledText {
                    anchors.horizontalCenter: parent.horizontalCenter
                    width: root.cellWidth - Theme.spacing.md
                    horizontalAlignment: Text.AlignHCenter
                    elide: Text.ElideRight
                    text: cell.modelData.name
                    color: cell.current ? Theme.onPrimaryContainer : Theme.onSurface
                    font.pixelSize: Theme.font.labelLarge
                    font.weight: cell.current ? Theme.weight.bold : Theme.weight.medium
                }

                PaletteSwatch {
                    anchors.horizontalCenter: parent.horizontalCenter
                    character: cell.modelData
                }
            }

            MouseArea {
                id: mouse

                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: Characters.set(cell.modelData.id)
            }
        }
    }
}
