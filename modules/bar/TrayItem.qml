// Una singola icona della system tray.
// Sinistro = azione principale dell'app (o menu, se l'app ha solo il menu);
// destro = menu; centrale = azione secondaria; rotellina = inoltrata all'app.
import QtQuick
import Quickshell.Services.SystemTray
import Quickshell.Widgets
import qs.common
import qs.components

Item {
    id: root

    required property SystemTrayItem modelData

    signal menuRequested(SystemTrayItem item, Item anchor)

    implicitWidth: Theme.bar.pillHeight - Theme.spacing.xs * 2
    implicitHeight: implicitWidth

    Rectangle {
        anchors.fill: parent
        radius: mouse.pressed ? Theme.shape.small : height / 2
        color: "transparent"

        Behavior on radius {
            SpatialAnim {
                speed: "fast"
            }
        }

        StateLayer {
            hovered: mouse.containsMouse
            pressed: mouse.pressed
        }
    }

    IconImage {
        anchors.centerIn: parent
        implicitSize: Theme.icon.small
        source: root.modelData.icon
        scale: mouse.pressed ? Theme.pressedScale : 1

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
        acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
        cursorShape: Qt.PointingHandCursor
        onClicked: event => {
            const item = root.modelData;
            if (event.button === Qt.MiddleButton)
                item.secondaryActivate();
            else if (event.button === Qt.RightButton || item.onlyMenu) {
                if (item.hasMenu)
                    root.menuRequested(item, root);
            } else
                item.activate();
        }
        onWheel: event => root.modelData.scroll(event.angleDelta.y, false)
    }
}
