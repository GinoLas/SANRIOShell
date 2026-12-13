// Finestra dei toast: in alto a destra, sotto la barra, sul monitor col focus.
// È una finestra trasparente alta quanto serve; la maschera di input copre solo i toast,
// così i clic sul resto arrivano alle finestre sotto. Al massimo Theme.notifications.maxToasts.
import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.common
import qs.services

PanelWindow {
    id: root

    screen: GlobalStates.focusedScreen
    visible: NotificationService.popups.length > 0
    color: "transparent"

    anchors {
        top: true
        right: true
    }
    margins {
        top: Theme.spacing.sm
        right: Theme.bar.sideMargin
    }

    // Rispetta la zona esclusiva della barra: compare subito sotto.
    exclusionMode: ExclusionMode.Normal
    exclusiveZone: 0
    WlrLayershell.namespace: "quickshell:notifications"
    WlrLayershell.layer: WlrLayer.Overlay
    // Serve la tastiera solo per la risposta in linea (clic sul campo).
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.OnDemand

    // Spazio per l'ombra ai lati.
    implicitWidth: Theme.notifications.width + Theme.spacing.xl
    implicitHeight: Math.max(1, column.implicitHeight + Theme.spacing.xl)

    mask: Region {
        item: column
    }

    Column {
        id: column

        x: Theme.spacing.xl / 2
        y: Theme.spacing.xs

        // I toast sotto scorrono con la molla quando uno entra o esce.
        move: Transition {
            SpatialAnim {
                property: "y"
                speed: "fast"
            }
        }

        Repeater {
            model: ScriptModel {
                values: NotificationService.popups.slice(0, Theme.notifications.maxToasts)
            }

            NotificationToast {}
        }
    }
}
