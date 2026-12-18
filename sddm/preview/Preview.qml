// Anteprima di sviluppo senza SDDM: finti sddm/userModel/sessionModel/keyboard, poi carica
// Main.qml del tema installato/di prova. Uso:
//   qml6 sddm/preview/Preview.qml -- <cartella del tema> [immagine.png da salvare]
// La password giusta della finta login è "ok".
import QtQuick
import QtQuick.Window

Window {
    id: win

    readonly property var args: Qt.application.arguments
    readonly property string themeDir: args[args.length - 2] ?? ""
    readonly property string shotPath: args[args.length - 1] ?? ""

    width: 1600
    height: 900
    visible: true
    color: "black"

    QtObject {
        id: sddm

        property bool canPowerOff: true
        property bool canReboot: true
        property bool canSuspend: true
        property bool canHibernate: false
        signal loginFailed
        signal loginSucceeded

        function login(user, password, session): void {
            console.log("login", user, session);
            fake.ok = password === "ok";
            fake.restart();
        }
        function powerOff(): void {
            console.log("powerOff");
        }
        function reboot(): void {
            console.log("reboot");
        }
        function suspend(): void {
            console.log("suspend");
        }
    }

    Timer {
        id: fake

        property bool ok: false

        interval: 800
        onTriggered: ok ? sddm.loginSucceeded() : sddm.loginFailed()
    }

    ListModel {
        id: userModel

        property int lastIndex: 0

        ListElement {
            name: "ginolas"
            realName: ""
        }
    }

    ListModel {
        id: sessionModel

        property int lastIndex: 0

        ListElement {
            name: "Hyprland"
        }
        ListElement {
            name: "Hyprland (uwsm-managed)"
        }
    }

    QtObject {
        id: keyboard

        property bool capsLock: false
    }

    Loader {
        id: loader

        anchors.fill: parent
        source: "file://" + win.themeDir + "/Main.qml"
        focus: true
        onStatusChanged: if (status === Loader.Error)
            Qt.exit(1)
    }

    // Con "errore" nel nome dell'immagine: simula una password sbagliata.
    Timer {
        running: win.shotPath.indexOf("errore") >= 0
        interval: 1200
        onTriggered: sddm.loginFailed()
    }

    // Con un percorso .png: salva un'immagine dopo le animazioni d'ingresso ed esce.
    Timer {
        running: win.shotPath.endsWith(".png")
        interval: 2500
        onTriggered: loader.item.grabToImage(r => {
            r.saveToFile(win.shotPath);
            Qt.exit(0);
        })
    }
}
