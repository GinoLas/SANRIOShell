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

## Fase 1 — Tema, personaggi e barra di base (2026-12-13)

**Fatto**
- Singleton `Theme`, `Motion`, `Settings`, `GlobalStates`, più `Characters` e `PaletteData` (lettura della palette).
- `config/characters.json` con My Melody, Cinnamoroll e Kuromi; `scripts/generate-palettes.sh` (matugen 4.2) genera
  `generated/<id>.light.json` e `<id>.dark.json`. Se una palette manca, la shell la genera da sola (`services/PaletteGenerator.qml`).
- Placeholder dei personaggi: forma M3 (`MaterialShape`: fiore, cookie, stella morbida…) con l'iniziale.
  Le immagini vere in `assets/characters/<id>/icon.png` vengono rilevate senza riavvio (`FolderListModel`).
- Barra su ogni monitor (`Variants`): personaggio, workspace (clic, rotellina, indicatore "a bruco"), ora e data.
- Cambio personaggio con clic o `qs ipc call character next|set <id>`: tutti i colori sfumano in 800 ms.
- Componenti riutilizzabili: `Pill`, `StateLayer`, `StyledText`, `MaterialIcon`, `MaterialShape`, `CharacterAvatar`.
- Animazioni M3 Expressive come curve Bézier con overshoot (`SpatialAnim`, `EffectAnim`, `ColorAnim`), con "Riduci animazioni".

**Problemi e soluzioni**
- *Ruoli colore `onPrimary`, `onSurface`…:* per QML `on` + Maiuscola è un gestore di segnale. Un valore iniziale dava
  "Cannot assign a value to a signal", un `Behavior` faceva **andare in crash** Quickshell (verificato con test isolati).
  Soluzione: nei JSON le chiavi restano `snake_case` (`on_primary`); in `Theme` si animano copie interne `_onPrimary`
  e il ruolo pubblico `onPrimary` viene collegato con `Qt.binding` in `Component.onCompleted`. L'API resta quella M3.
- *Singleton "vuoto":* `Workspaces.activeIdFor` risultava "non è una funzione". Leggendo il log `-vv` si vede il `qmldir`
  generato da Quickshell: il file non era marcato come singleton. Causa: lo scanner si ferma alla prima `{`, e il
  commento d'intestazione ne conteneva una prima di `pragma Singleton`. Regola del progetto: `pragma Singleton` alla riga 1.
- *`FileView` e figli:* un `Connections` dentro un `FileView` finisce nella proprietà `adapter` → dichiararlo come proprietà.
- *`left`/`right` su un `Rectangle`:* sono proprietà FINAL di `Item` (ancore) → rinominate `leftEdge`/`rightEdge`.
- *Indicatore dei workspace stirato:* `rightEdge` era calcolato da `leftEdge`, che durante l'animazione restituisce il
  valore intermedio → i due ritardi si sommavano. Ora entrambi i bordi partono dalla destinazione.
- *Hyprland 0.57 + config Lua:* `hyprctl dispatch workspace 1` fallisce; serve `hl.dsp.focus({ workspace = 1 })`.
  `Hyprland.dispatch()` di Quickshell passa la stringa così com'è, quindi i servizi la scrivono in Lua.
- *`FolderListModel` su una cartella che non esisteva all'avvio* non si accorge dei file aggiunti dopo → create in anticipo
  le cartelle dei tre personaggi (con `.gitkeep`). Per un personaggio nuovo basta crearne la cartella prima di sceglierlo.
- *Pill troppo basse (28 px):* margine verticale ridotto → pill da 36 px, più "Expressive".
- *Screenshot:* solo la striscia della barra (`grim -g`), mai lo schermo intero.

**Concetti nuovi:** proprietà tipizzate/`readonly`/`required`, binding, segnali e `Connections`, componenti = file,
moduli `qs.*`, singleton, `FileView` + `JsonAdapter`, `Process`, `PanelWindow`, `Variants`, `Repeater`, `anchors`/`Row`,
`Behavior` e curve, `MouseArea`/`WheelHandler`, `QtQuick.Shapes`, `FolderListModel`, font variabili.

**Ritocchi dopo la prova dell'utente**
- Rotellina sui workspace invertita: su = numero più alto.
- Troppo spazio tra barra e finestre (pill 36 px + margine + `gaps_out` 20 di Hyprland): la zona riservata ora è
  12 px più bassa della barra, così le finestre iniziano a y=54 invece di 64. Fatto lato shell, senza toccare `hyprland.lua`.
- Icona del personaggio ritagliata a cerchio (`ClippingRectangle` di `Quickshell.Widgets`, `PreserveAspectCrop`) con un
  bordino `primary`. Durante la modifica è comparso un *binding loop* (misura → ricarica dell'immagine → stato → misura):
  risolto separando `hasImage` (c'è il file, decide le misure) da `showsImage` (il file è leggibile, decide cosa si vede).
- Scroll veloce sui workspace che "perdeva" passi: un evento poteva valere più tacche ma ne veniva usata una sola, e la
  posizione di partenza era il workspace attivo non ancora aggiornato da Hyprland. Ora si consumano tutte le tacche e si
  parte dall'ultima destinazione richiesta; si va direttamente al numero (`focus(n)`), fermandosi agli estremi.
