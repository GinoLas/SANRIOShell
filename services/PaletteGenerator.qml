pragma Singleton
// Rigenera le palette con scripts/generate-palettes.sh quando ne manca una
// (es. hai appena aggiunto un personaggio a characters.json). Emette `finished`
// a lavoro concluso, così chi aspettava il file può rileggerlo.

import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    readonly property bool busy: proc.running

    signal finished

    function generate(characterId: string): void {
        if (proc.running)
            return;
        proc.command = [Quickshell.shellPath("scripts/generate-palettes.sh"), characterId];
        proc.running = true;
    }

    Process {
        id: proc

        stderr: StdioCollector {
            onStreamFinished: if (text.length > 0)
                console.warn("PaletteGenerator:", text)
        }
        onExited: root.finished()
    }
}
