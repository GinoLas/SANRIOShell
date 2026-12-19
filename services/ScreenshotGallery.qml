pragma Singleton
// Raccolta degli screenshot per il launcher (prefisso "@"): le immagini più recenti della
// cartella degli screenshot, con data. Azioni: copia negli appunti, apri, sposta nel cestino
// (gio trash: si recupera dal cestino). Si rilegge quando il launcher entra nella modalità e
// dopo ogni nuovo screenshot, non di continuo.
import QtQuick
import Quickshell
import Quickshell.Io
import qs.common

Singleton {
    id: root

    // Elementi: {path, name, time (ms)}; i più recenti prima.
    property var items: []

    function reload(): void {
        list.running = false;
        list.running = true;
    }

    function search(query: string): var {
        const q = query.trim().toLowerCase();
        return q === "" ? items : items.filter(i => i.name.toLowerCase().includes(q) || label(i).toLowerCase().includes(q));
    }

    // "oggi 21:02", "ieri 09:15", "13 dic 21:02".
    function label(item: var): string {
        const d = new Date(item.time);
        const now = new Date();
        const day = new Date(now.getFullYear(), now.getMonth(), now.getDate()).getTime();
        const time = Qt.formatTime(d, "HH:mm");
        if (item.time >= day)
            return `oggi ${time}`;
        if (item.time >= day - 86400000)
            return `ieri ${time}`;
        return `${Qt.locale().toString(d, "d MMM")} ${time}`;
    }

    function copy(path: string): void {
        Quickshell.execDetached(["sh", "-c", 'wl-copy --type image/png < "$1"', "sh", path]);
    }

    function open(path: string): void {
        Quickshell.execDetached(["xdg-open", path]);
    }

    function trash(path: string): void {
        items = items.filter(i => i.path !== path);
        Quickshell.execDetached(["gio", "trash", path]);
    }

    Process {
        id: list

        // Ultime Theme.launcher.shotsMax immagini: "secondi.frazione percorso" per riga.
        command: ["sh", "-c", 'find "$1" -maxdepth 1 -type f \\( -iname "*.png" -o -iname "*.jpg" -o -iname "*.jpeg" \\) -printf "%T@ %p\\n" 2>/dev/null | sort -rn | head -n "$2"', "sh", Screenshot.directory, String(Theme.launcher.shotsMax)]
        stdout: StdioCollector {
            onStreamFinished: root.items = text.split("\n").filter(l => l !== "").map(l => {
                const space = l.indexOf(" ");
                const path = l.slice(space + 1);
                return {
                    path: path,
                    name: path.slice(path.lastIndexOf("/") + 1),
                    time: parseFloat(l.slice(0, space)) * 1000
                };
            })
        }
    }

    // Nuovo screenshot salvato: la raccolta si aggiorna.
    Connections {
        target: Screenshot
        function onSaved(): void {
            root.reload();
        }
    }
}
