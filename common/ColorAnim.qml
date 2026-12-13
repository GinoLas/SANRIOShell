// Animazione dei colori (mai con rimbalzo: un colore "oltre" la destinazione sarebbe sbagliato).
// Uso: Behavior on color { ColorAnim {} }
import QtQuick

ColorAnimation {
    duration: Motion.effectsDefaultDuration
    easing.type: Easing.BezierSpline
    easing.bezierCurve: Motion.effectsCurve
}
