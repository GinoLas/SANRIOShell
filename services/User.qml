pragma Singleton
// Utente: nome di login, nome visualizzato (campo GECOS di /etc/passwd, altrimenti il login
// con l'iniziale maiuscola) e foto profilo standard ~/.face. Osserva il file: se cambia,
// `avatarVersion` aumenta e le immagini si ricaricano.
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    readonly property string login: Quickshell.env("USER") ?? ""
    property string _gecos: ""
    readonly property string displayName: _gecos !== "" ? _gecos : login.charAt(0).toUpperCase() + login.slice(1)
    readonly property string initial: displayName.charAt(0).toUpperCase()

    readonly property string avatarPath: `${Quickshell.env("HOME")}/.face`
    property bool hasAvatar: false
    property int avatarVersion: 0

    Process {
        running: true
        command: ["getent", "passwd", root.login]
        stdout: StdioCollector {
            // Formato: login:x:uid:gid:GECOS:home:shell. Il nome è la parte prima della prima virgola.
            onStreamFinished: root._gecos = (text.split(":")[4] ?? "").split(",")[0].trim()
        }
    }

    FileView {
        path: root.avatarPath
        watchChanges: true
        printErrors: false
        onLoaded: {
            root.hasAvatar = true;
            root.avatarVersion++;
        }
        onLoadFailed: root.hasAvatar = false
        onFileChanged: reload()
    }
}
