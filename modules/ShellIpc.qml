// Tutti i comandi IPC della shell, raccolti in un posto solo.
// Si chiamano da terminale o dai keybind di Hyprland:  qs ipc call <target> <funzione> [arg]
// Elenco completo: qs ipc show
import QtQuick
import Quickshell
import Quickshell.Io
import qs.common

Scope {
    IpcHandler {
        target: "shell"

        function ping(): string {
            return "pong";
        }
    }

    IpcHandler {
        target: "character"

        function next(): void {
            Characters.next();
        }

        function set(id: string): string {
            return Characters.set(id) ? "ok" : `personaggio "${id}" non trovato`;
        }

        function current(): string {
            return Characters.currentId;
        }

        function list(): string {
            return Characters.list.map(c => c.id).join("\n");
        }
    }

    IpcHandler {
        target: "panel"

        function toggle(name: string): void {
            GlobalStates.toggle(name);
        }

        function close(): void {
            GlobalStates.close();
        }
    }
}
