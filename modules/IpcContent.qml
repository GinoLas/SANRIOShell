// Comandi IPC per i contenuti: personaggio, musica, notifiche (e Non disturbare), sfondo, screenshot.
// Si chiamano con:  qs ipc call <target> <funzione> [argomenti]   (elenco: qs ipc show)
import QtQuick
import Quickshell
import Quickshell.Io
import qs.common
import qs.services

Scope {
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
        target: "media"

        // Apre/chiude il pannello multimediale (SUPER+SHIFT+M); niente se non c'è un lettore.
        function toggle(): void {
            if (Media.hasPlayer)
                GlobalStates.toggle("media", null);
        }
        // Mostra/nasconde i testi della canzone nel pannello musica.
        function lyrics(): void {
            Lyrics.toggle();
        }
        function albumColors(): string {
            return `scelto ${Media.albumColor} fra ${Media.albumColors.map(c => c.toString()).join(" ")}`;
        }
        function lyricsStatus(): string {
            return `${Lyrics.status} (${Lyrics.lines.length} righe)`;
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
        target: "screenshot"

        // Stamp / SUPER+SHIFT+P: apre la selezione; se si sta registrando, ferma la registrazione.
        function toggle(): void {
            if (Screenshot.recording)
                Screenshot.stopRecording();
            else
                GlobalStates.screenshotOpen = !GlobalStates.screenshotOpen;
        }
        // Maiusc+Stamp: tutto lo schermo col focus, subito.
        function screen(): void {
            Screenshot.capture("", GlobalStates.focusedScreen?.name ?? "");
        }
        function stopRecording(): void {
            Screenshot.stopRecording();
        }
    }

    IpcHandler {
        target: "pomodoro"

        // Avvia/pausa il timer pomodoro (anche dal pulsante della notifica di fine fase).
        function toggle(): void {
            Pomodoro.toggle();
        }
        function start(): void {
            Pomodoro.start();
        }
        function pause(): void {
            Pomodoro.pause();
        }
        function skip(): void {
            Pomodoro.skip();
        }
        function reset(): void {
            Pomodoro.resetAll();
        }
        function get(): string {
            return `${Pomodoro.phase} ${Pomodoro.running ? "running" : "stopped"} ${Pomodoro.remainingText} ${Pomodoro.completed}/${Pomodoro.rounds}`;
        }
    }

    IpcHandler {
        target: "weather"

        function refresh(): void {
            Weather.refresh();
        }
        // "Milano: 6° Pioggia leggera" (o lo stato se non c'è ancora).
        function get(): string {
            if (!Weather.hasLocation)
                return "nessuna località";
            return Weather.ready ? `${Settings.weather.name}: ${Weather.temperature} ${Weather.label}` : (Weather.error || "in caricamento");
        }
    }
}
