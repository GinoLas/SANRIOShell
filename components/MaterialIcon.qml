// Icona del font Material Symbols Rounded: il nome dell'icona è il testo stesso
// (es. "wifi", "volume_up"), il font lo trasforma in simbolo tramite le "ligature".
// `fill` (0→1) usa l'asse variabile FILL del font: pieno per gli stati attivi, animato.
// Delight: quando l'icona cambia (es. volume → muto) fa un piccolo "pop" elastico.
import QtQuick
import qs.common

Text {
    id: root

    property string icon: ""
    property real fill: 0
    property int size: Theme.icon.medium
    property bool animateChanges: true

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
    // Con il rendering di default (distance field) i glifi variabili "pieni" (FILL > 0)
    // escono rovinati; CurveRendering disegna le curve vere del font ed è corretto.
    renderType: Text.CurveRendering
    horizontalAlignment: Text.AlignHCenter
    verticalAlignment: Text.AlignVCenter

    Behavior on fill {
        EffectAnim {}
    }

    onIconChanged: if (animateChanges)
        pop.restart()

    NumberAnimation {
        id: pop

        target: root
        property: "scale"
        from: 0.6
        to: 1
        duration: Motion.spatialFastDuration
        easing.type: Easing.BezierSpline
        easing.bezierCurve: Motion.spatialFastCurve
    }
}
