// Barra di avanzamento M3 Expressive per la musica: la parte già ascoltata è un'onda che
// scorre mentre il brano suona (si appiattisce in pausa), il resto è una linea dritta.
// Trascinando la maniglia si sceglie il punto; al rilascio emette `seekRequested(valore 0–1)`.
import QtQuick
import QtQuick.Shapes
import qs.common

Item {
    id: root

    property real value: 0
    property bool playing: false
    // Onda disegnata ma ferma (niente animazione infinita: es. widget del desktop, sempre visibile).
    property bool still: false
    property bool interactive: true
    property color activeColor: Theme.primary
    property color inactiveColor: Theme.secondaryContainer

    signal seekRequested(real value)

    // Durante il trascinamento si mostra il punto scelto, non la posizione reale.
    property real dragValue: -1
    readonly property real shown: Math.max(0, Math.min(1, dragValue >= 0 ? dragValue : value))
    readonly property real gap: Theme.slider.handleGap
    readonly property real handleX: shown * (width - Theme.slider.handleWidth)

    property real amplitude: playing ? Theme.media.waveAmplitude : 0
    property real phase: 0

    implicitHeight: Theme.media.progressHeight

    Behavior on amplitude {
        EffectAnim {
            speed: "slow"
        }
    }

    NumberAnimation on phase {
        from: 0
        to: 2 * Math.PI
        duration: Motion.waveDuration
        loops: Animation.Infinite
        running: root.playing && root.visible && !root.still && !Motion.reduced
    }

    // Parte ascoltata: onda sinusoidale da 0 fino a poco prima della maniglia.
    Shape {
        anchors.fill: parent
        preferredRendererType: Shape.CurveRenderer

        ShapePath {
            strokeColor: root.activeColor
            strokeWidth: Theme.media.strokeWidth
            fillColor: "transparent"
            capStyle: ShapePath.RoundCap

            PathPolyline {
                path: {
                    const end = Math.max(0, root.handleX - root.gap);
                    const mid = root.height / 2;
                    const pts = [];
                    for (let x = 0; x <= end; x += 2)
                        pts.push(Qt.point(x, mid + root.amplitude * Math.sin(x / Theme.media.waveLength * 2 * Math.PI - root.phase)));
                    if (pts.length === 0)
                        pts.push(Qt.point(0, mid));
                    return pts;
                }
            }
        }
    }

    // Parte da ascoltare: linea dritta.
    Rectangle {
        x: root.handleX + Theme.slider.handleWidth + root.gap
        width: Math.max(0, root.width - x)
        height: Theme.media.strokeWidth
        anchors.verticalCenter: parent.verticalCenter
        radius: height / 2
        color: root.inactiveColor
    }

    Rectangle {
        x: root.handleX
        anchors.verticalCenter: parent.verticalCenter
        width: mouse.pressed ? Theme.slider.handlePressedWidth : Theme.slider.handleWidth
        height: root.height - Theme.spacing.xs
        radius: width / 2
        color: root.activeColor

        Behavior on width {
            SpatialAnim {
                speed: "fast"
            }
        }
    }

    MouseArea {
        id: mouse

        anchors.fill: parent
        enabled: root.interactive
        cursorShape: root.interactive ? Qt.PointingHandCursor : Qt.ArrowCursor
        preventStealing: true
        function valueAt(x: real): real {
            return Math.max(0, Math.min(1, x / root.width));
        }
        onPressed: event => root.dragValue = valueAt(event.x)
        onPositionChanged: event => {
            if (pressed)
                root.dragValue = valueAt(event.x);
        }
        onReleased: {
            root.seekRequested(root.dragValue);
            root.dragValue = -1;
        }
    }
}
