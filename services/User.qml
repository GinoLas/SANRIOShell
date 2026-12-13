pragma Singleton
// Utente: nome di login, nome visualizzato (campo GECOS di /etc/passwd, altrimenti il login
// con l'iniziale maiuscola) e foto profilo standard ~/.face (la userà anche la lockscreen).
// La foto si sceglie tra le immagini di ~/Pictures/Propics: viene ritagliata quadrata al centro
// con ImageMagick e salvata in ~/.face. `avatarVersion` aumenta a ogni cambio (ricarica le immagini).
import QtQuick
import Qt.labs.folderlistmodel
import Quickshell
import Quickshell.Io
import qs.common

Singleton {
    id: root

    readonly property string login: Quickshell.env("USER") ?? ""
    property string _gecos: ""
    readonly property string displayName: _gecos !== "" ? _gecos : login.charAt(0).toUpperCase() + login.slice(1)
    readonly property string initial: displayName.charAt(0).toUpperCase()

    readonly property string avatarPath: `${Quickshell.env("HOME")}/.face`
    readonly property string pictureDirectory: `${Quickshell.env("HOME")}/Pictures/Propics`
    property bool hasAvatar: false
    property int avatarVersion: 0
    readonly property bool busy: cropper.running

    // Immagini proposte (si aggiorna da solo se aggiungi o togli file).
    readonly property FolderListModel pictures: FolderListModel {
        folder: `file://${root.pictureDirectory}`
        nameFilters: ["*.png", "*.jpg", "*.jpeg", "*.webp", "*.PNG", "*.JPG", "*.JPEG", "*.WEBP"]
        showDirs: false
        sortField: FolderListModel.Name
    }

    // Cartella immagini dell'utente (xdg-user-dir PICTURES), per il selettore del menu della shell.
    property string picturesRoot: `${Quickshell.env("HOME")}/Pictures`
    readonly property string backupPath: `${avatarPath}.bak`

    // Ritaglio quadrato centrato e salvataggio (vedi setAvatarCrop).
    function setAvatar(path: string): void {
        setAvatarCrop(path, -1, -1, -1);
    }

    // Ritaglio quadrato di lato `side` con angolo in (x, y), in pixel dell'immagine originale
    // (side < 0 = quadrato più grande possibile, centrato). La foto precedente va in ~/.face.bak;
    // salvataggio atomico (file temporaneo, poi mv). Percorsi passati come argomenti ($1, $2):
    // mai incollati nel comando, quindi niente problemi con spazi o apici.
    function setAvatarCrop(path: string, x: int, y: int, side: int): void {
        if (cropper.running)
            return;
        Settings.user.avatarSource = path;
        const size = Theme.quickSettings.avatarSaveSize;
        const crop = side > 0 ? `-crop ${side}x${side}+${x}+${y} +repage -resize ${size}x${size}` : `-resize ${size}x${size}^ -gravity center -extent ${size}x${size}`;
        cropper.command = ["sh", "-c", `[ -f "$2" ] && cp -f "$2" "$2.bak"; magick "$1" -auto-orient ${crop} "$2.tmp.png" && mv "$2.tmp.png" "$2"`, "sh", path, avatarPath];
        cropper.running = true;
    }

    // Toglie la foto (torna l'iniziale); la precedente resta in ~/.face.bak.
    function removeAvatar(): void {
        Settings.user.avatarSource = "";
        remover.running = true;
    }

    Process {
        running: true
        command: ["getent", "passwd", root.login]
        stdout: StdioCollector {
            // Formato: login:x:uid:gid:GECOS:home:shell. Il nome è la parte prima della prima virgola.
            onStreamFinished: root._gecos = (text.split(":")[4] ?? "").split(",")[0].trim()
        }
    }

    Process {
        running: true
        command: ["xdg-user-dir", "PICTURES"]
        stdout: StdioCollector {
            onStreamFinished: if (text.trim() !== "")
                root.picturesRoot = text.trim()
        }
    }

    Process {
        id: cropper

        // FileView non si accorge di un file creato dopo l'avvio: lo ricarichiamo noi.
        onExited: avatarFile.reload()
    }

    Process {
        id: remover

        command: ["sh", "-c", `[ -f "$1" ] && mv -f "$1" "$1.bak"`, "sh", root.avatarPath]
        onExited: avatarFile.reload()
    }

    FileView {
        id: avatarFile

        path: root.avatarPath
        watchChanges: true
        printErrors: false
        onLoaded: {
            root.hasAvatar = true;
            root.avatarVersion++;
        }
        onLoadFailed: {
            root.hasAvatar = false;
            root.avatarVersion++;
        }
        onFileChanged: reload()
    }
}
