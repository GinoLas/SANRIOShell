// Icona del font Material Symbols Rounded: il nome dell'icona è il testo stesso
// (es. "wifi", "volume_up"), il font lo trasforma in simbolo tramite le "ligature".
// `fill` (0→1) usa l'asse variabile FILL del font: pieno per gli stati attivi, animato.
import QtQuick
import qs.common

Text {
    id: root

    property string icon: ""
    property real fill: 0
    property int size: Theme.icon.medium

    text: icon
    color: Theme.onSurface
    font.family: Theme.iconFontFamily
    font.pixelSize: size
    // opsz = dimensione ottica: tratti calibrati per la grandezza a cui l'icona è disegnata.
    font.variableAxes: ({
            "FILL": root.fill,
            "opsz": root.size,
            "wght": 400
        })
    horizontalAlignment: Text.AlignHCenter
    verticalAlignment: Text.AlignVCenter

    Behavior on fill {
        EffectAnim {}
    }
}
