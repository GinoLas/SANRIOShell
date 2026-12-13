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
    // Schermo su cui il pannello è aperto: ogni barra mostra solo i pannelli del proprio.
    property ShellScreen panelScreen: null

    // Menu della shell (finestra delle impostazioni) e sezione mostrata.
    property bool settingsOpen: false
    property string settingsSection: "account"

    function openSettings(section: string): void {
        close();
        if (section !== "")
            settingsSection = section;
        settingsOpen = true;
    }

    // Menu sessione (finestra a sé sopra tutto, non un pannello della barra).
    // Panoramica dei workspace (SUPER+Tab).
    property bool overviewOpen: false
    // Selezione dello screenshot (Stamp / SUPER+SHIFT+P).
    property bool screenshotOpen: false
    property bool sessionMenuOpen: false

    function toggleSessionMenu(): void {
        if (!sessionMenuOpen)
            close();
        sessionMenuOpen = !sessionMenuOpen;
    }

    // Testo con cui aprire il launcher (es. ";" per la cronologia appunti con SUPER+SHIFT+V).
    property string launcherText: ""

    function openLauncher(text: string): void {
        launcherText = text;
        // Già aperto: aggiorna solo il testo (il pannello lo osserva).
        if (openPanel !== "launcher")
            open("launcher", null);
    }

    function isOpen(panel: string, screen: ShellScreen): bool {
        return openPanel === panel && panelScreen === screen;
    }

    // screen = null → monitor col focus (es. da tastiera / IPC).
    function toggle(panel: string, screen: ShellScreen): void {
        const target = screen ?? focusedScreen;
        if (openPanel === panel && panelScreen === target)
            close();
        else
            open(panel, target);
    }

    function open(panel: string, screen: ShellScreen): void {
        panelScreen = screen ?? focusedScreen;
        openPanel = panel;
    }

    function close(): void {
        openPanel = "";
    }
}
