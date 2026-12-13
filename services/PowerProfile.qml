pragma Singleton
// Profilo energetico tramite power-profiles-daemon (modulo nativo UPower.PowerProfiles).
// Sui ROG asusd sincronizza i profili di power-profiles-daemon con quelli del firmware
// (Silent / Balanced / Performance), quindi basta cambiare quello di sistema.
import QtQuick
import Quickshell
import Quickshell.Services.UPower

Singleton {
    id: root

    // "power-saver" | "balanced" | "performance"
    readonly property string profile: PowerProfiles.profile === PowerProfile.PowerSaver ? "power-saver" : PowerProfiles.profile === PowerProfile.Performance ? "performance" : "balanced"
    readonly property bool hasPerformance: PowerProfiles.hasPerformanceProfile

    readonly property var labels: ({
            "power-saver": "Silenzioso",
            "balanced": "Bilanciato",
            "performance": "Prestazioni"
        })
    readonly property var icons: ({
            "power-saver": "eco",
            "balanced": "balance",
            "performance": "bolt"
        })
    readonly property string label: labels[profile]
    readonly property string icon: icons[profile]

    function set(name: string): void {
        if (name === "power-saver")
            PowerProfiles.profile = PowerProfile.PowerSaver;
        else if (name === "performance" && hasPerformance)
            PowerProfiles.profile = PowerProfile.Performance;
        else
            PowerProfiles.profile = PowerProfile.Balanced;
    }

    function cycle(): void {
        const order = hasPerformance ? ["power-saver", "balanced", "performance"] : ["power-saver", "balanced"];
        set(order[(order.indexOf(profile) + 1) % order.length]);
    }
}
