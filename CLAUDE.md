# CLAUDE.md — convenzioni del progetto

Shell desktop Quickshell (QML) per Hyprland, tema Sanrio × Material 3 Expressive. Specifica completa: `PROMPT.md`.
Sviluppo a fasi: a fine fase fermarsi, resoconto (§6 di PROMPT.md), attendere "procedi". Tag git `fase-N`.

## Ambiente
- Quickshell **0.3.2**, Hyprland **0.57.2** con config **Lua** (`hl.*` API; mai `hyprland.conf`), Qt 6.12. Verificare le API sulla doc della versione installata.
- Avvio: `qs -p ~/.config/quickshell` (autostart in `~/.config/hypr/shell.lua`). Log: `qs log -p ~/.config/quickshell`.
- No `sudo`: pacchetti mancanti → `docs/DIPENDENZE.md` + comando unico nel resoconto.
- In `~/.config/hypr/` si modifica solo `shell.lua`; `hyprland.lua` contiene solo la riga `require("shell")` aggiunta da noi.
- Tasti occupati in hyprland.lua: `SUPER+M`, `SUPER+V` (vedi docs/KEYBINDS.md).

## Struttura
`common/` singleton di tema/stato · `services/` singleton di sistema (unici a lanciare `Process`) ·
`components/` grafica riutilizzabile · `modules/` parti della shell · `scripts/` · `config/` · `generated/` (ignorato) · `docs/`.

## Convenzioni di codice
- Codice in inglese, commenti e documentazione in **italiano**. Intestazione di 2–4 righe in ogni file; commentare il *perché*.
- Un componente per file, < ~200 righe. Proprietà tipizzate, `var` solo se inevitabile. Segnali verso l'esterno.
- Nessun valore di design hardcoded: colori/raggi/spaziature/durate/font solo da `Theme`/`Motion`.
- Preferire i moduli nativi Quickshell (Pipewire, Networking, Bluetooth, UPower, Mpris, Notifications, SystemTray, Hyprland…).
- Ogni pannello apribile da tastiera: stato in `GlobalStates` + `IpcHandler`.

## Verifica prima di chiudere una fase
Avvio in background, log senza errori/warning, `qs ipc call …` + screenshot `grim` in `docs/screenshot/`, `hyprctl binds`.

## Documentazione da aggiornare
`docs/README.md`, `ARCHITETTURA.md`, `CONCETTI-QML.md` (glossario per chi conosce il C), `componenti/<modulo>.md`, `KEYBINDS.md`, `DIPENDENZE.md`, `DIARIO.md`.

## Privacy negli screenshot
Mai screenshot a schermo intero (catturano finestre private dell'utente): solo la regione della shell, `grim -g "x,y wxh"`.
Controllare l'immagine prima di committarla.
