// Indicatore della batteria: icona + percentuale. In carica l'icona "respira" piano
// (delight); sotto il 15% diventa color errore.
import QtQuick
import qs.common
import qs.components
import qs.services

StatusIcon {
    id: root

    icon: Battery.icon
    text: `${Math.round(Battery.percentage * 100)}%`
    fill: 1
    color: Battery.low ? Theme.error : Theme.onSurfaceVariant

    // Pulsazione lenta durante la carica. Con "Riduci animazioni" resta ferma.
    SequentialAnimation on opacity {
        running: Battery.charging && !Motion.reduced
        loops: Animation.Infinite
        alwaysRunToEnd: true

        NumberAnimation {
            to: 0.55
            duration: Motion.breathDuration
            easing.type: Easing.InOutSine
        }
        NumberAnimation {
            to: 1
            duration: Motion.breathDuration
            easing.type: Easing.InOutSine
        }
    }
}
