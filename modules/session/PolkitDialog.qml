// Finestra della richiesta di polkit: sopra tutto, sul monitor col focus, velo scuro e scheda
// centrale (come il menu sessione). Prende la tastiera in esclusiva finché c'è una richiesta.
// Clic sul velo = annulla. Il contenuto è in PolkitCard.
import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.common
import qs.services

PanelWindow {
    id: root

    readonly property bool open: PolkitService.active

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
    WlrLayershell.namespace: "quickshell:polkit"
    WlrLayershell.keyboardFocus: open ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

    onOpenChanged: if (open)
        card.focusField()

    Rectangle {
        id: scrim

        anchors.fill: parent
        color: Theme.scrim
        opacity: root.open ? Theme.session.scrimOpacity : 0

        Behavior on opacity {
            EffectAnim {}
        }

        MouseArea {
            anchors.fill: parent
            onClicked: PolkitService.cancel()
        }
    }

    PolkitCard {
        id: card

        anchors.centerIn: parent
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
