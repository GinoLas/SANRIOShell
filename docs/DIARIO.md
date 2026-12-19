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

## Fase 2 — Indicatori di sistema e OSD (2026-12-13)

**Fatto**
- Servizi `Audio` (Pipewire nativo), `Brightness` (brightnessctl + eventi udev), `Battery` (UPower nativo),
  `PowerProfile` (power-profiles-daemon nativo), con comandi IPC per provarli da terminale.
- Barra: pill degli indicatori (volume, luminosità, batteria con percentuale) e system tray con menu M3 e sottomenu.
- OSD verticale "alla Android" per volume e luminosità, sul monitor col focus, senza intercettare il mouse.
- Tasti multimediali spostati in `shell.lua` (`hl.unbind` + `hl.bind`).
- Nuovi componenti: `StatusIcon`; `MaterialIcon` ora fa un "pop" quando cambia icona.

**Problemi e soluzioni**
- *Luminosità senza polling:* il file sysfs della retroilluminazione non notifica i cambiamenti (inotify non funziona
  su sysfs). Ma il kernel emette un evento udev `change` a ogni modifica, anche da firmware: verificato con
  `udevadm monitor` + `brightnessctl`. Il servizio tiene aperto `udevadm monitor` e rilegge il valore a ogni riga.
- *Tasti doppi:* definire gli stessi `XF86…` in `shell.lua` li avrebbe fatti scattare due volte (+10% invece di +5%).
  Il wiki di Hyprland documenta `hl.unbind(tasto)`, che rimuove i binding registrati prima: `shell.lua` è caricato per
  ultimo, quindi li toglie e li ridefinisce. Verificato con `hyprctl binds` (un solo binding per tasto).
- *Comandi multipli molto rapidi* (`audio up` ×3 in fila): verificato che si sommano correttamente (+15%).
- *Icone mancanti nei menu della tray* (quadrato magenta e warning "Could not load icon"): senza tema di icone Qt usa
  solo `hicolor`. Risolto con `//@ pragma IconTheme breeze` in `shell.qml`.
