pragma Singleton
// Stato del blocco schermo e autenticazione PAM (password dell'utente, config/pam/lockscreen).
// `locked` sopravvive ai ricaricamenti della config (PersistentProperties): modificare un file
// della shell a schermo bloccato non deve sbloccarlo. La grafica è in modules/lock/.
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.Pam
import qs.common

Singleton {
    id: root

    readonly property bool locked: persist.locked
    // Il compositor ha confermato il blocco (le superfici sono a schermo): ora si può sospendere.
    property bool secure: false
    // Password scritta (condivisa fra i monitor: scrivi su uno, si vede su tutti).
    property string password: ""
    readonly property bool busy: pam.active
    property string errorText: ""
    // Aumenta a ogni errore: la grafica lo osserva per la "scossa" del campo.
    property int failures: 0
    // Sblocco riuscito: la grafica svanisce, poi `finishUnlock()` toglie davvero il blocco.
    property bool unlocking: false

    function lock(): void {
        if (persist.locked)
            return;
        GlobalStates.close();
        GlobalStates.sessionMenuOpen = false;
        password = "";
        errorText = "";
        unlocking = false;
        persist.locked = true;
    }

    function submit(): void {
        if (pam.active || unlocking || password === "")
            return;
        errorText = "";
        pam.start();
    }

    function finishUnlock(): void {
        persist.locked = false;
        unlocking = false;
    }

    // Sblocco senza password: solo via IPC, per emergenza da un'altra TTY (vedi docs/componenti/blocco.md).
    function forceUnlock(): void {
        pam.abort();
        password = "";
        finishUnlock();
    }

    // All'avvio: se Hyprland risulta già bloccato (la shell è stata riavviata o è andata in crash
    // a schermo bloccato), riprendiamo subito il blocco. Grazie a misc.allow_session_lock_restore
    // il nuovo blocco "subentra" e si sblocca con la password, invece dello schermo rosso.
    Process {
        running: true
        command: ["hyprctl", "locked"]
        stdout: StdioCollector {
            onStreamFinished: if (text.trim() === "true" && !persist.locked) {
                console.info("Sessione già bloccata all'avvio: riprendo il blocco");
                root.lock();
            }
        }
    }

    PersistentProperties {
        id: persist

        reloadableId: "lockState"

        property bool locked: false
    }

    PamContext {
        id: pam

        configDirectory: Quickshell.shellPath("config/pam")
        config: "lockscreen"

        // pam_unix chiede "Password:": rispondiamo con quanto scritto.
        onPamMessage: {
            if (responseRequired)
                respond(root.password);
            else if (messageIsError)
                root.errorText = message;
        }
        onCompleted: result => {
            root.password = "";
            if (result === PamResult.Success) {
                root.failures = 0;
                root.unlocking = true;
            } else {
                root.errorText = "Password errata";
                root.failures++;
            }
        }
        onError: error => {
            root.password = "";
            root.errorText = `Errore di autenticazione (${PamError.toString(error)})`;
            root.failures++;
        }
    }
}
