// Animazione senza rimbalzo per opacità e altri valori "di effetto".
// Uso: Behavior on opacity { EffectAnim {} }
import QtQuick

NumberAnimation {
    // "fast" | "default" | "slow"
    property string speed: "default"

    duration: speed === "fast" ? Motion.effectsFastDuration : speed === "slow" ? Motion.effectsSlowDuration : Motion.effectsDefaultDuration
    easing.type: Easing.BezierSpline
    easing.bezierCurve: Motion.effectsCurve
}
