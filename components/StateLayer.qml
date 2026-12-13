// "State layer" M3: velo colorato sopra un elemento che segnala hover e pressione.
// Va messo come figlio dell'elemento interattivo; prende forma e raggio dal genitore.
import QtQuick
import qs.common

Rectangle {
    property bool hovered: false
    property bool pressed: false

    anchors.fill: parent
    radius: parent.radius ?? 0
    color: Theme.onSurface
    // Opacità ufficiali M3: 8% hover, 10% pressed.
    opacity: pressed ? 0.10 : hovered ? 0.08 : 0

    Behavior on opacity {
        EffectAnim {
            speed: "fast"
        }
    }
}
