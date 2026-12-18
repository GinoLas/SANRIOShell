// Animazione senza rimbalzo per opacità e colori "di effetto" (come common/EffectAnim.qml).
import QtQuick

NumberAnimation {
    property string speed: "default"

    duration: speed === "fast" ? Theme.motion.effectsFast : speed === "slow" ? Theme.motion.effectsSlow : Theme.motion.effectsDefault
    easing.type: Easing.BezierSpline
    easing.bezierCurve: Theme.motion.effectsCurve
}
