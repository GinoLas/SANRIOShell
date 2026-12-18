pragma Singleton
// Tiene allineata la schermata di accesso SDDM (tema sanrio-shell) alla shell: quando cambiano
// personaggio, chiaro/scuro, sfondo o foto profilo lancia scripts/sync-sddm-theme.sh, che copia
// colori e immagini nella cartella del tema. Se il tema non è installato non fa nulla.
import QtQuick
import Quickshell
import Quickshell.Io
import qs.common

Singleton {
    id: root

    readonly property string themeDir: "/usr/share/sddm/themes/sanrio-shell"
    // Tutto ciò che finisce nella schermata di accesso: se cambia, si risincronizza.
    readonly property string state: [Settings.character, Theme.dark, Wallpaper.current, Settings.user.avatarShape, User.avatarVersion].join("|")

    onStateChanged: debounce.restart()

    // La palette nuova arriva dopo il cambio (matugen): si aspetta che sia scritta.
    readonly property Connections _palette: Connections {
        target: PaletteGenerator
        function onFinished(): void {
            debounce.restart();
        }
    }

    readonly property Timer _debounce: Timer {
        id: debounce

        interval: Motion.sddmSyncDelay
        running: true
        onTriggered: {
            if (sync.running)
                restart();
            else
                sync.running = true;
        }
    }

    // Lo script esce subito (senza errori nel log) se la cartella del tema non è scrivibile.
    readonly property Process _sync: Process {
        id: sync

        command: ["sh", "-c", `[ -w "$1" ] || exit 0; exec "$2" "$1" >/dev/null`, "sh", root.themeDir, Quickshell.shellPath("scripts/sync-sddm-theme.sh")]
        stderr: StdioCollector {
            onStreamFinished: if (text.length > 0)
                console.warn("SddmSync:", text)
        }
    }
}
