pragma Singleton
// Timer pomodoro: concentrazione, poi pausa breve; dopo Settings.pomodoro.rounds sessioni, pausa lunga.
// Conta su un orario di fine assoluto (non sommando secondi), quindi resta preciso anche se la
// shell rallenta; lo stato sopravvive ai ricaricamenti. A fine fase arriva una notifica con
// il pulsante per avviare la fase successiva. Il Timer gira solo mentre il pomodoro corre.
import QtQuick
import Quickshell
import qs.common

Singleton {
    id: root

    // "focus" | "shortBreak" | "longBreak"
    readonly property string phase: saved.phase
    readonly property bool running: saved.endTime > 0
    // Sessioni di concentrazione completate nel giro corrente (0..rounds-1).
    readonly property int completed: saved.completed
    readonly property int rounds: Math.max(1, Settings.pomodoro.rounds)
    readonly property int totalMs: minutesFor(phase) * 60000
    property real now: Date.now()
    readonly property real remainingMs: running ? Math.max(0, saved.endTime - now) : (saved.pausedMs >= 0 ? saved.pausedMs : totalMs)
    // Avviato almeno una volta in questa fase (in pausa o in corso).
    readonly property bool started: running || saved.pausedMs >= 0
    readonly property real progress: totalMs > 0 ? 1 - remainingMs / totalMs : 0
    readonly property string remainingText: {
        const s = Math.ceil(remainingMs / 1000);
        return `${Math.floor(s / 60)}:${String(s % 60).padStart(2, "0")}`;
    }
    readonly property string phaseLabel: labelFor(phase)

    function minutesFor(p: string): int {
        if (p === "shortBreak")
            return Settings.pomodoro.shortBreakMinutes;
        if (p === "longBreak")
            return Settings.pomodoro.longBreakMinutes;
        return Settings.pomodoro.focusMinutes;
    }

    function labelFor(p: string): string {
        return p === "focus" ? "Concentrazione" : p === "shortBreak" ? "Pausa breve" : "Pausa lunga";
    }

    function start(): void {
        if (running)
            return;
        now = Date.now();
        saved.endTime = now + remainingMs;
        saved.pausedMs = -1;
    }

    function pause(): void {
        if (!running)
            return;
        saved.pausedMs = remainingMs;
        saved.endTime = 0;
    }

    function toggle(): void {
        running ? pause() : start();
    }

    // Ricomincia la fase corrente da capo, fermo.
    function reset(): void {
        saved.endTime = 0;
        saved.pausedMs = -1;
    }

    // Torna all'inizio del giro: concentrazione, nessuna sessione fatta.
    function resetAll(): void {
        reset();
        saved.phase = "focus";
        saved.completed = 0;
    }

    // Passa alla fase successiva senza aspettare (non conta come sessione completata).
    function skip(): void {
        advance(false);
    }

    function advance(finished: bool): void {
        if (phase === "focus") {
            const done = completed + (finished ? 1 : 0);
            saved.phase = done >= rounds ? "longBreak" : "shortBreak";
            saved.completed = done >= rounds ? 0 : done;
        } else {
            saved.phase = "focus";
        }
        reset();
    }

    function finish(): void {
        const ended = phase;
        advance(true);
        const title = ended === "focus" ? "Sessione di concentrazione finita" : "Pausa finita";
        const body = ended === "focus" ? `Ora: ${phaseLabel.toLowerCase()} di ${minutesFor(phase)} minuti.` : `Pronto per altri ${minutesFor("focus")} minuti di concentrazione?`;
        // notify-send -A aspetta la scelta: gira staccato e, se richiesto, avvia la fase successiva via IPC.
        Quickshell.execDetached(["sh", "-c", `a=$(notify-send -a Pomodoro -u critical -i alarm-symbolic -A start="Avvia ${phaseLabel.toLowerCase()}" "$1" "$2"); [ "$a" = start ] && qs ipc -p "$3" call pomodoro start`, "sh", title, body, Quickshell.shellPath("")]);
    }

    PersistentProperties {
        id: saved

        reloadableId: "pomodoro"

        property string phase: "focus"
        property real endTime: 0
        property real pausedMs: -1
        property int completed: 0
    }

    Timer {
        running: root.running
        repeat: true
        triggeredOnStart: true
        // Un tick ogni 250 ms: i secondi cambiano puntuali senza costare nulla a timer fermo.
        interval: 250
        onTriggered: {
            root.now = Date.now();
            if (root.remainingMs <= 0)
                root.finish();
        }
    }
}
