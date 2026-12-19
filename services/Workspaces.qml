pragma Singleton
// Workspace di Hyprland: dati (dal modulo nativo Quickshell.Hyprland) e azioni.
// Nota: Hyprland 0.57 con config Lua accetta i dispatch solo in sintassi Lua
// (es. "hl.dsp.focus({ workspace = 3 })"); la vecchia sintassi "workspace 3" fallisce.

import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import qs.common

Singleton {
    id: root

    // Workspace speciali (scratchpad, es. "special:magic" con SUPER+S) che hanno finestre.
    readonly property var specialOccupied: Hyprland.workspaces.values.filter(w => w.id < 0 && (w.toplevels?.values?.length ?? 0) > 0)
    // Workspace speciale aperto su ogni monitor (nome del monitor → "special:x", "" se chiuso).
    // Hyprland lo annuncia con l'evento activespecial; all'avvio si legge da hyprctl monitors.
    property var shownSpecial: ({})

    function specialShownOn(screen): string {
        return shownSpecial[Hyprland.monitorFor(screen)?.name ?? ""] ?? "";
    }

    // App diverse nelle finestre dei workspace speciali occupati (come appsIn).
    function specialApps(max: int): var {
        const apps = [];
        for (const ws of specialOccupied)
            for (const t of ws.toplevels.values) {
                const id = t.wayland?.appId || t.lastIpcObject?.class || "";
                if (id !== "" && !apps.includes(id) && apps.length < max)
                    apps.push(id);
            }
        return apps;
    }

    // Mostra/nasconde il workspace speciale ("special:magic" → toggle_special("magic")).
    function toggleSpecial(name: string): void {
        Hyprland.dispatch(`hl.dsp.workspace.toggle_special("${name.replace(/^special:/, "")}")`);
    }

    Connections {
        target: Hyprland
        // "activespecial>>special:magic,eDP-1" all'apertura, ">>,eDP-1" alla chiusura.
        function onRawEvent(event): void {
            if (event.name !== "activespecial")
                return;
            const comma = event.data.lastIndexOf(",");
            const map = Object.assign({}, root.shownSpecial);
            map[event.data.slice(comma + 1)] = event.data.slice(0, comma);
            root.shownSpecial = map;
        }
    }

    Process {
        running: true
        command: ["hyprctl", "monitors", "-j"]
        stdout: StdioCollector {
            onStreamFinished: {
                const map = {};
                for (const m of JSON.parse(text))
                    map[m.name] = m.specialWorkspace?.name ?? "";
                root.shownSpecial = map;
            }
        }
    }

    // Workspace attivo vuoto (e scratchpad chiuso) su questo schermo: si vede il desktop.
    function emptyOn(screen): bool {
        return !isOccupied(activeIdFor(screen)) && specialShownOn(screen) === "";
    }

    // Il widget "clock" | "weather" | "media" sta sullo sfondo di questo schermo: allora la sua
    // pill lascia la barra. Meteo e musica solo se hanno qualcosa da mostrare.
    function onDesktop(name: string, screen): bool {
        if (!Settings.desktop.widgets || !Settings.desktop[name] || !emptyOn(screen))
            return false;
        if (name === "weather")
            return Weather.hasLocation;
        if (name === "media")
            return Media.hasPlayer;
        if (name === "santino")
            return Settings.desktop.santinoPath !== "";
        return true;
    }

    // Quanti workspace mostrare come minimo nella barra.
    readonly property int minShown: 5

    // Id dei workspace normali (non speciali) che esistono, cioè hanno finestre o sono attivi.
    readonly property list<int> existingIds: Hyprland.workspaces.values.filter(w => w.id > 0).map(w => w.id)

    // Numero di slot nella barra: almeno minShown, di più se serve.
    readonly property int shownCount: Math.max(minShown, ...existingIds)

    // Il workspace con finestre dal numero più alto (0 se non ce ne sono).
    readonly property int highestOccupiedId: Math.max(0, ...Hyprland.workspaces.values.filter(w => w.id > 0 && (w.toplevels?.values?.length ?? 0) > 0).map(w => w.id))

    // Fin dove si può arrivare con la rotellina: un workspace NUOVO oltre l'ultimo occupato
    // (Hyprland lo crea al volo), ma non una fila di workspace vuoti uno dopo l'altro.
    readonly property int scrollLimit: Math.max(minShown, highestOccupiedId + 1)

    // Workspace attivo sul monitor che contiene lo schermo dato (ogni barra ha il suo).
    function activeIdFor(screen): int {
        const monitor = Hyprland.monitorFor(screen);
        return monitor?.activeWorkspace?.id ?? 1;
    }

    // true se il workspace ha almeno una finestra.
    function isOccupied(wsId: int): bool {
        const ws = Hyprland.workspaces.values.find(w => w.id === wsId);
        return (ws?.toplevels?.values?.length ?? 0) > 0;
    }

    // App diverse aperte nel workspace (appId Wayland, o classe di Hyprland), al massimo `max`,
    // nell'ordine in cui Hyprland elenca le finestre. Usata in un binding: si aggiorna da sola.
    function appsIn(wsId: int, max: int): var {
        const ws = Hyprland.workspaces.values.find(w => w.id === wsId);
        const apps = [];
        for (const t of ws?.toplevels?.values ?? []) {
            const id = t.wayland?.appId || t.lastIpcObject?.class || "";
            if (id !== "" && !apps.includes(id))
                apps.push(id);
            if (apps.length >= max)
                break;
        }
        return apps;
    }

    // Percorso dell'icona di un'app dal suo .desktop ("" se non c'è: si mostra un'icona generica).
    function appIcon(appId: string): string {
        const entry = DesktopEntries.heuristicLookup(appId);
        return entry?.icon ? Quickshell.iconPath(entry.icon, true) : "";
    }

    function focus(wsId: int): void {
        Hyprland.dispatch(`hl.dsp.focus({ workspace = ${wsId} })`);
    }

    // delta = +1 / -1: workspace successivo/precedente fra quelli esistenti ("e+1").
    function focusRelative(delta: int): void {
        Hyprland.dispatch(`hl.dsp.focus({ workspace = "e${delta > 0 ? "+" : "-"}${Math.abs(delta)}" })`);
    }
}
