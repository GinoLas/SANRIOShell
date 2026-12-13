// Tutti i comandi IPC della shell, divisi per argomento in tre file.
// Si chiamano da terminale o dai keybind di Hyprland:  qs ipc call <target> <funzione> [arg]
// Elenco completo: qs ipc show
import Quickshell

Scope {
    IpcSystem {}
    IpcHardware {}
    IpcContent {}
}
