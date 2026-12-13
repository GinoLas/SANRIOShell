// Una finestra nella panoramica: anteprima catturata all'apertura (ScreencopyView, non dal vivo:
// niente costo continuo) nella sua posizione in scala, con l'icona dell'app finché non arriva.
// Clic = vai a quella finestra; trascinata su un altro workspace = ci viene spostata.
import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Widgets
import qs.common
import qs.components
import qs.services

Item {
    id: root

    required property var toplevel
    property real thumbScale: 1
    // Posizione del monitor: le coordinate di Hyprland sono globali.
    property point origin: Qt.point(0, 0)
    readonly property var ipc: toplevel?.lastIpcObject ?? ({})
    readonly property string appId: toplevel?.wayland?.appId || ipc.class || ""
    readonly property bool hovered: mouse.containsMouse

    // Coordinate della finestra della panoramica (per il trascinamento).
    signal activated
    signal dragMoved(point pos)
    signal dragEnded(point pos)

    x: ((ipc.at?.[0] ?? 0) - origin.x) * thumbScale
    y: ((ipc.at?.[1] ?? 0) - origin.y) * thumbScale
    width: Math.max(Theme.overview.appIconSize, (ipc.size?.[0] ?? 0) * thumbScale)
    height: Math.max(Theme.overview.appIconSize, (ipc.size?.[1] ?? 0) * thumbScale)
    z: ipc.floating ? 1 : 0

    ClippingRectangle {
        anchors.fill: parent
        radius: Theme.shape.small
        color: Theme.surfaceContainerHigh
        border.width: root.hovered ? Theme.borderWidth : 0
        border.color: Theme.primary

        ScreencopyView {
            id: preview

            anchors.fill: parent
            captureSource: root.toplevel?.wayland ?? null
            live: false
            paintCursor: false
        }

        Image {
            anchors.centerIn: parent
            visible: !preview.hasContent
            width: Theme.overview.appIconSize
            height: width
            source: Workspaces.appIcon(root.appId)
            sourceSize: Qt.size(width * 2, height * 2)
        }
    }

    MouseArea {
        id: mouse

        property bool moved: false
        property point pressPos

        anchors.fill: parent
        hoverEnabled: true
        cursorShape: moved ? Qt.ClosedHandCursor : Qt.PointingHandCursor
        preventStealing: true
        onPressed: event => {
            moved = false;
            pressPos = Qt.point(event.x, event.y);
        }
        onPositionChanged: event => {
            if (!pressed)
                return;
            if (!moved && Math.hypot(event.x - pressPos.x, event.y - pressPos.y) < Theme.spacing.sm)
                return;
            moved = true;
            root.dragMoved(mapToItem(null, event.x, event.y));
        }
        onReleased: event => {
            if (moved)
                root.dragEnded(mapToItem(null, event.x, event.y));
            else
                root.activated();
            moved = false;
        }
    }
}