- *Collaudo della tray senza poter cliccare:* avviato `rog-control-center --background` (ha un'icona in tray) e aggiunto
  temporaneamente un comando IPC di debug per aprire il menu; rimossi entrambi dopo la verifica.
- *Finestrella "Config reloaded" in alto a sinistra:* è l'avviso di Quickshell a ogni ricaricamento, non un bug.

**Concetti nuovi:** `Scope`, Pipewire e `PwObjectTracker`, `Process` di lunga durata con `SplitParser`, layer Wayland
(`WlrLayershell.layer`), maschera di input (`mask: Region {}`), `PopupWindow` e ancoraggio, `HyprlandFocusGrab`,
`QsMenuOpener`, `IconImage`, `SequentialAnimation` infinita, pragma `IconTheme`.

## Fase 3 — Sistema di espansione e primi pannelli (2026-12-13)

**Fatto**
- `ExpandingPill`: una pill che *diventa* il pannello animando una sola proprietà `progress` (larghezza, altezza,
  raggio, dissolvenze, ombra). Le pill vicine si spostano perché la larghezza fa parte della `Row`.
- `BarWindow` riscritta: finestra a tutto schermo trasparente con `exclusiveZone` della sola barra, maschera di input
  sui gruppi di pill, `HyprlandFocusGrab` per "clic fuori = chiudi", tastiera solo a pannello aperto.
- Pannelli **Suono** (volume, muto, microfono, luminosità, dispositivo di uscita, volume per app) e **Calendario**.
- Componenti `M3Slider`, `IconButton`, `PanelHeader`, `SectionLabel`; `Audio` esteso con dispositivi, app, microfono.
- `GlobalStates` sa *su quale monitor* è aperto il pannello.

**Problemi e soluzioni**
- *`implicitWidth` di `Column` è in sola lettura* (la calcola dai figli): i pannelli sono un `Item` con larghezza
  fissa che contiene la `Column`. Formattazione sistemata con `qmlformat` (strumento ufficiale Qt).
- *Righe della barra centrate verticalmente:* quando una pill cresce verso il basso la `Row` diventa più alta e le
  altre pill sarebbero scese. Ora le righe sono ancorate in alto.
- *Warning di Qt `QWaylandTextInputv3 … Trying to disable`* a ogni passaggio di focus tastiera: innocuo, interno a Qt.
  `//@ pragma Env QT_LOGGING_RULES=…` non ha effetto (Quickshell applica le sue regole di log); funziona l'opzione
  `--log-rules`, aggiunta all'avvio in `shell.lua`.
- *Screenshot dei pannelli senza contenuti privati:* spostamento temporaneo su un workspace vuoto, cattura, ritorno.
- *Clic ed Esc non verificabili da me* (nessuno strumento di simulazione dell'input installato): da provare a mano.

**Concetti nuovi:** `Component` e `Loader`, animare un solo `progress` e derivare tutto con binding, `clip`,
focus da tastiera e `Keys`, `Region` legata a un item, `WlrLayershell.keyboardFocus`, `Grid`, `transform`/`Translate`,
`RectangularShadow`, angoli diversi per lato (`topLeftRadius`…), `required property modelData`.

**Ritocchi dopo la prova dell'utente**
- *Menu della tray impossibile da chiudere:* `HyprlandFocusGrab` su una `PopupWindow` non bastava. Ora il menu si chiude
  quando il mouse ne esce (`HoverHandler` + timer di 350 ms, annullato se rientri), se il mouse non ci arriva entro
  1,5 s, o riclicando l'icona. Verificati timer e riclic con un comando IPC di debug temporaneo (poi rimosso).
- *Niente slogan:* tolto il messaggio scherzoso del pannello Suono; la sezione "App" sparisce se è vuota.
  Regola per tutto il progetto: il "delight" sta nel movimento e nelle forme, non nei testi.
- *Pannelli più elastici:* nuovi preset `panel`/`panelClose` in `Motion` con overshoot ≈ 10% (prima ≈ 5%).
- *Rimbalzo anche in chiusura:* `progress` ora può scendere sotto 0; sotto 0 le misure si scalano sulla pill
  (`× (1 + progress)`) e non sulla differenza col pannello, che l'avrebbe schiacciata. Curva di chiusura = apertura.
- *Etichette per tutte le sezioni* del pannello Suono (Volume, Microfono, Luminosità, Uscita, App).
- *Rotellina oltre l'ultimo workspace:* crea il workspace successivo (n+1 rispetto all'ultimo con finestre).
  Limite voluto: da un workspace nuovo e vuoto non se ne creano altri, per non lasciare una scia di workspace vuoti.

## Fase 4 — Pill della musica (2026-12-13)

**Fatto**
- Servizio `Media` (MPRIS nativo) con scelta del lettore attivo, comandi, seek, cambio fonte.
- Pill al centro: copertina, titolo · artista con scorrimento, barrette animate; nascosta senza lettori.
- Pannello: selettore delle fonti, copertina grande, testi, barra a onda trascinabile, controlli Expressive
  (play/pausa cerchio ↔ quadrato arrotondato, pulsante premuto che si allarga).
- `SUPER+SHIFT+M` e tasti multimediali in `shell.lua` (via IPC, con `playerctl` come riserva).
- Nuovi componenti: `CoverArt`, `MarqueeText`, `Equalizer`, `WavyProgress`.

**Problemi e soluzioni**
- *Icone "piene" disegnate a pezzi:* con il rendering di default di Qt (distance field) i glifi del font variabile
  Material Symbols con `FILL = 1` escono rovinati. Isolato con una finestra di prova (stesse icone con FILL 0, FILL 1
  normale, FILL 1 + `CurveRendering`): solo la terza è corretta. `MaterialIcon` usa ora `renderType: Text.CurveRendering`.
  Il problema riguardava anche le icone delle fasi precedenti (volume, luminosità…): ora sono nitide.
- *Binding loop su `Media.active`:* `active` leggeva `lastPlayer`, aggiornato a ogni cambio di `active`. Ora
  `lastPlayer` segue `playingPlayer` (il lettore che sta suonando), che non dipende da `active`.
- *Posizione del brano:* MPRIS non la notifica; si interroga 1 volta/s solo a pannello aperto e in riproduzione.
- *Screenshot:* quelli del pannello contengono la copertina dell'album (materiale protetto) → non salvati nel repository.

**Concetti nuovi:** MPRIS, `component` in linea, `Flow`, `TapHandler`, `ScriptAction`, `NumberAnimation on`,
`Image.asynchronous`, `renderType`.

**Ritocchi dopo la prova dell'utente**
- *Barra di avanzamento a scatti:* MPRIS dà la posizione al più una volta al secondo. Ora la posizione è interpolata a
  ogni fotogramma con `FrameAnimation` e risincronizzata col lettore ogni secondo (correzione solo se scarto > 0,25 s).
- *Secondo layout "copertina intera"* (richiesto dall'utente), alternabile con un pulsantino nell'intestazione e
  ricordato in `settings.json`. Il pannello è stato diviso in file più piccoli (`ClassicLayout`, `ImmersiveLayout`,
  `MediaHeader`, `TrackInfo`, `MediaProgress`); componenti condivisi con colori configurabili per stare sopra la foto.
- La copertina a tutto pannello esce dal padding (`x/y` negativi) e usa lo stesso raggio della superficie.
- *Clic sulla barra non funzionante con YouTube (Firefox):* il seek in realtà avveniva (segnale `Seeked` verificato con
  `dbus-monitor`), ma subito dopo Firefox ripubblica i metadati **senza durata** e Quickshell riporta come durata la
  posizione corrente: la barra saltava in fondo e il clic successivo calcolava il punto sbagliato. Ora `Media.length`
  ricorda la durata più lunga vista per lo stesso brano (lettore + titolo + url). Con Metrolist il problema non c'era.
- *Colore della superficie visibile oltre la copertina durante il rimbalzo (layout intero):* la copertina stava nel
  contenuto, che ha misura fissa. Aggiunto `backdrop` a `ExpandingPill` (sfondo che segue la superficie) e spostata lì
  la copertina col velo (`ImmersiveBackdrop`). Verificato fotogramma per fotogramma in apertura e chiusura.

## Fase 5 — Quick settings, Wi-Fi e Bluetooth (2026-12-13)

**Fatto**
- Quick settings che si espandono dalla pill di stato, con pagine Wi-Fi, Bluetooth e Suono (freccia ← per tornare).
- Riquadri Wi-Fi, Bluetooth, Non disturbare, Luce notturna; profilo energetico come gruppo di pulsanti connessi;
  slider volume e luminosità; intestazione con foto profilo (iniziale se manca `~/.face`), nome e batteria.
- Wi-Fi: elenco reti, password in linea, errori, disconnetti/dimentica, scansione solo a pagina aperta.
- Bluetooth: ricerca automatica a pagina aperta, associa → fidato → collega, batteria dei dispositivi, dimentica.
- Pill di stato: nuove icone rete e Bluetooth; ogni icona apre la sua pagina.
- `SUPER+A/W/B` in `shell.lua`; IPC `network`, `bluetooth`, `nightlight`, `dnd`.
- Nuovi componenti: `QuickTile`, `M3Switch`, `ListRow`, `TextButton`, `StyledTextField`, `UserAvatar`.
  `PanelHeader` ha ora freccia indietro ed elementi a destra; `StateLayer` copia gli angoli diversi del genitore.

**Problemi e soluzioni**
- *`bluetooth.service` spento e disabilitato* (scoperto quando `bluetoothctl` si è bloccato in attesa del demone):
  serve `sudo`, comando nel resoconto. La pagina Bluetooth lo spiega invece di restare vuota.
- *Fuso orario di sistema non impostato* (`/etc/localtime` → `Area/Location`): avviso di Qt nel log, segnalato.
- *Errore all'avvio:* nell'interruttore avevo messo un `Behavior` su una proprietà `readonly` ("size is a read-only
  property"): la shell non partiva. Corretto animando direttamente `width`. **Per qualche secondo la barra è sparita.**
- *Cattura dello schermo:* il monitor è scalato 1.2, quindi le coordinate di `grim` sono logiche (1600×900).

**Concetti nuovi:** `Instantiator`, `Binding`, `ListView`, `Grid`, `TextInput`, angoli diversi per lato
(`topLeftRadius`…), operatore `??` sulle proprietà del genitore.
- *Richiesta utente:* pulsante ↻ per riavviare la ricerca Bluetooth quando si ferma (compare al posto dei puntini).
- *Richiesta utente:* indicatore di batteria dei dispositivi Bluetooth (icona + %) nella riga e nel riquadro.
  Non verificato con un dispositivo a batteria (l'unico collegato, un Echo Dot, è alimentato a rete).
- *Dispositivo Bluetooth che si disconnetteva subito:* il registro di `bluetoothd` diceva "Authentication attempt without
  agent" → "Access denied"; l'Echo Dot risultava fidato ma non associato. Quickshell non registra un agente BlueZ:
  ora la shell tiene `bluetoothctl` come agente e risponde "sì" solo nei 60 s dopo un'associazione chiesta
  dall'utente. I dispositivi memorizzati vengono anche segnati come fidati alla connessione.
- *Richiesta utente:* sezioni "memorizzate / disponibili" nel Wi-Fi; nel Bluetooth "associati" → "memorizzati".
- Avviso "discovery already in progress" dopo un ricaricamento: si cambia la ricerca solo se serve.

## Tra Fase 5 e 6 — Angolo dei temi e sfondi (2026-12-13, richiesta dell'utente)

**Fatto**
- La pill del personaggio diventa l'"angolo dei temi": pannello con griglia dei personaggi e griglia degli sfondi
  di `~/Pictures/Wallpapers`, più il pulsante "Sfondo del personaggio" (`assets/characters/<id>/wallpaper.*`).
- Servizio `Wallpaper` con hyprpaper; scelta salvata e riapplicata all'avvio; notifica se il personaggio non ha uno sfondo.
- `SUPER + .` (era previsto per la Fase 9 come "cambia personaggio"). Rotellina sulla pill = cambia personaggio.

**Problemi e soluzioni**
- *La cartella è `~/Pictures/Wallpapers`* (W maiuscola), non `wallpapers`.
- *hyprpaper ignorava il cambio:* `hyprctl hyprpaper wallpaper ",file,cover"` (monitor vuoto) risponde ok ma non fa
  nulla in hyprpaper 0.8.5; si indica ogni monitor per nome. Scoperto perché l'utente aveva già scelto uno sfondo
  dal pannello e `listactive` mostrava ancora quello vecchio.
- Notifica verificata con `makoctl list`.
- `hyprpaper.conf` non è stato toccato (regola: in `~/.config/hypr/` solo `shell.lua`).

## Fase 6 — Notifiche (2026-12-13)

**Fatto**
- La shell è il server delle notifiche (`NotificationService`): cronologia, toast, gruppi per app, non lette.
- Toast in alto a destra: azioni, risposta in linea, chiusura con ✕ o swipe, durata per urgenza (critiche fisse),
  pausa al passaggio del mouse, entrata/uscita animate e "risalita" degli altri.
- Centro notifiche dalla nuova campanella (`SUPER+N`): Non disturbare, cancella tutto/per gruppo, "Mostra altre".
- Non disturbare ora ha effetto (anche dal riquadro dei quick settings).

**Problemi e soluzioni**
- *mako occupava il nome D-Bus:* è attivato da D-Bus (non dal login) ed era già partito. Il server di Quickshell
  avvisa nel log e ritenta da solo quando il nome si libera.
- *Repeater su array:* ricreerebbe tutti i toast a ogni arrivo (timer e animazioni da capo) → `ScriptModel`.
- *Testo doppio* "Nessuna notifica" (sottotitolo + stato vuoto): tolto il sottotitolo quando la cronologia è vuota.
- *Notifiche cancellate da sole dopo pochi secondi* (anche le critiche) e "Cannot close destroyed notification" nel log:
  succedeva solo nell'istanza ricaricata più volte mentre mako teneva il nome, poi registrata in ritardo quando mako
  si è fermato. Dopo un riavvio pulito, e anche dopo un ricaricamento, il comportamento è corretto (verificato
  secondo per secondo con un IPC di debug, poi rimosso). All'avvio normale la shell prende subito il nome.
- *Gruppi vuoti nel centro:* `ScriptModel.values` accetta solo array JS; una `list<Notification>` lo lasciava vuoto.
- *Icona a scacchi:* `notify-send -i nome` mette l'icona anche nel campo `image` come `image://icon/nome`; ora è
  trattata come icona dell'app e verificata con `Quickshell.iconPath(nome, true)` ("" se manca → campanella).
- mako disattivato con `systemctl --user mask --now mako.service` (con il permesso dell'utente).

## Fase 7 — Launcher (2026-12-13)

**Fatto**
- Launcher che si espande dalla nuova lente al centro della barra (`SUPER+Spazio`, chiesto anche dall'utente).
- App: ricerca fuzzy, icone, più usate in alto (contatore in settings.json), tutto da tastiera.
- `=` calcolatrice (qalc, con debounce), `:` emoji (griglia), `;` cronologia appunti (cliphist, `SUPER+SHIFT+V`).
- `StyledTextField`: icona e inoltro dei tasti di navigazione.
- Autostart di `wl-paste --watch cliphist store` in shell.lua.

**Problemi e soluzioni**
- *Nessun elenco di emoji sul sistema* (e niente download): generato da font Noto + `unicodedata`.
- *":cat" trovava "identification card":* ora ogni parola deve iniziare una parola del nome.
- *Selezione che saltava sotto il mouse all'apertura:* la riga diventa corrente solo se il mouse si muove.
- *qalc in italiano:* "15% of 80" non funziona; esempi del suggerimento aggiornati.
- *Test sovrapposti all'utente:* mentre provavo via IPC l'utente stava già usando il launcher (ricerche ":hou", "fir",
  Telegram avviato) → le prove sono state interrotte; le sue ricerche hanno confermato app, icone ed emoji.

## Tra Fase 7 e 8 — Foto profilo (2026-12-13, richiesta dell'utente)

- Clic sulla foto nell'intestazione dei quick settings → pagina "Foto profilo" con le immagini di `~/Pictures/Propics`.
- Scelta = ritaglio quadrato centrato 512×512 con `magick` e salvataggio atomico in `~/.face` (percorsi passati come
  argomenti a `sh -c`, mai incollati nel comando). "Rimuovi foto" cancella `~/.face`.
- `FileView` non si accorge di un file creato dopo l'avvio: dopo il ritaglio lo si ricarica a mano.
- IPC `user setAvatar/removeAvatar/get`.
- Osservato: dopo un ricaricamento della config `qs ipc` risponde "Not ready" per qualche secondo, e compare
  "Cannot close destroyed notification" (notifiche tenute fra un ricaricamento e l'altro). Solo in sviluppo.

## Fase 8 — Sessione e blocco schermo (2026-12-13)

**Fatto**
- Menu sessione `SUPER+Esc` (anche ⏻ nei quick settings): saluto con foto e tempo di accensione, 6 pulsanti
  espressivi, lettere scorciatoia, conferma per riavvia/spegni/esci.
- Blocco `SUPER+L`: WlSessionLock su tutti i monitor, PAM, sfondo sfocato, orologio, foto e nome, personaggio,
  errore animato (scossa + chip), dissolvenza allo sblocco, stato che sopravvive ai ricaricamenti.
- Sospensione/ibernazione: prima blocco confermato dal compositor, poi systemctl.
- hypridle: blocco a 5 min, schermo spento a 5,5, sospensione a 15 solo a batteria, blocco prima di sospendere.
- `misc.allow_session_lock_restore` in shell.lua: se la shell muore a schermo bloccato si può recuperare.

**Problemi e soluzioni**
- *Moduli nuovi (`qs.modules.lock/session`) "non installati" dopo il ricaricamento:* serve riavviare qs.
- *PAM e faillock:* `/etc/pam.d/login` blocca l'account dopo 3 errori → config PAM propria con solo pam_unix.
- *Verifica:* il test automatico (bloccare e inviare una password via IPC) è stato negato dal controllo dei
  permessi. La grafica è stata verificata in una finestra di anteprima temporanea (`LockContent` separato apposta);
  lo sblocco con la password vera lo verifica l'utente, con la procedura d'emergenza documentata in blocco.md.

**Ritocchi dopo la prova dell'utente**
- *SUPER+L sospendeva ma il PC si risvegliava dopo 3 s* (risveglio da IRQ 9 ACPI, `last_hw_sleep` 0): la sospensione
  partiva mentre i tasti erano ancora premuti e il loro rilascio svegliava il portatile (s2idle). Attesa di 1,5 s.
- *Audio dal PC con l'Echo collegato:* l'Echo era collegato come sorgente (profilo "audio-gateway"), quindi non era
  un'uscita. `bluetoothctl connect MAC <UUID Audio Sink>` falliva ("Stream End Point in Use") finché non lo si
  scollegava prima. Ora: sezione Uscita sempre visibile, con i dispositivi "al contrario" e un clic per ricollegarli
  come altoparlante; il pannello Bluetooth collega i dispositivi audio già con quel profilo.

## Fase 9 — Menu della shell e personalizzazione (2026-12-13)

**Fatto**
- Menu della shell `SUPER+,` (e ⚙ nei quick settings): finestra flottante con 7 sezioni (Account, Aspetto,
  Personaggio, Barra, Notifiche, Animazioni, Info), tutto salvato e applicato al volo.
- Foto profilo: selettore interno di `~/Pictures`, ritaglio con trascinamento e zoom, backup in `~/.face.bak`,
  forma del ritaglio (cerchio, quadrato, forme M3) applicata ovunque.
- Anteprima della palette nella griglia dei personaggi (angolo dei temi e menu).
- Sfondo disegnato dalla shell con dissolvenza; hyprpaper non più necessario.
- Elementi della barra attivabili/disattivabili, altezza delle pill, durata dei toast.

**Problemi e soluzioni**
- *Selettore file di sistema:* il portale risponde solo al chiamante e annulla se esce; `gdbus call` esce subito,
  `FileDialog` di Qt non apriva nulla, mancano i binding D-Bus di Python → alternativa interna (prevista dalla
  specifica). Il primo script lasciava processi in attesa: fermati.
- *Lo sfondo della shell era coperto da hyprpaper* (stesso livello) → livello Bottom.
- *Sfondo vuoto dopo un ricaricamento:* `Settings.loaded` scatta prima che i valori siano letti → `current`
  calcolato dalle impostazioni.
- *Sezione Animazioni vuota:* proprietà `right` (riservata) → `atEnd`.
- **Non fatto:** posizione della barra (solo in alto). L'espansione dei pannelli presuppone la barra in alto;
  portarla in basso richiede di generalizzare `ExpandingPill` e `BarWindow`. Rimandato alla Fase 10 o dopo.

## Fase 10 — Rifinitura (2026-12-13)

**Prestazioni** (dettagli in ARCHITETTURA.md)
- CPU a riposo 25 % → 0 %: trovato per esclusione (spegnendo un elemento della barra alla volta). Colpevoli:
  "respiro" infinito della batteria (stato "carica in attesa" col limite di carica all'80 %) e titolo che scorreva
  all'infinito anche in pausa. Lo schermo a 144 Hz moltiplica il costo di ogni animazione.
- Memoria 1,6 → 0,45 GB: la shell usava il driver EGL NVIDIA; ora Mesa (Intel), come Hyprland.
- Barra a striscia a riposo, sfondo alla misura dello schermo, impostazioni con LazyLoader.
- Provato e scartato: togliere la maschera di input (nessun effetto).

**Revisione**
- Opacità e "rimpicciolimento alla pressione" portati in token del tema (`Theme.opacity.*`, `Theme.pressedScale`,
  `Theme.borderWidth`).
- `ShellIpc.qml` (297 righe) diviso in `IpcSystem`, `IpcHardware`, `IpcContent`.
- Contrasto: tutte le coppie testo/sfondo delle 6 palette ≥ 6,1:1 (AA richiede 4,5).
- Impostazioni: ↑ ↓ cambiano sezione. KEYBINDS e README riscritti per lo stato finale.

**Incidente**
- Durante le misure hypridle ha bloccato la sessione per inattività e io ho riavviato la shell: Hyprland ha mostrato
  per qualche secondo lo schermo rosso. Ripreso il blocco con `qs ipc call lock lock`. Ora la shell lo fa da sola
  all'avvio, e prima di riavviare si controlla `hyprctl locked`.

**Rimasto fuori** (vedi resoconto): barra in basso, selettore file di sistema (serve python-gobject),
navigazione con Tab dentro i quick settings.

## Dopo la Fase 10 — Prestazioni e barra (2026-12-13)

- **Pagina Prestazioni** nei quick settings (riquadro largo sotto la griglia): CPU con storico, memoria, swap,
  temperatura, processi ordinabili, chiusura con conferma. Dati letti solo a pannello aperto.
- **Barra che "si ricaricava"** all'apertura di un pannello: dalla Fase 10 la finestra della barra cambia altezza, e
  Hyprland animava il cambio di misura del layer (animazione `layers`). Risolto con una regola in `shell.lua`
  (`hl.layer_rule`, `no_anim` per `quickshell:bar`), senza toccare `hyprland.lua`.
- Nota sulle misure: la CPU della shell sale mentre si usa il PC (workspace, mouse sulle pill). Le misure "a riposo"
  vanno fatte controllando che il cursore sia fermo (`hyprctl cursorpos`).
- **Musica e pannelli laterali:** l'angolo dei temi (~780 punti) e i quick settings arrivano al centro e coprivano la
  pill della musica. Scelta dell'utente fra 5 opzioni: la pill svanisce finché un pannello laterale è aperto.
- **OSD** ridisegnato come lo slider dei quick settings, in verticale.
- **Giro della UI** (`docs/GIRO.md`): 22 schermate. Il giro ha fatto trovare cinque difetti, corretti:
  - lente del launcher sotto l'angolo dei temi;
  - pill della musica spinta sopra quelle di destra dal launcher;
  - storico della CPU azzerato passando alla pagina Prestazioni;
  - campanella con "1" ma centro notifiche vuoto (notifica ritirata dall'app);
  - versione di Quickshell con testo in più.

  Inoltre la memoria dei processi ora è quella propria (statm) e non la RSS: il font delle icone mappato centinaia
  di volte faceva risultare la shell a 1,3 GB, contro i ~460 MB reali.
- **Icone delle app nei workspace** (fino a 2 per workspace), al posto del pallino.
- **Lampo delle pill all'apertura/chiusura dei pannelli:** la finestra della barra a riposo era alta 56 punti =
  67,2 pixel a scala 1,2. Qt disegna a 2× e Hyprland riduce: con un'altezza non intera la riduzione cambiava
  leggermente i bordi di tutte le pill, che quindi "lampeggiavano" a ogni cambio d'altezza. Ora l'altezza a riposo
  è arrotondata (60 punti = 72 pixel). Verificato con 91 catture rapide durante tre aperture/chiusure: tutte identiche.
- **Il lampo restava** (un solo fotogramma, sfuggito alle catture a ~30 al secondo). Misurato che la finestra
  bassa a riposo non faceva risparmiare nulla (220 tick contro 221 su cinque aperture, 0 a riposo in entrambi i
  casi): la finestra della barra ora è sempre a tutto schermo e non cambia mai altezza.
- **Agente polkit** nella shell (prima non ce n'era nessuno: le richieste di password fallivano in silenzio) e
  **ora automatica / fuso orario** nelle impostazioni. Trappola: `synchronized` è una parola riservata di QML (la
  configurazione non si carica).
- **Screenshot e registrazione** con un selettore nostro (regione/finestra/schermo), notifica con anteprima e azioni.
- **Tema dallo sfondo** (matugen sull'immagine). Trappola bash: un apostrofo dentro `${1:?messaggio}` apre una stringa e rompe tutto lo script.
- **Panoramica dei workspace** (SUPER+Tab). Trappola: `hl.dsp.window.move` porta con sé la vista se non si passa `follow = false`.
- **Toast che rubavano la tastiera:** la finestra dei toast aveva `keyboardFocus: OnDemand` e Hyprland le dava il focus a ogni notifica. Ora `None`, ed `Exclusive` solo durante una risposta in linea.
- **Pomodoro** nel calendario, con notifica a fine fase. Trappola: dei backtick nel commento di testa di un singleton lo rendono invisibile ("Pomodoro is not defined").
- **Orologio in ritardo dopo il risveglio:** i timer di Qt (anche SystemClock) contano un tempo fermo durante la sospensione. Nuovo servizio `Clock` che si riallinea al segnale `PrepareForSleep(false)` di logind.
- **Barra della musica all'inizio alla prima pausa:** alla pausa si rileggeva la posizione dal lettore, ma il primo valore può essere 0. Ora si tiene quella interpolata e si ricontrolla dopo `Motion.mediaPauseCheckDelay`, ignorando uno 0 sospetto.
- **Pill del workspace speciale**: compare solo se lo scratchpad ha finestre. Stato aperto/chiuso dall'evento `activespecial` (Quickshell non lo espone come proprietà).
- **Schermata di accesso SDDM** nello stile del blocco schermo (`sddm/`). SDDM non legge la home: lo script `sync-sddm-theme.sh` copia colori/immagini nel tema e la shell lo rilancia a ogni cambio (`SddmSync`). Trappola: un file `Palette.qml` viene oscurato dal tipo `Palette` di QtQuick (colori tutti `undefined`): rinominato `Colors.qml`.
- **Meteo** (Open-Meteo, senza chiave): pill a destra dei workspace tinta col colore della condizione, località cercata a mano. Nuova proprietà `surfaceColor` di ExpandingPill.
- **Testi delle canzoni** (LRCLIB): sincronizzati, riga corrente al centro, clic per saltare. Test con un VLC muto non servito: l'utente stava già ascoltando musica.
- **Pill della musica tinta dalla copertina** (ColorQuantizer, copertine web scaricate in cache). Icona dei testi: virgolette.
- **Indicatore privacy del microfono.** Trappola: `isSink` vero anche per gli stream in uscita (Metrolist risultava "registrare"): si usa il tipo `AudioInStream`.
- **Volumi delle app vuoti:** `appStreams` filtrava con `!isSink`, che esclude proprio gli stream in uscita: ora `type === AudioOutStream`.
- **Colore della copertina nel layout intero** (barra e play). Test con VLC muto e copertina generata; attenzione: in ffmpeg `-t` va dopo tutti gli `-i` (anullsrc è infinito) e la copertina va copiata (`-c:v copy`), altrimenti diventa un video da centinaia di MB.
- **Raccolta screenshot nel launcher** (`@`): copia, apri, trascina, cestino.
- **Widget del desktop** nei workspace vuoti (orologio, meteo, musica), trascinabili; le pill lasciano la barra (`ExpandingPill.tucked`). Trappola: posizionati a finestra ancora 0×0 finivano tutti in alto a sinistra.
- Impostazioni → Barra: interruttori dei widget del desktop e ripristino delle posizioni. Per vedere sezioni lunghe: `hl.dsp.window.resize({ x, y, exact = true, window = "address:…" })` sulla finestra delle impostazioni (il layer non scorre da IPC).
- **Widget del desktop che non ricomparivano:** la finestra si mostrava solo se un widget era `visible`, ma in una finestra nascosta i figli lo sono sempre: dopo la prima scomparsa non tornava più. Ora `present` (shown o ancora in dissolvenza).
- **Orologio "Pixel"** del desktop (ore sopra i minuti, Roboto Flex wght 900 / wdth 120, colori *fixed* del tema) con stili, dimensione, colori e font in **Impostazioni → Desktop** (nuova sezione; i vecchi interruttori lasciano la sezione Barra). Musica del desktop: barra di avanzamento e riga del testo (`Lyrics.users`). Trappola: `component X:` inline non è un tipo per Quickshell.
- Test con settings.json: ricopiare un backup che non ha le chiavi nuove NON le azzera (l'adapter tiene l'ultimo valore): rimettere i predefiniti esplicitamente.
- Binding loop su `shown` quando una finestra compare su un workspace vuoto (leggere le toplevel nel binding le aggiorna): `DesktopWidget.wanted` (binding) → `shown` un istante dopo (Timer 0).
- **Widget del desktop ridimensionabili a scatti** (rotellina o angolo; scatti comuni a tutti), aggancio alla griglia; musica = stesso pannello della pill (barra "frugal": niente FrameAnimation né onda animata sul desktop); nuovo **santino** (immagine + forme della pfp, `components/ShapedImage`). Tolti barra/testo separati della versione precedente. Incidente di test: il workspace speciale aperto sul 9 è finito in uno screenshot (cancellato subito, mai committato).
- Ridimensionamento dalla maniglia che non funzionava: la traslazione del DragHandler era nelle coordinate della maniglia, che si sposta mentre il widget cresce (tornava a zero). Ora coordinate dello schermo (`centroid.scenePosition`). Aggancio della posizione con guide (`DesktopSnap.js`).
- Resize ancora rotto: fuori dalla maschera d'input Hyprland non manda i movimenti, e per ingrandire il puntatore deve uscire dal widget. Ora maschera a tutto schermo durante trascinamento/ridimensionamento.
- Clic sulla maniglia che apriva il pannello del widget (la TapHandler sotto riceveva la pressione): maniglia ora con MouseArea, che accetta la pressione e la ferma.
