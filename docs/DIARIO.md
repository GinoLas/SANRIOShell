# Diario di sviluppo

## Fase 0 — Preparazione (2026-12-13)

**Fatto**
- Verificate le versioni: Quickshell 0.3.2, Hyprland 0.57.2 (config Lua), Qt 6.12.0.
- Controllate tutte le dipendenze di tutte le fasi → `DIPENDENZE.md` con un comando unico di installazione.
- Creati repository git, `.gitignore`, struttura delle cartelle, `CLAUDE.md`, scheletro di `docs/`.
- `.qmlls.ini` vuoto: Quickshell l'ha sostituito con un symlink alla config generata al primo avvio (verificato).
- `shell.qml` minimale con un `IpcHandler` di diagnostica (`qs ipc call shell ping` → `pong`).
- Backup di `hyprland.lua` → `hyprland.lua.bak-2026-12-13`; creato `shell.lua` con l'autostart; aggiunta a `hyprland.lua` la sola riga `require("shell")`.

**Problemi e soluzioni**
- *Il `require("shell")` viene davvero caricato?* `hyprctl configerrors` vuoto non basta a dirlo. Verificato aggiungendo temporaneamente un keybind di prova in `shell.lua` e cercandolo in `hyprctl binds` (poi rimosso).
- *Conflitti di tasti:* `SUPER+M` (esci da Hyprland) e `SUPER+V` (flottante) sono già usati in `hyprland.lua` → alternative proposte in `KEYBINDS.md`.
- *Pacchetto icone:* `ttf-material-symbols-variable-git` (AUR) è un pacchetto `-git`; controllato il PKGBUILD: scarica solo i file dei font, non l'intero (enorme) repository di Google.
- Il file della specifica si chiamava `prompt_shell_sanrio.md`: rinominato in `PROMPT.md` come previsto dalla struttura.

**Da segnalare (non toccato)**
- `hyprpaper` è avviato da `hyprland.lua` (sfondo `~/Pictures/Wallpapers/cinnamonroll.png`) → si disattiverà in Fase 9.
- `mako` è in esecuzione (avviato da D-Bus/systemd, non da `hyprland.lua`) → va disattivato in Fase 6.

**Concetti nuovi:** QML dichiarativo, `import`, `ShellRoot`, `IpcHandler`, pragma, ricaricamento a caldo.
