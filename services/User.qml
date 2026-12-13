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

    // Ritaglio quadrato centrato e salvataggio atomico (prima un file temporaneo, poi mv).
    // Percorsi passati come argomenti ($1, $2), mai incollati nel comando: niente problemi con spazi o apici.
    function setAvatar(path: string): void {
        if (cropper.running)
            return;
        Settings.user.avatarSource = path;
        const size = Theme.quickSettings.avatarSaveSize;
        cropper.command = ["sh", "-c", `magick "$1" -auto-orient -resize ${size}x${size}^ -gravity center -extent ${size}x${size} "$2.tmp.png" && mv "$2.tmp.png" "$2"`, "sh", path, avatarPath];
        cropper.running = true;
    }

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
        id: cropper

        // FileView non si accorge di un file creato dopo l'avvio: lo ricarichiamo noi.
        onExited: avatarFile.reload()
    }

    Process {
        id: remover

        command: ["rm", "-f", root.avatarPath]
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
