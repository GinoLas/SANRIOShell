pragma Singleton
// Sfondo del desktop tramite hyprpaper (`hyprctl hyprpaper wallpaper "<monitor>,<file>,cover"` per ogni monitor).
// Due modalità, salvate in settings.json: immagine scelta da ~/Pictures/Wallpapers ("custom") oppure
// lo sfondo del personaggio attivo ("character": assets/characters/<id>/wallpaper.*), che segue i
// cambi di personaggio. Se il personaggio non ha uno sfondo, quello attuale resta e arriva una notifica.
import QtQuick
import Qt.labs.folderlistmodel
import Quickshell
import Quickshell.Io
import qs.common

Singleton {
    id: root

    readonly property string directory: `${Quickshell.env("HOME")}/Pictures/Wallpapers`
    readonly property string mode: Settings.wallpaper.mode
    readonly property string customPath: Settings.wallpaper.path

    // Immagini della cartella (si aggiorna da solo se aggiungi o togli file).
    readonly property FolderListModel images: FolderListModel {
        folder: `file://${root.directory}`
        nameFilters: ["*.png", "*.jpg", "*.jpeg", "*.webp", "*.PNG", "*.JPG", "*.JPEG", "*.WEBP"]
        showDirs: false
        sortField: FolderListModel.Name
    }

    // id personaggio → percorso del suo wallpaper.* (riempito da scan()).
    property var characterWallpapers: ({})
    readonly property string characterWallpaper: characterWallpapers[Characters.currentId] ?? ""
    // Sfondo in uso (per il blocco schermo): quello del personaggio se scelto ed esistente.
    readonly property string current: mode === "character" && characterWallpaper !== "" ? characterWallpaper : customPath

    // Azione da fare appena la scansione finisce: "" | "apply" | "applyAndNotify".
    property string _afterScan: ""
    property bool _restored: false

    function scan(): void {
        if (!scanner.running)
            scanner.running = true;
    }

    function setCustom(path: string): void {
        Settings.wallpaper.mode = "custom";
        Settings.wallpaper.path = path;
        apply(path);
    }

    // Passa allo sfondo del personaggio (pulsante nel pannello).
    function useCharacter(): void {
        Settings.wallpaper.mode = "character";
        _afterScan = "applyAndNotify";
        scan();
    }

    // All'avvio: riapplica la scelta salvata (hyprpaper all'avvio mette quello di hyprpaper.conf).
    // Senza notifiche: se manca lo sfondo del personaggio non serve avvisare a ogni login.
    function restore(): void {
        if (_restored || !Settings.loaded)
            return;
        _restored = true;
        if (mode === "character") {
            _afterScan = "apply";
            scan();
        } else if (customPath !== "") {
            apply(customPath);
        } else {
            scan();
        }
    }

    // hyprpaper 0.8 accetta il monitor vuoto ("tutti") senza errori ma poi non cambia nulla
    // (verificato): va indicato ogni monitor per nome.
    function apply(path: string): void {
        for (const screen of Quickshell.screens)
            Quickshell.execDetached(["hyprctl", "hyprpaper", "wallpaper", `${screen.name},${path},cover`]);
    }

    function _applyCharacter(notify: bool): void {
        if (characterWallpaper !== "")
            apply(characterWallpaper);
        else if (notify)
            Quickshell.execDetached(["notify-send", "-a", "Shell", "-i", "preferences-desktop-wallpaper", "Sfondo del personaggio non trovato", `${Characters.name} non ha un'immagine wallpaper.png in assets/characters/${Characters.currentId}/: lo sfondo resta quello attuale.`]);
    }

    // Cambio di personaggio in modalità "character": nuovo sfondo (o notifica se manca).
    Connections {
        target: Characters
        function onCurrentIdChanged(): void {
            if (root._restored && root.mode === "character") {
                root._afterScan = "applyAndNotify";
                root.scan();
            }
        }
    }

    Connections {
        target: Settings
        function onLoadedChanged(): void {
            root.restore();
        }
    }

    Process {
        id: scanner

        command: ["find", Quickshell.shellPath("assets/characters"), "-mindepth", "2", "-maxdepth", "2", "-iregex", ".*/wallpaper\\.\\(png\\|jpe?g\\|webp\\)"]
        stdout: StdioCollector {
            onStreamFinished: {
                const map = {};
                for (const line of text.split("\n")) {
                    const parts = line.split("/");
                    if (parts.length >= 2)
                        map[parts[parts.length - 2]] = line;
                }
                root.characterWallpapers = map;
                const action = root._afterScan;
                root._afterScan = "";
                if (action !== "")
                    root._applyCharacter(action === "applyAndNotify");
            }
        }
    }
}
