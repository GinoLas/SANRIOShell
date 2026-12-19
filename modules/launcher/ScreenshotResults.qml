// Screenshot (prefisso "@"): miniature degli ultimi screenshot, i più recenti prima, filtrabili
// per data o nome ("@oggi", "@ieri", "@13 dic"). Invio = copia l'immagine negli appunti,
// Ctrl+Invio = apri, Maiusc+Canc = sposta nel cestino. Le miniature si possono anche trascinare
// in un'app (chat, email) come file.
import QtQuick
import Quickshell.Widgets
import qs.common
import qs.components
import qs.services

Column {
    id: root

    property string query: ""
    readonly property var results: ScreenshotGallery.search(query)
    readonly property real cell: width / Theme.launcher.shotsColumns

    function move(dx: int, dy: int): void {
        if (grid.count > 0)
            grid.currentIndex = Math.max(0, Math.min(grid.count - 1, grid.currentIndex + dx + dy * Theme.launcher.shotsColumns));
    }

    function activate(modifiers: int): void {
        const s = results[grid.currentIndex];
        if (!s)
            return;
        if (modifiers & Qt.ControlModifier)
            ScreenshotGallery.open(s.path);
        else
            ScreenshotGallery.copy(s.path);
        GlobalStates.close();
    }

    function remove(): void {
        const s = results[grid.currentIndex];
        if (s)
            ScreenshotGallery.trash(s.path);
    }

    spacing: Theme.spacing.sm
    Component.onCompleted: ScreenshotGallery.reload()
    onResultsChanged: grid.currentIndex = Math.min(grid.currentIndex, Math.max(0, results.length - 1))

    StyledText {
        width: parent.width
        leftPadding: Theme.spacing.sm
        elide: Text.ElideRight
        text: grid.count === 0 ? "Nessuno screenshot" : `${ScreenshotGallery.label(root.results[grid.currentIndex] ?? {})} · Invio copia · Ctrl+Invio apre · Maiusc+Canc cestino`
        color: Theme.onSurfaceVariant
        font.pixelSize: Theme.font.labelLarge
    }

    GridView {
        id: grid

        width: parent.width
        height: Math.min(Math.ceil(count / Theme.launcher.shotsColumns), Theme.launcher.shotsVisibleRows) * cellHeight
        cellWidth: root.cell
        cellHeight: Math.round(root.cell * 9 / 16)
        clip: true
        boundsBehavior: Flickable.StopAtBounds
        model: root.results

        delegate: Item {
            id: shot

            required property var modelData
            required property int index
            readonly property bool current: index === grid.currentIndex

            width: grid.cellWidth
            height: grid.cellHeight

            Rectangle {
                id: frame

                anchors.fill: parent
                anchors.margins: Theme.spacing.xs
                radius: Theme.shape.medium
                color: Theme.surfaceContainerHighest
                border.width: shot.current ? Theme.borderWidth * 2 : 0
                border.color: Theme.primary
                scale: shot.current ? 1 : 0.96

                Behavior on scale {
                    SpatialAnim {
                        speed: "fast"
                    }
                }

                ClippingRectangle {
                    anchors.fill: parent
                    anchors.margins: frame.border.width
                    radius: frame.radius - frame.border.width
                    color: "transparent"

                    Image {
                        anchors.fill: parent
                        source: `file://${shot.modelData.path}`
                        sourceSize.width: root.cell * 2
                        fillMode: Image.PreserveAspectCrop
                        asynchronous: true
                        cache: true
                    }
                }
            }

            // Trascinando la miniatura fuori dal launcher arriva come file (text/uri-list).
            Item {
                id: dragProxy

                Drag.active: mouse.drag.active
                Drag.dragType: Drag.Automatic
                Drag.supportedActions: Qt.CopyAction
                Drag.mimeData: ({
                        "text/uri-list": `file://${shot.modelData.path}`
                    })
            }

            MouseArea {
                id: mouse

                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                drag.target: dragProxy
                onEntered: grid.currentIndex = shot.index
                onClicked: event => {
                    grid.currentIndex = shot.index;
                    root.activate(event.modifiers);
                }
            }
        }
    }
}
