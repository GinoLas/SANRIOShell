// Animazione usata solo da Theme per sfumare i colori al cambio di personaggio.
import QtQuick

ColorAnimation {
    duration: Motion.themeDuration
    easing.type: Easing.BezierSpline
    easing.bezierCurve: Motion.emphasizedCurve
}
