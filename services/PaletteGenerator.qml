pragma Singleton
// Rigenera le palette con scripts/generate-palettes.sh quando ne manca una
// (es. hai appena aggiunto un personaggio a characters.json). Emette `finished`
// a lavoro concluso, così chi aspettava il file può rileggerlo.
// Il tema "Dallo sfondo" (id "wallpaper") si rigenera anche quando cambia l'immagine di sfondo.

import QtQuick
import Quickshell
import Quickshell.Io
import qs.common

Singleton {
    id: root

    readonly property bool busy: proc.running

    signal finished

    function generate(characterId: string): void {
        if (proc.running)
            return;
        if (characterId === "wallpaper") {
            generateFromWallpaper();
            return;
        }
        proc.command = [Quickshell.shellPath("scripts/generate-palettes.sh"), characterId];
        proc.running = true;
    }

    // Lo script non fa nulla se la palette di quell'immagine esiste già.
    function generateFromWallpaper(): void {
        const image = Settings.wallpaper.path;
        if (image === "" || wallpaperProc.running)
            return;
        wallpaperProc.command = [Quickshell.shellPath("scripts/generate-wallpaper-palette.sh"), image];
        wallpaperProc.running = true;
    }

    Connections {
        target: Settings.wallpaper
        function onPathChanged(): void {
            root.generateFromWallpaper();
        }
    }

    Process {
        id: wallpaperProc

        stderr: StdioCollector {
            onStreamFinished: if (text.length > 0)
                console.warn("PaletteGenerator (sfondo):", text)
        }
        onExited: root.finished()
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
