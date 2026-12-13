// Menu sessione (SUPER+Esc o ⏻ nei quick settings): finestra sopra tutto, sul monitor col
// focus, con velo scuro e scheda centrale che entra con un rimbalzo. Prende la tastiera in
// esclusiva finché è aperto. Il contenuto è in SessionCard.
import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.common
import qs.services

PanelWindow {
    id: root

    readonly property bool open: GlobalStates.sessionMenuOpen && !LockService.locked

    screen: GlobalStates.focusedScreen
    // Resta visibile durante l'animazione di chiusura.
    visible: open || scrim.opacity > 0
    color: "transparent"
    anchors {
        top: true
        bottom: true
        left: true
        right: true
    }
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "quickshell:session"
    WlrLayershell.keyboardFocus: open ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

    onOpenChanged: if (open)
        Session.refresh()

    Rectangle {
        id: scrim

        anchors.fill: parent
        color: Theme.scrim
        opacity: root.open ? Theme.session.scrimOpacity : 0

        Behavior on opacity {
            EffectAnim {}
        }

        // Clic fuori dalla scheda = chiudi.
        MouseArea {
            anchors.fill: parent
            onClicked: GlobalStates.sessionMenuOpen = false
        }
    }

    SessionCard {
        anchors.centerIn: parent
        active: root.open
        opacity: root.open ? 1 : 0
        scale: root.open ? 1 : 0.8

        Behavior on opacity {
            EffectAnim {}
        }
        Behavior on scale {
            SpatialAnim {
                speed: root.open ? "panel" : "fast"
            }
        }
    }
}
