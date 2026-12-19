# CLAUDE.md — convenzioni del progetto

Shell desktop Quickshell (QML) per Hyprland, tema Sanrio × Material 3 Expressive. Specifica completa: `PROMPT.md`.
Sviluppo a fasi (0–10, tutte completate): a fine fase fermarsi, resoconto (§6 di PROMPT.md), attendere "procedi". Tag git `fase-N`.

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

## Preferenze dell'utente
- **Niente slogan/battute** negli stati vuoti (anche se PROMPT.md li suggerisce): sezione nascosta o testo neutro.
- Pannelli espandibili: usare `SpatialAnim { speed: "panel" / "panelClose" }` (più elastici dello standard M3).

## Trappole note (verificate)
- `pragma Singleton` **alla riga 1**: lo scanner di Quickshell si ferma alla prima `{` (anche in un commento) e il file non viene riconosciuto come singleton, senza errori.
- Proprietà `on` + Maiuscola (`onPrimary`): niente valore iniziale né `Behavior` (crash). Vedi pattern `_onX` in `common/Theme.qml`.
- Palette JSON con chiavi `snake_case` (matugen); `Theme` espone i ruoli M3 in camelCase.
- `Hyprland.dispatch()` vuole sintassi **Lua**: `hl.dsp.focus({ workspace = N })`.
- Figli di `FileView` finiscono in `adapter`: altri oggetti vanno dichiarati come proprietà.
- Un binding che legge una proprietà con `Behavior` ottiene il valore intermedio: calcolare dalle destinazioni.
- `FolderListModel` non vede cartelle create dopo l'avvio.
- Tasti già definiti in `hyprland.lua`: in `shell.lua` fare `hl.unbind(key)` prima di `hl.bind` (altrimenti scattano due volte).
- Luminosità: sysfs non notifica; si usano gli eventi `udevadm monitor --subsystem-match=backlight`.
- Icone Material Symbols: `renderType: Text.CurveRendering` (già in `MaterialIcon`), altrimenti FILL=1 si rompe.
- Screenshot: l'utente ha autorizzato a committarli anche con copertine/sfondi (uso personale). Mai a schermo intero.
- Firefox/YouTube via MPRIS: dopo un seek ripubblica i metadati senza `mpris:length` e Quickshell riporta durata = posizione; `Media.length` tiene il massimo visto per brano. Da in pausa spesso non dà la durata.
- `Behavior` su una proprietà `readonly` = errore di caricamento: la shell non parte (la barra sparisce!). Riavviare subito dopo il fix.
- Quickshell non registra un agente BlueZ: `BluetoothService` usa `bluetoothctl` come agente (sì solo per 60 s dopo un pair chiesto dall'utente).
- `Quickshell.Bluetooth` si aggancia a BlueZ solo all'avvio: se `bluetooth.service` parte dopo la shell, serve riavviare qs.
- hyprpaper 0.8: `hyprctl hyprpaper wallpaper` col monitor vuoto risponde ok ma non cambia nulla: un comando per monitor.
- Sfondi in `~/Pictures/Wallpapers` (W maiuscola); scelta in `settings.json` → `wallpaper.{mode,path}`.
- `ScriptModel.values` vuole un array JS (una `list<T>` lo lascia vuoto: usare `var` o `Array.from`).
- `Quickshell.iconPath(nome, true)` → "" se l'icona manca; `image://icon/…` di un'icona mancante dà il riquadro a scacchi.
- Liste di oggetti che cambiano: `ScriptModel` (con `objectProp` se gli oggetti sono ricreati), non array nudi nei Repeater.
- mako è attivato da D-Bus: finché gira, il NotificationServer non registra il nome (warning nel log, ritenta da solo).
- Dopo un ricaricamento `qs ipc` può rispondere "Not ready" per qualche secondo: attendere, non è un errore.
- `qs ipc` mentre l'utente usa la shell: i test via IPC possono sovrapporsi ai suoi gesti (è successo col launcher).
- Cartelle nuove sotto `modules/` (nuovo modulo `qs.modules.x`) non si vedono con un ricaricamento: riavviare qs.
- Blocco: per vederlo senza bloccare la sessione, mostrare `LockContent` in una `FloatingWindow` temporanea.
  Non bloccare/inviare password via IPC nei test automatici (negato dal controllo dei permessi): lo prova l'utente.
- Dopo un ciclo blocco/sblocco, il ricaricamento successivo scrive "Session lock object was destroyed without
  unlocking": innocuo se `hyprctl locked` risponde `false` (controllarlo sempre).
- Echo Dot (e simili) si collega spesso come sorgente A2DP: per usarlo come cassa scollegarlo e
  `bluetoothctl connect MAC 0000110b-…` (`BluetoothService.connectAsSpeaker`). Con s2idle, sospendere subito dopo
  una scorciatoia fa risvegliare al rilascio dei tasti (`Motion.suspendSettleDelay`).
- Proprietà chiamate come quelle di Item (`right`, `left`, `top`…) = "Cannot override FINAL property": la sezione
  non si carica. Usare nomi diversi.
- Portale XDG FileChooser: risponde solo al processo chiamante e annulla se esce → inutilizzabile con gdbus.
- `Settings.loaded` diventa vero prima che i valori dell'adapter siano letti: calcolare dai valori (binding), non
  "riapplicare" in onLoadedChanged.
- Sfondo della shell su `WlrLayer.Bottom`: su Background hyprpaper (avviato dopo) lo copre.
- **Mai riavviare qs se `hyprctl locked` è `true`** (hypridle blocca dopo 5 min d'inattività, anche durante il
  lavoro): Hyprland mostra lo schermo rosso. LockService ora riprende il blocco da solo all'avvio; a mano:
  `qs ipc call lock lock`.
- Schermo a 144 Hz: ogni animazione infinita costa ~20% di CPU. Niente loop infiniti a riposo.
- Monitor eDP-1 scalato 1.2: coordinate `grim -g` logiche (1600×900).
- Pagine della pill di stato (`quicksettings`/`wifi`/`bluetooth`/`audio`) = valori di `openPanel` gestiti da `StatusPanel`.
- La finestra della barra resta sempre a tutto schermo: farla bassa a riposo non risparmia CPU e il cambio d'altezza
  fa lampeggiare le pill (Hyprland anima/ricampiona il layer; c'è anche `hl.layer_rule` `no_anim` in shell.lua).
- Scala 1,2: Qt disegna a 2× (`devicePixelRatio` = 2) e Hyprland riduce; la scala vera è
  `Hyprland.monitorFor(screen).scale`.
- `synchronized` (e altre parole riservate JS/QML) non si possono usare come nomi di proprietà: la config non carica.
- `Qt.callLater(() => root…)` in un delegate di Instantiator: `root` non esiste più quando parte. Passare una funzione del singleton (`Qt.callLater(root.f)`).
- `hl.dsp.window.move({ workspace, window = "address:0x…" })` sposta anche la VISTA dell'utente: sempre `follow = false`. Test con finestre proprie (`kitty --class qstest`), poi `kill`.
- Screenshot con finestre dell'utente visibili (es. la panoramica): negati dal controllo dei permessi; verificare col log.
- Finestre che compaiono da sole (toast, OSD): `keyboardFocus` None, mai OnDemand fisso: Hyprland dà loro il focus alla comparsa e l'utente perde quello che scrive.
- Intestazione dei singleton: niente virgolette inverse (backtick) nei commenti prima della prima `{`, altrimenti il
  file non viene riconosciuto come singleton ("X is not defined", nessun altro errore). Un file nuovo non ancora
  usato non è seguito dal ricaricamento automatico: dopo averlo corretto, modificare un file già caricato.
- Ora: usare il servizio `Clock` (`Clock.date`), mai `SystemClock`: i timer di Qt si fermano in sospensione e l'ora resta vecchia fino a un minuto al risveglio.
- `ColorQuantizer` legge solo file locali (URL http → "Failed to load image"): scaricare prima in `Quickshell.cacheDir`.
- PipeWire: `PwNode.isSink` è vero anche per gli stream in USCITA (un'app che suona): per le catture usare `type === PwNodeType.AudioInStream`. Le `properties` arrivano solo con `PwObjectTracker`. Test del microfono: `pw-record - > /dev/null &` e poi `kill`.
- Test della raccolta screenshot: filtrare su uno screenshot proprio (es. `@21-02-34`), non guardare quelli dell'utente.
- Elementi posizionati in `Component.onCompleted` di una PanelWindow: la finestra non ha ancora misura (0×0), riposizionare su `widthChanged`/`heightChanged`.
- `visible` di una finestra calcolato dal `visible` dei suoi figli = circolo vizioso: in una finestra nascosta i figli sono sempre invisibili e non si riapre più. Usare stati propri (es. `shown || opacity > 0`).
- `component X: …` dentro un file della config = "X is not a type" in Quickshell: un componente per file.
- Ripristino di settings.json dopo un test: un backup senza le chiavi nuove non le azzera (l'adapter tiene i valori di prova). Scrivere i predefiniti esplicitamente.
- Screenshot "a schermo intero" sul workspace 9: controllare anche che non sia aperto il workspace speciale (`hyprctl monitors -j` → `specialWorkspace.name` vuoto), oltre a `windows == 0`.
- Strati con `keyboardFocus` None non conoscono i modificatori (Ctrl ecc.): niente scorciatoie Ctrl+rotellina lì.
- Oggetti con `layer.enabled` dentro un antenato con `scale` > 1: texture sfocate, impostare `layer.textureSize` (vedi `renderScale`).
- DragHandler su un elemento che si sposta/ridimensiona durante il gesto: usare `centroid.scenePosition - scenePressPosition`, non `activeTranslation` (relativa all'elemento che si muove).
- Finestre con `mask`: fuori dalla maschera Hyprland non manda i movimenti nemmeno durante un trascinamento. Allargarla a tutto schermo durante il gesto (vedi `DesktopWidgets.interacting`).
- Meteo nei test: non lasciare una località di prova in settings.json (la sceglie l'utente).
- Polkit: test con `pkexec --disable-internal-agent true &` e poi `kill` del PID (mai inserire password).
- Misure di CPU: valide solo con il cursore fermo (`hyprctl cursorpos` uguale prima e dopo); l'utente usa il PC.
- Un file QML chiamato come un tipo di QtQuick (`Palette.qml`) viene oscurato dal tipo predefinito: proprietà `undefined`.
- Anteprime QML con `QT_QPA_PLATFORM=offscreen`: renderer software, MultiEffect/maschere non disegnati. Log di `qml6` su stderr solo con `QT_FORCE_STDERR_LOGGING=1`.
- Singleton creati al primo accesso: il primo `qs ipc call … get` può restituire valori di default.

## Componenti di base
`common/`: `Theme` (colori M3 animati + token shape/spacing/font/weight/icon/bar), `Motion` + `SpatialAnim`/`EffectAnim`/`ColorAnim`,
`Settings` (config/settings.json), `Characters`, `GlobalStates` (`openPanel`). `components/`: `Pill`, `StateLayer`, `StyledText`,
`MaterialIcon`, `MaterialShape`, `CharacterAvatar`, `ShapedImage` (immagine nelle forme della pfp). IPC in `modules/ShellIpc.qml` → `IpcSystem`, `IpcHardware`, `IpcContent`. Token: `Theme.opacity.*`, `Theme.pressedScale`, `Theme.borderWidth`.
`services/`: `Workspaces`, `PaletteGenerator`, `Audio`, `Brightness`, `Battery`, `PowerProfile`, `Media`, `NetworkService`, `BluetoothService`, `NightLight`, `User`, `Performance` (letture solo con `users` > 0), `PolkitService` (agente; finestra `modules/session/PolkitDialog`), `Clock` (ora al minuto, riallineata al risveglio), `DateTime` (NTP e fuso), `Weather` (Open-Meteo, pill `modules/bar/WeatherPill`, pannello `modules/panels/Weather*`, IPC `weather`), `Lyrics` (LRCLIB, solo a testi aperti; vista `modules/media/LyricsView`), `ScreenshotGallery` (launcher "@", vista `modules/launcher/ScreenshotResults`), `Pomodoro` (scheda `modules/panels/PomodoroCard`, IPC `pomodoro`), Panoramica `modules/Overview*` (`GlobalStates.overviewOpen`, LazyLoader). `Screenshot` (grim/wf-recorder; selezione `modules/ScreenshotOverlay`, `GlobalStates.screenshotOpen`). `modules/media/`: pill e pannello musica. `modules/notifications/`: server (servizio `NotificationService`), toast, centro, campanella. `modules/lock/` + `services/LockService` (blocco, PAM `config/pam/lockscreen`), `modules/session/` + `services/Session` (menu sessione, `GlobalStates.sessionMenuOpen`). `modules/settings/` (menu della shell, `GlobalStates.settingsOpen/settingsSection`), `modules/background/` (sfondo, livello Bottom; widget del desktop `Desktop*`, `Workspaces.onDesktop`, `ExpandingPill.tucked`). `modules/launcher/`: launcher (servizi `AppSearch`, `Calculator`, `Emoji`, `Clipboard`). `modules/themes/`: angolo dei temi (personaggi + sfondi, servizio `Wallpaper`). `modules/osd/`: OSD (layer Overlay, mask vuota).
`sddm/`: tema della schermata di accesso SDDM (QML a sé, niente `qs.*`; installato come copia da `scripts/sync-sddm-theme.sh`, rilanciato da `services/SddmSync`; anteprima `sddm/preview/Preview.qml`).
Schermo col focus: `GlobalStates.focusedScreen`.
**Pannelli:** `components/ExpandingPill.qml` (pill → pannello animando `progress`); `BarWindow` = finestra a tutto schermo
con `mask` sui gruppi di pill, `HyprlandFocusGrab`, `keyboardFocus` OnDemand a pannello aperto. Stato: `GlobalStates.openPanel`
+ `panelScreen`, `isOpen(name, screen)`, `toggle(name, screen|null)`. Pannelli in `modules/panels/`, iniziano con `PanelHeader`.
Righe della barra ancorate in alto (non centrate). `Column.implicitWidth` è read-only: wrappare in `Item`. Formattare con `/usr/lib/qt6/bin/qmlformat -i`.
Avvio qs con `--log-rules "qt.qpa.wayland.textinput.warning=false"` (pragma Env non funziona per i log).

## Verifica prima di chiudere una fase
Avvio in background, log senza errori/warning, `qs ipc call …` + screenshot `grim` in `docs/screenshot/`, `hyprctl binds`.

## Documentazione da aggiornare
`docs/README.md`, `ARCHITETTURA.md`, `CONCETTI-QML.md` (glossario per chi conosce il C), `componenti/<modulo>.md`, `KEYBINDS.md`, `DIPENDENZE.md`, `DIARIO.md`.

## Privacy negli screenshot
Mai screenshot a schermo intero (catturano finestre private dell'utente): solo la regione della shell, `grim -g "x,y wxh"`.
Controllare l'immagine prima di committarla.
