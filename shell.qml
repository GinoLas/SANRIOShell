// Punto d'ingresso della shell.
// Qui si istanziano soltanto i moduli: tutta la logica vive in common/, services/,
// components/ e modules/. In Fase 0 la shell è volutamente vuota.
//@ pragma UseQApplication

import QtQuick
import Quickshell
import Quickshell.Io

ShellRoot {
    // Canale IPC di diagnostica: `qs ipc call shell ping` deve rispondere "pong".
    IpcHandler {
        target: "shell"

        function ping(): string {
            return "pong";
        }
    }
}
