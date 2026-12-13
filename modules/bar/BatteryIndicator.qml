// Indicatore della batteria: icona + percentuale. All'inizio della carica l'icona "respira"
// piano tre volte (delight); sotto il 15% diventa color errore.
import QtQuick
import Quickshell.Services.UPower
import qs.common
import qs.components
import qs.services

StatusIcon {
    id: root

    icon: Battery.icon
    text: `${Math.round(Battery.percentage * 100)}%`
    fill: 1
    color: Battery.low ? Theme.error : Theme.onSurfaceVariant

    // Quando la carica inizia davvero (non "in attesa", es. limite di carica raggiunto) l'icona
    // "respira" tre volte e poi si ferma: un'animazione infinita ridisegna la barra 60 volte al
    // secondo per sempre (misurato: ~14% di CPU fisso).
    readonly property bool reallyCharging: Battery.device?.state === UPowerDeviceState.Charging

    onReallyChargingChanged: if (reallyCharging && !Motion.reduced)
        breath.restart()
    Component.onCompleted: if (reallyCharging && !Motion.reduced)
        breath.restart()

    SequentialAnimation {
        id: breath

        loops: 3

        NumberAnimation {
            target: root
            property: "opacity"
            to: 0.55
            duration: Motion.breathDuration
            easing.type: Easing.InOutSine
        }
        NumberAnimation {
            target: root
            property: "opacity"
            to: 1
            duration: Motion.breathDuration
            easing.type: Easing.InOutSine
        }
    }
}
