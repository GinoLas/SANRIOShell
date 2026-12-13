// Tutti i comandi IPC della shell, raccolti in un posto solo.
// Si chiamano da terminale o dai keybind di Hyprland:  qs ipc call <target> <funzione> [arg]
// Elenco completo: qs ipc show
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
        target: "character"

        function next(): void {
            Characters.next();
        }

        function set(id: string): string {
            return Characters.set(id) ? "ok" : `personaggio "${id}" non trovato`;
        }

        function current(): string {
            return Characters.currentId;
        }

        function list(): string {
            return Characters.list.map(c => c.id).join("\n");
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
        target: "audio"

        function up(): void {
            Audio.changeVolume(Audio.step);
        }
        function down(): void {
            Audio.changeVolume(-Audio.step);
        }
        function mute(): void {
            Audio.toggleMute();
        }
        function micMute(): void {
            Audio.toggleMicMute();
        }
        function get(): string {
            return `${Math.round(Audio.volume * 100)}%${Audio.muted ? " (muto)" : ""}`;
        }
    }

    IpcHandler {
        target: "brightness"

        function up(): void {
            Brightness.changeBrightness(Brightness.step);
        }
        function down(): void {
            Brightness.changeBrightness(-Brightness.step);
        }
        function get(): string {
            return `${Math.round(Brightness.brightness * 100)}% (${Brightness.device})`;
        }
    }

    IpcHandler {
        target: "battery"

        function get(): string {
            return `${Math.round(Battery.percentage * 100)}% ${Battery.charging ? "in carica" : Battery.pluggedIn ? "collegato" : "a batteria"} icona=${Battery.icon}`;
        }
    }

    IpcHandler {
        target: "power"

        function get(): string {
            return PowerProfile.profile;
        }
        function set(name: string): void {
            PowerProfile.set(name);
        }
        function cycle(): void {
            PowerProfile.cycle();
        }
    }

    IpcHandler {
        target: "media"

        // Apre/chiude il pannello multimediale (SUPER+SHIFT+M); niente se non c'è un lettore.
        function toggle(): void {
            if (Media.hasPlayer)
                GlobalStates.toggle("media", null);
        }
        function playPause(): void {
            Media.togglePlaying();
        }
        function next(): void {
            Media.next();
        }
        function previous(): void {
            Media.previous();
        }
        function get(): string {
            return Media.hasPlayer ? `${Media.playerName(Media.active)}: ${Media.title} — ${Media.artist} (${Media.isPlaying ? "▶" : "⏸"})` : "nessun lettore";
        }
    }

    IpcHandler {
        target: "network"

        function toggleWifi(): void {
            NetworkService.toggleWifi();
        }
        function get(): string {
            return `${NetworkService.statusText} (wifi ${NetworkService.wifiEnabled ? "on" : "off"}, ${NetworkService.networks.length} reti)`;
        }
    }

    IpcHandler {
        target: "bluetooth"

        function toggle(): void {
            BluetoothService.toggle();
        }
        function get(): string {
            return `${BluetoothService.statusText} (disponibile: ${BluetoothService.available})`;
        }
    }

    IpcHandler {
        target: "nightlight"

        function toggle(): void {
            NightLight.toggle();
        }
        function get(): string {
            return NightLight.enabled ? `on ${NightLight.temperature}K` : "off";
        }
    }

    IpcHandler {
        target: "dnd"

        function toggle(): void {
            Settings.notifications.doNotDisturb = !Settings.notifications.doNotDisturb;
        }
        function get(): bool {
            return Settings.notifications.doNotDisturb;
        }
    }

    IpcHandler {
        target: "wallpaper"

        // Imposta un'immagine (percorso assoluto) come sfondo.
        function set(path: string): void {
            Wallpaper.setCustom(path);
        }
        // Lo sfondo segue il personaggio attivo.
        function useCharacter(): void {
            Wallpaper.useCharacter();
        }
        function get(): string {
            return Wallpaper.mode === "character" ? `personaggio (${Wallpaper.characterWallpaper || "nessun file"})` : (Wallpaper.customPath || "nessuna immagine (colore del tema)");
        }
    }

    IpcHandler {
        target: "notifications"

        // Centro notifiche (SUPER+N).
        function toggle(): void {
            GlobalStates.toggle("notifications", null);
        }
        function clear(): void {
            NotificationService.clearAll();
        }
        function get(): string {
            return `${NotificationService.count} in cronologia, ${NotificationService.popups.length} toast, ${NotificationService.unread} non lette, non disturbare: ${NotificationService.doNotDisturb}`;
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
}
