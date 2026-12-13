pragma Singleton
// Cronologia degli appunti (cliphist) per il launcher: prefisso ";" o SUPER+SHIFT+V.
// cliphist tiene l'archivio; a riempirlo è `wl-paste --watch cliphist store`, avviato da
// ~/.config/hypr/shell.lua. Scegliere una voce la rimette negli appunti (pronta per Ctrl+V).
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    // [{ id, text, image }] dal più recente.
    property var entries: []

    function refresh(): void {
        lister.running = false;
        lister.running = true;
    }

    function search(query: string): var {
        const q = query.trim().toLowerCase();
        return q === "" ? entries : entries.filter(e => e.text.toLowerCase().includes(q));
    }

    // L'id è un numero (controllato in parse), quindi sicuro dentro il comando di shell.
    function copy(entry: var): void {
        Quickshell.execDetached(["sh", "-c", `cliphist decode ${entry.id} | wl-copy`]);
    }

    function remove(entry: var): void {
        Quickshell.execDetached(["sh", "-c", `cliphist list | grep -m1 '^${entry.id}\t' | cliphist delete`]);
        entries = entries.filter(e => e !== entry);
    }

    function clear(): void {
        Quickshell.execDetached(["cliphist", "wipe"]);
        entries = [];
    }

    Process {
        id: lister

        command: ["cliphist", "list"]
        stdout: StdioCollector {
            onStreamFinished: {
                const list = [];
                for (const line of text.split("\n")) {
                    const tab = line.indexOf("\t");
                    const id = line.slice(0, tab);
                    if (tab < 0 || !/^\d+$/.test(id))
                        continue;
                    const preview = line.slice(tab + 1);
                    list.push({
                        id: id,
                        text: preview,
                        image: /^\[\[ binary data .*\]\]$/.test(preview)
                    });
                }
                root.entries = list;
            }
        }
    }
}
