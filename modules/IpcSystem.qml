// Comandi IPC di sistema: shell, pannelli, menu sessione, blocco, impostazioni, utente, launcher.
// Si chiamano con:  qs ipc call <target> <funzione> [argomenti]   (elenco: qs ipc show)
import QtQuick
import Quickshell
import Quickshell.Io
import qs.common
import qs.services

Scope {
    IpcHandler {
        target: "shell"

        function ping(): string {
            return "pong";
        }
    }

    IpcHandler {
        target: "panel"

        function toggle(name: string): void {
            GlobalStates.toggle(name, null);
        }
        function open(name: string): void {
            GlobalStates.open(name, null);
        }

        function close(): void {
            GlobalStates.close();
        }
        // Pannello aperto ("" = nessuno) e monitor.
        function current(): string {
            return GlobalStates.openPanel === "" ? "" : `${GlobalStates.openPanel} @ ${GlobalStates.panelScreen?.name ?? "?"}`;
        }
    }

    IpcHandler {
        target: "session"

        // SUPER+Esc
        function toggle(): void {
            GlobalStates.toggleSessionMenu();
        }
        function close(): void {
            GlobalStates.sessionMenuOpen = false;
        }
        // SUPER+L: blocca e sospende (il blocco è confermato a schermo prima di sospendere).
        function suspend(): void {
            Session.suspend();
        }
    }

    IpcHandler {
        target: "lock"

        // SUPER+L, hypridle (inattività, prima della sospensione).
        function lock(): void {
            LockService.lock();
        }
        // EMERGENZA: sblocca senza password. Serve da un'altra TTY se il blocco non risponde
        // (vedi docs/componenti/blocco.md). Richiede già una shell come questo utente.
        function unlock(): void {
            LockService.forceUnlock();
        }
        function isLocked(): bool {
            return LockService.locked;
        }
    }

    IpcHandler {
        target: "settings"

        // SUPER+,
        function toggle(): void {
            if (GlobalStates.settingsOpen)
                GlobalStates.settingsOpen = false;
            else
                GlobalStates.openSettings("");
        }
        // Apre una sezione: account, appearance, character, bar, notifications, motion, info.
        function open(section: string): void {
            GlobalStates.openSettings(section);
        }
        function close(): void {
            GlobalStates.settingsOpen = false;
        }
    }

    IpcHandler {
        target: "user"

        // Imposta la foto profilo da un'immagine (ritagliata quadrata in ~/.face).
        function setAvatar(path: string): void {
            User.setAvatar(path);
        }
        function removeAvatar(): void {
            User.removeAvatar();
        }
        function get(): string {
            return `${User.displayName} (${User.login}), foto: ${User.hasAvatar ? User.avatarPath : "nessuna"}`;
        }
    }

    IpcHandler {
        target: "launcher"

        // SUPER+Spazio: apre/chiude il launcher (ricerca app).
        function toggle(): void {
            if (GlobalStates.openPanel === "launcher")
                GlobalStates.close();
            else
                GlobalStates.openLauncher("");
        }
        // SUPER+SHIFT+V: apre il launcher direttamente sulla cronologia appunti.
        function clipboard(): void {
            GlobalStates.openLauncher(";");
        }
        // Apre il launcher con un testo già scritto (es. "=" o ":").
        function open(text: string): void {
            GlobalStates.openLauncher(text);
        }
    }

    IpcHandler {
        target: "overview"

        // SUPER+Tab: panoramica dei workspace.
        function toggle(): void {
            GlobalStates.overviewOpen = !GlobalStates.overviewOpen;
        }
    }
}
