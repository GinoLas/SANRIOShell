# Architettura

## Il quadro generale

```mermaid
flowchart LR
    H[Hyprland] -- "avvia (shell.lua)" --> Q[qs / Quickshell]
    H -- "keybind → qs ipc call" --> IPC[IpcHandler]
    Q --> S[shell.qml]
    S --> M[modules/: barra, pannelli…]
    M --> C[components/: pill, pulsanti…]
    M --> SV[services/: audio, rete…]
    C --> T[common/: Theme, Motion…]
    SV --> SYS[(Sistema: PipeWire, NetworkManager, BlueZ, UPower…)]
    T --> P[(generated/: palette matugen)]
```

**Strati, dal basso verso l'alto:**

1. **`common/`** — singleton senza grafica: tema (colori, forme, font), preset di animazione, impostazioni, stato globale.
2. **`services/`** — singleton che leggono il sistema e offrono *proprietà* (es. `volume`) e *funzioni* (es. `setVolume()`).
   Sono gli unici autorizzati a eseguire comandi esterni.
3. **`components/`** — elementi grafici generici, ignari di "audio" o "rete": ricevono dati tramite proprietà ed emettono segnali.
4. **`modules/`** — assemblano componenti e servizi in parti concrete della shell.
5. **`shell.qml`** — istanzia i moduli e basta.

È la stessa idea di separare in C la logica (`.c` con le funzioni) dall'interfaccia: chi disegna non sa *come* si alza il volume, chiama solo `Audio.setVolume()`.

## Integrazione con Hyprland

- `~/.config/hypr/hyprland.lua` contiene **una sola riga** aggiunta: `require("shell")`.
  (Backup dell'originale: `hyprland.lua.bak-2026-12-13`.)
- `~/.config/hypr/shell.lua` contiene autostart e keybind della shell.
  L'autostart usa l'evento `hyprland.start`, che scatta una volta sola all'avvio (non ai reload), e `qs -n` per evitare istanze doppie.
- I keybind chiameranno `qs ipc call <target> <funzione>`: ogni pannello apribile da tastiera avrà un `IpcHandler` (vedi CONCETTI-QML).

## Scelte tecniche

| Scelta | Perché |
|---|---|
| Moduli nativi Quickshell (Pipewire, Networking, Bluetooth, UPower, Mpris…) invece di comandi esterni | Dati aggiornati per *eventi* (niente polling), niente parsing fragile di testo |
| `qs -p <cartella>` invece di `qs` semplice | Funziona uguale anche se un giorno esistessero altre config in `~/.config/quickshell/` |
| `//@ pragma UseQApplication` in `shell.qml` | Serve ai menu della system tray (Fase 2), che usano widget Qt "classici" |

*(La scelta per l'animazione "espansione dalla barra" sarà documentata qui in Fase 3.)*
