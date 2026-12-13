// Emoji (prefisso ":"): griglia che scorre, nome dell'emoji selezionata sopra.
// Frecce per muoversi, Invio = copia negli appunti e chiude. Nomi in inglese.
import QtQuick
import qs.common
import qs.components
import qs.services

Column {
    id: root

    property string query: ""
    readonly property var results: Emoji.search(query)

    function move(dx: int, dy: int): void {
        if (grid.count > 0)
            grid.currentIndex = Math.max(0, Math.min(grid.count - 1, grid.currentIndex + dx + dy * Theme.launcher.emojiColumns));
    }

    function activate(): void {
        const e = results[grid.currentIndex];
        if (!e)
            return;
        Emoji.copy(e.e);
        GlobalStates.close();
    }

    function remove(): void {
    }

    spacing: Theme.spacing.sm
    onResultsChanged: grid.currentIndex = 0

    StyledText {
        width: parent.width
        leftPadding: Theme.spacing.sm
        elide: Text.ElideRight
        text: grid.count === 0 ? "Nessuna emoji trovata (i nomi sono in inglese: cat, heart, star…)" : (root.results[grid.currentIndex]?.n ?? "")
        color: Theme.onSurfaceVariant
        font.pixelSize: Theme.font.labelLarge
    }

    GridView {
        id: grid

        width: Theme.launcher.emojiColumns * Theme.launcher.emojiCell
        anchors.horizontalCenter: parent.horizontalCenter
        height: Math.min(Math.ceil(count / Theme.launcher.emojiColumns), Theme.launcher.emojiVisibleRows) * Theme.launcher.emojiCell
        cellWidth: Theme.launcher.emojiCell
        cellHeight: Theme.launcher.emojiCell
        clip: true
        boundsBehavior: Flickable.StopAtBounds
        model: root.results

        delegate: Rectangle {
            required property var modelData
            required property int index
            readonly property bool current: index === grid.currentIndex

            width: grid.cellWidth
            height: grid.cellHeight
            radius: current ? Theme.shape.large : width / 2
            color: current ? Theme.primaryContainer : "transparent"

            Behavior on radius {
                SpatialAnim {
                    speed: "fast"
                }
            }

            StateLayer {
                hovered: mouse.containsMouse && !parent.current
                pressed: mouse.pressed
            }

            Text {
                anchors.centerIn: parent
                text: modelData.e
                font.family: "Noto Color Emoji"
                font.pixelSize: Theme.launcher.emojiSize
                scale: parent.current ? 1.15 : 1

                Behavior on scale {
                    SpatialAnim {
                        speed: "fast"
                    }
                }
            }

            MouseArea {
                id: mouse

                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onPositionChanged: grid.currentIndex = index
                onClicked: {
                    grid.currentIndex = index;
                    root.activate();
                }
            }
        }
    }
}
