pragma Singleton
// Batteria del portatile tramite il modulo nativo UPower di Quickshell.
// Usa il "display device" di UPower: la batteria aggregata che le interfacce devono mostrare.
import QtQuick
import Quickshell
import Quickshell.Services.UPower

Singleton {
    id: root

    readonly property UPowerDevice device: UPower.displayDevice
    readonly property bool available: device?.isLaptopBattery ?? false
    // 0.0 – 1.0
    readonly property real percentage: device?.percentage ?? 0
    readonly property bool pluggedIn: !UPower.onBattery
    readonly property bool charging: device?.state === UPowerDeviceState.Charging || device?.state === UPowerDeviceState.PendingCharge
    readonly property bool full: device?.state === UPowerDeviceState.FullyCharged
    readonly property bool low: !pluggedIn && percentage <= 0.15
    readonly property bool critical: !pluggedIn && percentage <= 0.05
    // Secondi; 0 se UPower non lo sa ancora.
    readonly property real timeToEmpty: device?.timeToEmpty ?? 0
    readonly property real timeToFull: device?.timeToFull ?? 0

    readonly property string icon: {
        if (full || (pluggedIn && percentage >= 0.99))
            return "battery_charging_full";
        if (charging) {
            const steps = [20, 30, 50, 60, 80, 90];
            const pct = percentage * 100;
            const s = steps.find(x => pct <= x) ?? 90;
            return `battery_charging_${s}`;
        }
        if (percentage >= 0.95)
            return "battery_full";
        // battery_0_bar … battery_6_bar
        return `battery_${Math.min(6, Math.floor(percentage * 7))}_bar`;
    }

    // "1 h 25 min" / "25 min"; "" se sconosciuto.
    function formatDuration(seconds: real): string {
        if (seconds <= 0)
            return "";
        const h = Math.floor(seconds / 3600);
        const m = Math.round((seconds % 3600) / 60);
        return h > 0 ? `${h} h ${m} min` : `${m} min`;
    }
}
