// Animazione "a molla" per posizioni e dimensioni (x, y, width, height, radius, scale…).
// Uso: Behavior on width { SpatialAnim {} }   oppure   SpatialAnim { speed: "fast" }
import QtQuick

NumberAnimation {
    // "fast" | "default" | "slow" | "panel" (apertura pannelli) | "panelClose"
    property string speed: "default"

    duration: ({
            fast: Motion.spatialFastDuration,
            slow: Motion.spatialSlowDuration,
            panel: Motion.panelDuration,
            panelClose: Motion.panelCloseDuration
        })[speed] ?? Motion.spatialDefaultDuration
    easing.type: Easing.BezierSpline
    easing.bezierCurve: ({
            fast: Motion.spatialFastCurve,
            slow: Motion.spatialSlowCurve,
            panel: Motion.panelCurve,
            panelClose: Motion.panelCloseCurve
        })[speed] ?? Motion.spatialDefaultCurve
}
