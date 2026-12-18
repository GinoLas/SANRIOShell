// Animazione "a molla" per posizioni e dimensioni (come common/SpatialAnim.qml della shell).
import QtQuick

NumberAnimation {
    // "fast" | "default" | "slow"
    property string speed: "default"

    duration: speed === "fast" ? Theme.motion.spatialFast : speed === "slow" ? Theme.motion.spatialSlow : Theme.motion.spatialDefault
    easing.type: Easing.BezierSpline
    easing.bezierCurve: speed === "fast" ? Theme.motion.spatialFastCurve : speed === "slow" ? Theme.motion.spatialSlowCurve : Theme.motion.spatialDefaultCurve
}
