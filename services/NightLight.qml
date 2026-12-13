pragma Singleton
// Luce notturna con hyprsunset: finché è attiva la shell tiene in vita un processo
// `hyprsunset -t <kelvin>`; spegnerla = terminarlo (lo schermo torna neutro).
// Lo stato è in settings.json, quindi sopravvive ai riavvii della shell.
import QtQuick
import Quickshell
import Quickshell.Io
import qs.common

Singleton {
    id: root

    readonly property bool enabled: Settings.nightLight.enabled
    readonly property int temperature: Settings.nightLight.temperature

    function toggle(): void {
        Settings.nightLight.enabled = !Settings.nightLight.enabled;
    }

    Process {
        running: root.enabled && Settings.loaded
        command: ["hyprsunset", "-t", String(root.temperature)]
    }
}
