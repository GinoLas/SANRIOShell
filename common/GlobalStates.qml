pragma Singleton
// Stato globale della shell: quale pannello è aperto e su quale monitor.
// Un solo pannello alla volta: aprirne uno chiude l'altro. I moduli leggono `openPanel`
// per sapere se mostrarsi; i keybind passano da qui tramite IPC (modules/ShellIpc.qml).

import QtQuick
import Quickshell
import Quickshell.Hyprland

Singleton {
    id: root

    // Lo schermo col focus di Hyprland: lì si aprono OSD, pannelli e popup.
    readonly property ShellScreen focusedScreen: Quickshell.screens.find(s => s.name === Hyprland.focusedMonitor?.name) ?? Quickshell.screens[0] ?? null

    // Nome del pannello aperto ("" = nessuno). Es. "calendar", "audio", "quicksettings".
    property string openPanel: ""

    function toggle(panel: string): void {
        openPanel = openPanel === panel ? "" : panel;
    }

    function open(panel: string): void {
        openPanel = panel;
    }

    function close(): void {
        openPanel = "";
    }
}
