// Testo su una riga che, se non entra in `maxWidth`, scorre lentamente avanti e indietro
// (con una pausa agli estremi). Se entra, è un testo normale.
import QtQuick
import qs.common

Item {
    id: root

    property alias text: label.text
    property alias color: label.color
    property alias font: label.font
    property real maxWidth: 200
    readonly property real overflow: Math.max(0, label.implicitWidth - width)

    implicitWidth: Math.min(label.implicitWidth, maxWidth)
    implicitHeight: label.implicitHeight
    clip: true

    StyledText {
        id: label
    }

    onTextChanged: {
        label.x = 0;
        if (scroll.running)
            scroll.restart();
    }

    SequentialAnimation {
        id: scroll

        running: root.overflow > 0 && root.visible && !Motion.reduced
        loops: Animation.Infinite
        onRunningChanged: if (!running)
            label.x = 0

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
