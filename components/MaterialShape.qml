// Forme "giocose" di Material 3 Expressive (cookie, fiore, quadrifoglio, stella morbida…)
// disegnate con QtQuick.Shapes. Ogni forma è una curva polare r(θ) = R·(1 + a·cos(nθ)):
// n = numero di lobi, a = quanto sono pronunciati. a = 0 è un cerchio.
import QtQuick
import QtQuick.Shapes

Shape {
    id: root

    // circle | cookie9 | cookie12 | flower | clover | burst
    property string shape: "circle"
    property color color: "black"

    // [lobi, ampiezza] per ogni forma.
    readonly property var _params: ({
            circle: [0, 0],
            cookie9: [9, 0.06],
            cookie12: [12, 0.045],
            flower: [8, 0.1],
            clover: [4, 0.16],
            burst: [12, 0.08]
        })[shape] ?? [0, 0]

    readonly property list<point> _points: {
        const n = _params[0], a = _params[1];
        const cx = width / 2, cy = height / 2;
        // Raggio massimo = metà del lato minore: la forma non esce mai dal riquadro.
        const r0 = Math.min(width, height) / 2 / (1 + a);
        const steps = 144;
        const pts = [];
        for (let i = 0; i <= steps; i++) {
            const t = i / steps * 2 * Math.PI;
            const r = r0 * (1 + a * Math.cos(n * t));
            pts.push(Qt.point(cx + r * Math.cos(t - Math.PI / 2), cy + r * Math.sin(t - Math.PI / 2)));
        }
        return pts;
    }

    // CurveRenderer: bordi lisci (antialiasing) senza multisampling della finestra.
    preferredRendererType: Shape.CurveRenderer

    ShapePath {
        fillColor: root.color
        strokeWidth: -1
        strokeColor: "transparent"

        PathPolyline {
            path: root._points
        }
    }
}
