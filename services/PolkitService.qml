pragma Singleton
// Agente polkit della shell: quando un programma chiede i permessi di amministratore (es. timedatectl,
// pkexec, il gestore dei pacchetti) polkit si rivolge a noi e la shell mostra PolkitDialog.
// Senza un agente registrato queste richieste fallivano in silenzio.
import QtQuick
import Quickshell
import Quickshell.Services.Polkit

Singleton {
    id: root

    // La richiesta in corso (null se nessuna).
    readonly property var flow: agent.flow
    readonly property bool active: agent.isActive && flow !== null
    readonly property bool registered: agent.isRegistered
    // Password sbagliate in questa richiesta (fa scuotere il campo).
    property int failures: 0
    // Dalla conferma alla risposta di polkit il campo resta disattivato.
    property bool busy: false

    function submit(text: string): void {
        if (!flow || busy)
            return;
        busy = true;
        flow.submit(text);
    }

    function cancel(): void {
        busy = false;
        flow?.cancelAuthenticationRequest();
    }

    onActiveChanged: {
        failures = 0;
        busy = false;
    }

    PolkitAgent {
        id: agent
    }

    Connections {
        target: root.flow
        ignoreUnknownSignals: true

        function onAuthenticationFailed(): void {
            root.failures++;
            root.busy = false;
        }
        function onIsResponseRequiredChanged(): void {
            if (root.flow?.isResponseRequired)
                root.busy = false;
        }
        function onIsCompletedChanged(): void {
            root.busy = false;
        }
    }
}
