// Finestra dell'OSD: una pillola verticale sul bordo destro del monitor col focus,
// in stile Android. Entra scivolando da destra con una molla e non intercetta mai il
// mouse (maschera di input vuota). Resta "mappata" solo mentre è visibile o si sta nascondendo.
import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.common

PanelWindow {
    id: root

    property bool shown: false
    property string kind: "volume"

    screen: GlobalStates.focusedScreen
    anchors.right: true
    implicitWidth: Theme.osd.width + Theme.osd.margin * 2
    implicitHeight: Theme.osd.height + Theme.osd.margin * 2
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "quickshell:osd"
    color: "transparent"
    // Region vuota = nessuna zona riceve input: i clic passano alle finestre sotto.
    mask: Region {}
    visible: shown || slider.x < width

    OsdSlider {
        id: slider

        kind: root.kind
        y: Theme.osd.margin
        // Nascosto = appena oltre il bordo destro della finestra (fuori dallo schermo).
        x: root.shown ? Theme.osd.margin : root.width
        opacity: root.shown ? 1 : 0

        Behavior on x {
            SpatialAnim {}
        }
        Behavior on opacity {
            EffectAnim {}
        }
    }
}
