pragma Singleton
// Emoji per il launcher (prefisso ":"). L'elenco viene da generated/emoji.json, creato da
// scripts/generate-emoji.py con i dati già sul sistema (font Noto Color Emoji + nomi Unicode);
// se manca lo genera al primo uso. Nomi in inglese ("cat", "heart"…).
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    property var all: []

    function search(query: string): var {
        const q = query.trim().toLowerCase();
        if (q === "")
            return all;
        const words = q.split(/\s+/);
        // Ogni parola cercata deve essere l'inizio di una parola del nome ("cat" trova "cat face",
        // non "identification card"); prima i nomi che iniziano con la ricerca, poi i più corti.
        const matches = n => words.every(w => n.startsWith(w) || n.includes(" " + w));
        return all.filter(e => matches(e.n)).sort((a, b) => (b.n.startsWith(q) - a.n.startsWith(q)) || a.n.length - b.n.length);
    }

    function copy(emoji: string): void {
        Quickshell.execDetached(["wl-copy", emoji]);
    }

    FileView {
        id: file

        path: Quickshell.shellPath("generated/emoji.json")
        watchChanges: true
        printErrors: false
        onFileChanged: reload()
        onLoaded: root.all = JSON.parse(text())
        onLoadFailed: generator.running = true
    }

    property Process generator: Process {
        command: ["python3", "-I", Quickshell.shellPath("scripts/generate-emoji.py")]
        onExited: file.reload()
    }
}
