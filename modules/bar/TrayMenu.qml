// Menu di un'icona della tray, disegnato in stile M3 (al posto del menu Qt "nativo").
// Legge le voci con QsMenuOpener; i sottomenu si aprono "dentro" lo stesso popup, con
// una voce "Indietro" in cima. Si chiude quando il mouse ne esce (con un attimo di
// tolleranza), se il mouse non ci entra affatto, scegliendo una voce, con clic fuori o con Esc.
import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Services.SystemTray
import qs.common
import qs.components

PopupWindow {
    id: root

    property SystemTrayItem trayItem: null
    // Pila dei sottomenu aperti (l'ultimo è quello mostrato). var: contiene handle di menu.
    property var stack: []
    readonly property var currentMenu: stack.length > 0 ? stack[stack.length - 1] : trayItem?.menu ?? null

    function openFor(item: SystemTrayItem, anchorItem: Item): void {
        // Riclic sulla stessa icona = chiudi.
        if (visible && trayItem === item) {
            close();
            return;
        }
        trayItem = item;
        stack = [];
        anchor.item = anchorItem;
        visible = true;
        openAnim.restart();
        // Il mouse parte dall'icona: gli diamo il tempo di raggiungere il menu.
        autoClose.interval = Motion.menuReachDelay;
        autoClose.restart();
    }

    function close(): void {
        visible = false;
        stack = [];
        autoClose.stop();
    }

    Timer {
        id: autoClose

        onTriggered: root.close()
    }

    anchor.edges: Edges.Bottom
    anchor.gravity: Edges.Bottom
    // Spazio tra l'icona e il menu.
    anchor.margins.bottom: -Theme.spacing.sm
    anchor.adjustment: PopupAdjustment.Slide | PopupAdjustment.FlipY
    implicitWidth: card.width
    implicitHeight: card.height
    color: "transparent"

    QsMenuOpener {
        id: opener

        menu: root.currentMenu
    }

    HyprlandFocusGrab {
        windows: [root]
        active: root.visible
        onCleared: root.close()
    }

    Rectangle {
        id: card

        width: list.width + Theme.menu.padding * 2
        height: list.height + Theme.menu.padding * 2
        radius: Theme.menu.radius
        color: Theme.surfaceContainer
        transformOrigin: Item.Top
        focus: true
        Keys.onEscapePressed: root.close()

        // Dentro il menu: niente chiusura. Uscendo: chiusura dopo un breve ritardo
        // (se rientri in tempo, il menu resta aperto).
        HoverHandler {
            onHoveredChanged: {
                if (hovered) {
                    autoClose.stop();
                } else if (root.visible) {
                    autoClose.interval = Motion.menuLeaveDelay;
                    autoClose.restart();
                }
            }
        }

        Column {
            id: list

            // Larghezza = la voce più larga (almeno minWidth).
            readonly property real contentWidth: {
                let w = Theme.menu.minWidth;
                for (const c of children)
                    w = Math.max(w, c.implicitWidth);
                return w;
            }

            x: Theme.menu.padding
            y: Theme.menu.padding
            width: contentWidth

            TrayMenuEntry {
                visible: root.stack.length > 0
                width: list.width
                backEntry: true
                onActivated: root.stack = root.stack.slice(0, -1)
            }

            Repeater {
                model: opener.children

                TrayMenuEntry {
                    required property QsMenuEntry modelData

                    entry: modelData
                    width: list.width
                    onActivated: {
                        if (modelData.hasChildren) {
                            root.stack = root.stack.concat([modelData]);
                        } else {
                            modelData.triggered();
                            root.close();
                        }
                    }
                }
            }
        }

        // Apertura: il menu "cade" dall'icona con un piccolo rimbalzo.
        ParallelAnimation {
            id: openAnim

            SpatialAnim {
                target: card
                property: "scale"
                from: 0.85
                to: 1
                speed: "fast"
            }
            EffectAnim {
                target: card
                property: "opacity"
                from: 0
                to: 1
            }
        }
    }
}
