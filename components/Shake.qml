// "Scossa" orizzontale di un campo dopo un errore (es. password sbagliata): tre oscillazioni
// sempre più piccole e ritorno a zero con la molla. Si applica a un Translate (`target`).
import QtQuick
import qs.common

SequentialAnimation {
    id: root

    property Translate target
    property real amplitude: Theme.lock.shake

    NumberAnimation {
        target: root.target
        property: "x"
        to: -root.amplitude
        duration: Motion.effectsFastDuration / 2
    }
    NumberAnimation {
        target: root.target
        property: "x"
        to: root.amplitude
        duration: Motion.effectsFastDuration
    }
    NumberAnimation {
        target: root.target
        property: "x"
        to: -root.amplitude / 2
        duration: Motion.effectsFastDuration
    }
    SpatialAnim {
        target: root.target
        property: "x"
        to: 0
        speed: "fast"
    }
}
