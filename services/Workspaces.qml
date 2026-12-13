pragma Singleton
// Workspace di Hyprland: dati (dal modulo nativo Quickshell.Hyprland) e azioni.
// Nota: Hyprland 0.57 con config Lua accetta i dispatch solo in sintassi Lua
// (es. "hl.dsp.focus({ workspace = 3 })"); la vecchia sintassi "workspace 3" fallisce.

import QtQuick
import Quickshell
import Quickshell.Hyprland

Singleton {
    id: root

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

    function focus(wsId: int): void {
        Hyprland.dispatch(`hl.dsp.focus({ workspace = ${wsId} })`);
    }

    // delta = +1 / -1: workspace successivo/precedente fra quelli esistenti ("e+1").
    function focusRelative(delta: int): void {
        Hyprland.dispatch(`hl.dsp.focus({ workspace = "e${delta > 0 ? "+" : "-"}${Math.abs(delta)}" })`);
    }
}
