// Icona Material Symbols Rounded (il nome è il testo, il font lo trasforma in simbolo).
// CurveRendering: con il rendering di default i glifi variabili pieni escono rovinati.
import QtQuick

Text {
    id: root

    property string icon: ""
    property real fill: 0
    property int size: Theme.icon.medium

    text: icon
    color: Theme.onSurfaceColor
    font.family: Theme.iconFontFamily
    font.pixelSize: size
    font.variableAxes: ({
            "FILL": root.fill,
            "opsz": root.size,
            "wght": 400
        })
    renderType: Text.CurveRendering
    horizontalAlignment: Text.AlignHCenter
    verticalAlignment: Text.AlignVCenter
}
