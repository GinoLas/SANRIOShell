// Animazione "a molla" per posizioni e dimensioni (x, y, width, height, radius, scale…).
// Uso: Behavior on width { SpatialAnim {} }   oppure   SpatialAnim { speed: "fast" }
import QtQuick

NumberAnimation {
    // "fast" | "default" | "slow"
    property string speed: "default"

    duration: speed === "fast" ? Motion.spatialFastDuration : speed === "slow" ? Motion.spatialSlowDuration : Motion.spatialDefaultDuration
    easing.type: Easing.BezierSpline
    easing.bezierCurve: speed === "fast" ? Motion.spatialFastCurve : speed === "slow" ? Motion.spatialSlowCurve : Motion.spatialDefaultCurve
}
