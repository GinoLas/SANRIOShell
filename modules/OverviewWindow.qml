// Panoramica dei workspace (SUPER+Tab): sopra tutto, sul monitor col focus, le miniature di
// tutti i workspace con le finestre. Clic su un workspace o su una finestra = ci vai;
// trascina una finestra su un altro workspace per spostarla. Tastiera: frecce, Invio, 1–9, Esc.
// Esiste solo mentre è aperta (LazyLoader in shell.qml): le anteprime si catturano all'apertura.
import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland
import qs.common
import qs.components
import qs.services

PanelWindow {
    id: root

    // Un workspace vuoto in più dopo l'ultimo occupato: ci si può trascinare una finestra.
    readonly property int count: Math.max(Workspaces.minShown, Workspaces.highestOccupiedId + 1)
    readonly property int columns: Math.min(count, Theme.overview.columns)
    readonly property int activeId: Workspaces.activeIdFor(screen)
    property int selected: activeId
    property bool shown: false
    // Trascinamento in corso: finestra, posizione del fantasma, workspace sotto il mouse.
    property var dragged: null
    property point dragPos: Qt.point(0, 0)
    property int dropTarget: -1

    function close(): void {
        GlobalStates.overviewOpen = false;
    }

    function goTo(wsId: int): void {
        Workspaces.focus(wsId);
        close();
    }

    function address(toplevel: var): string {
        const a = toplevel?.lastIpcObject?.address || toplevel?.address || "";
        return a.startsWith("0x") ? a : `0x${a}`;
    }

    function focusWindow(toplevel: var): void {
        Hyprland.dispatch(`hl.dsp.focus({ window = "address:${address(toplevel)}" })`);
        close();
    }

    // follow = false: la vista resta dov'è, si sposta solo la finestra.
    function moveWindow(toplevel: var, wsId: int): void {
        Hyprland.dispatch(`hl.dsp.window.move({ workspace = ${wsId}, window = "address:${address(toplevel)}", follow = false })`);
        Hyprland.refreshToplevels();
    }

    function cardAt(pos: point): int {
        for (let i = 0; i < cards.count; i++) {
            const card = cards.itemAt(i);
            const p = card.mapFromItem(null, pos.x, pos.y);
            if (card.contains(p))
                return card.wsId;
        }
        return -1;
    }

    screen: GlobalStates.focusedScreen
    color: "transparent"
    anchors {
        top: true
        bottom: true
        left: true
        right: true
    }
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "quickshell:overview"
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive

    Component.onCompleted: {
        // Posizioni e misure delle finestre sono in lastIpcObject: vanno aggiornate ora.
        Hyprland.refreshToplevels();
        shown = true;
        keys.forceActiveFocus();
    }

    Rectangle {
        anchors.fill: parent
        color: Theme.scrim
        opacity: root.shown ? Theme.session.scrimOpacity : 0

        Behavior on opacity {
            EffectAnim {}
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.close()
        }
    }

    Item {
        id: keys

        anchors.fill: parent
        focus: true
        Keys.onPressed: event => {
            const n = event.key - Qt.Key_0;
            if (event.key === Qt.Key_Escape)
                root.close();
            else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter)
                root.goTo(root.selected);
            else if (event.key === Qt.Key_Right || event.key === Qt.Key_Tab)
                root.selected = Math.min(root.count, root.selected + 1);
            else if (event.key === Qt.Key_Left || event.key === Qt.Key_Backtab)
                root.selected = Math.max(1, root.selected - 1);
            else if (event.key === Qt.Key_Down)
                root.selected = Math.min(root.count, root.selected + root.columns);
            else if (event.key === Qt.Key_Up)
                root.selected = Math.max(1, root.selected - root.columns);
            else if (n >= 1 && n <= 9 && n <= root.count)
                root.goTo(n);
            else
                return;
            event.accepted = true;
        }
    }

    Grid {
        anchors.centerIn: parent
        columns: root.columns
        spacing: Theme.overview.gap
        opacity: root.shown ? 1 : 0
        scale: root.shown ? 1 : 0.9

        Behavior on opacity {
            EffectAnim {}
        }
        Behavior on scale {
            SpatialAnim {
                speed: "panel"
            }
        }

        Repeater {
            id: cards

            model: root.count

            OverviewWorkspace {
                required property int index

                wsId: index + 1
                screen: root.screen
                active: wsId === root.activeId
                selected: wsId === root.selected
                dropHover: root.dragged !== null && root.dropTarget === wsId
                onClicked: root.goTo(wsId)
                onWindowActivated: t => root.focusWindow(t)
                onWindowDragMoved: (t, pos) => {
                    root.dragged = t;
                    root.dragPos = pos;
                    root.dropTarget = root.cardAt(pos);
                }
                onWindowDragEnded: (t, pos) => {
                    const target = root.cardAt(pos);
                    if (target > 0 && target !== t.workspace?.id)
                        root.moveWindow(t, target);
                    root.dragged = null;
                    root.dropTarget = -1;
                }
            }
        }
    }

    // "Fantasma" della finestra trascinata: l'icona dell'app sotto il mouse.
    Rectangle {
        visible: root.dragged !== null
        x: root.dragPos.x - width / 2
        y: root.dragPos.y - height / 2
        width: Theme.overview.appIconSize + Theme.spacing.md * 2
        height: width
        radius: Theme.shape.large
        color: Theme.primaryContainer

        Image {
            anchors.centerIn: parent
            width: Theme.overview.appIconSize
            height: width
            source: Workspaces.appIcon(root.dragged?.wayland?.appId || root.dragged?.lastIpcObject?.class || "")
            sourceSize: Qt.size(width * 2, height * 2)
        }
    }
}
