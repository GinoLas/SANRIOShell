pragma Singleton
// Sfondo del desktop, disegnato dalla shell stessa (modules/background/, con dissolvenza).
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
    // Sfondo mostrato dalla shell (modules/background/) e dal blocco schermo, calcolato dalle
    // impostazioni: quello del personaggio se scelto ed esistente, altrimenti l'immagine scelta.
    // Vuoto = nessuna immagine (colore del tema).
    readonly property string current: mode === "character" && characterWallpaper !== "" ? characterWallpaper : customPath

    // Azione da fare appena la scansione finisce: "" | "applyAndNotify" (avvisa se manca).
    property string _afterScan: ""
    property bool _restored: false

    function scan(): void {
        if (!scanner.running)
            scanner.running = true;
    }

    function setCustom(path: string): void {
        Settings.wallpaper.mode = "custom";
        Settings.wallpaper.path = path;
    }

    // Passa allo sfondo del personaggio (pulsante nel pannello).
    function useCharacter(): void {
        Settings.wallpaper.mode = "character";
        _afterScan = "applyAndNotify";
        scan();
    }

    // All'avvio: cerca gli sfondi dei personaggi (servono a `current` in modalità "character").
    // Senza notifiche: se manca lo sfondo del personaggio non serve avvisare a ogni login.
    function restore(): void {
        if (_restored)
            return;
        _restored = true;
        scan();
    }

    // Lo sfondo lo disegna la shell (Fase 9): `current` segue già le impostazioni e Background
    // fa la dissolvenza. Resta solo da controllare se il personaggio ha uno sfondo.

    function _applyCharacter(notify: bool): void {
        if (characterWallpaper === "" && notify)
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

    // Lo sfondo ora lo disegna la shell: va ripristinato appena il servizio nasce (avvio e
    // ricaricamenti), senza aspettare che qualcuno lo chieda.
    Component.onCompleted: restore()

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
