// Testo su una riga che, se non entra in `maxWidth`, scorre avanti e indietro (con una pausa
// agli estremi). Se entra, è un testo normale.
// `continuous: true` = scorre di continuo (pannelli, visibili solo per poco). `false` = una sola
// passata quando il testo cambia (se `active`) e poi di continuo solo col mouse sopra: nella barra
// un'animazione infinita ridisegnerebbe la finestra 144 volte al secondo per sempre.
import QtQuick
import qs.common

Item {
    id: root

    property alias text: label.text
    property alias color: label.color
    property alias font: label.font
    property real maxWidth: 200
    property bool continuous: true
    // Permette la passata automatica al cambio di testo (es. solo con la musica in riproduzione).
    property bool active: true
    readonly property real overflow: Math.max(0, label.implicitWidth - width)

    // Una passata richiesta (testo nuovo) e non ancora fatta.
    property bool _once: true
    readonly property bool _wanted: overflow > 0 && visible && !Motion.reduced && (continuous || hover.hovered || (_once && active))

    implicitWidth: Math.min(label.implicitWidth, maxWidth)
    implicitHeight: label.implicitHeight
    clip: true

    on_WantedChanged: {
        if (_wanted) {
            scroll.restart();
        } else {
            scroll.stop();
            label.x = 0;
        }
    }

    onTextChanged: {
        label.x = 0;
        _once = true;
        if (_wanted)
            scroll.restart();
    }

    HoverHandler {
        id: hover
    }

    StyledText {
        id: label
    }

    SequentialAnimation {
        id: scroll

        loops: root.continuous || hover.hovered ? Animation.Infinite : 1
        onFinished: root._once = false

        PauseAnimation {
            duration: Motion.marqueePause
        }
        NumberAnimation {
            target: label
            property: "x"
            to: -root.overflow
            duration: root.overflow / Motion.marqueeSpeed * 1000
        }
        PauseAnimation {
            duration: Motion.marqueePause
        }
        NumberAnimation {
            target: label
            property: "x"
            to: 0
            duration: Motion.spatialDefaultDuration
            easing.type: Easing.InOutCubic
        }
    }
}
