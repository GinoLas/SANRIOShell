pragma Singleton
// Elenco dei personaggi (config/characters.json) e personaggio attivo.
// Il personaggio attivo è deciso da Settings.character; qui ci sono solo lettura e
// funzioni di comodo (next, set). Aggiungere un personaggio = aggiungere una voce al JSON.

import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    // Array di oggetti JS presi così come sono dal JSON: è uno dei pochi casi in cui
    // `var` è inevitabile, perché la struttura è definita dall'utente nel file.
    readonly property var list: adapter.characters
    readonly property int count: list.length
    readonly property int currentIndex: Math.max(0, list.findIndex(c => c.id === Settings.character))
    readonly property var current: list.length > 0 ? list[currentIndex] : fallback

    // Usato finché il file non è caricato o se è vuoto.
    readonly property var fallback: ({
            id: "default",
            name: "Shell",
            seedColor: "#F4A6C4",
            darkMode: false,
            shape: "cookie9"
        })

    // Comodità tipizzate sul personaggio attivo.
    readonly property string currentId: current.id
    readonly property string name: current.name
    readonly property bool darkMode: current.darkMode === true
    readonly property string shape: current.shape ?? "cookie9"
    readonly property string font: current.font ?? ""

    function next(): void {
        if (count > 0)
            Settings.character = list[(currentIndex + 1) % count].id;
    }

    function previous(): void {
        if (count > 0)
            Settings.character = list[(currentIndex - 1 + count) % count].id;
    }

    function set(characterId: string): bool {
        if (!list.some(c => c.id === characterId))
            return false;
        Settings.character = characterId;
        return true;
    }

    // Cartella delle immagini del personaggio (fornite dall'utente).
    function assetDir(characterId: string): string {
        return Quickshell.shellPath("assets/characters/" + characterId);
    }

    FileView {
        path: Quickshell.shellPath("config/characters.json")
        watchChanges: true
        onFileChanged: reload()

        JsonAdapter {
            id: adapter

            property var characters: []
        }
    }
}
