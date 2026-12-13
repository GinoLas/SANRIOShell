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
- I keybind chiameranno `qs ipc call <target> <funzione>`: tutti gli `IpcHandler` sono in `modules/ShellIpc.qml`.
- **I dispatch verso Hyprland vanno scritti in Lua** (`hl.dsp.focus({ workspace = 3 })`): con la config Lua la sintassi classica (`workspace 3`) viene rifiutata.

## Scelte tecniche

| Scelta | Perché |
|---|---|
| Moduli nativi Quickshell (Pipewire, Networking, Bluetooth, UPower, Mpris…) invece di comandi esterni | Dati aggiornati per *eventi* (niente polling), niente parsing fragile di testo |
| `qs -p <cartella>` invece di `qs` semplice | Funziona uguale anche se un giorno esistessero altre config in `~/.config/quickshell/` |
| `//@ pragma UseQApplication` in `shell.qml` | Serve ai menu della system tray (Fase 2), che usano widget Qt "classici" |

| Barra = pill separate in una `PanelWindow` trasparente | Aspetto "galleggiante" Expressive; `Bar.qml` è separato da `BarWindow.qml` perché in Fase 3 il contenuto verrà spostato nella finestra più grande dei pannelli |
| Palette generate **prima** (file JSON) invece che calcolate in QML | matugen implementa l'algoritmo ufficiale Material (HCT); la shell legge solo file già pronti. Se un file manca, `PaletteGenerator` lo crea al volo |
| Due file per personaggio (`<id>.light.json`, `<id>.dark.json`) | Così "chiaro/scuro forzato" (Fase 9) è solo un cambio di percorso, nessuna rigenerazione |
| Animazioni a "molla" con curve Bézier con overshoot, non `SpringAnimation` | Durate fisse e prevedibili, sono i token ufficiali M3 Expressive, ed è facile ridurle ("Riduci animazioni") |
| Transizione dei colori con un `Behavior` per ogni ruolo in `Theme` | Ogni componente che usa `Theme.x` si anima gratis, senza codice dedicato |

## Tutto a eventi: chi avvisa chi

Nessun servizio interroga il sistema a intervalli (polling); ognuno si iscrive a una fonte che avvisa quando qualcosa cambia:

| Servizio | Fonte di eventi |
|---|---|
| `Workspaces` | socket eventi di Hyprland (modulo nativo) |
| `Audio` | Pipewire (modulo nativo) |
| `Battery`, `PowerProfile` | D-Bus di UPower / power-profiles-daemon (modulo nativo) |
| `Brightness` | `udevadm monitor` (processo sempre attivo, una riga per ogni cambio) |
| tray | D-Bus StatusNotifierItem (modulo nativo) |
| `Settings`, `Characters`, palette | inotify sui file (`FileView.watchChanges`) |

Conseguenza pratica: l'OSD compare per *qualunque* modifica, non solo per quelle fatte dalla shell.

## Il tema: dal colore seme allo schermo

```mermaid
flowchart LR
    CJ[config/characters.json] -->|seedColor| GP[scripts/generate-palettes.sh<br/>matugen]
    GP --> GJ[generated/id.light.json<br/>generated/id.dark.json]
    ST[config/settings.json<br/>character, colorMode] --> SE[Settings]
    SE --> CH[Characters]
    CJ --> CH
    CH -->|currentId, darkMode| PD[PaletteData<br/>FileView + JsonAdapter]
    GJ --> PD
    PD --> TH[Theme<br/>colori animati + token]
    TH --> UI[tutti i componenti]
```

Dettagli in `componenti/tema.md`.

## Espansione dalla barra (Fase 3)

**Scelta:** una sola `PanelWindow` per monitor, alta quanto lo schermo e trasparente, che contiene sia la barra sia i
pannelli; ogni pannello è la sua pill che cresce (`ExpandingPill`). È l'approccio suggerito nella specifica, verificato
valido con Quickshell 0.3.2 + Hyprland 0.57.

**Alternative valutate e scartate:**
| Alternativa | Perché no |
|---|---|
| Una `PopupWindow`/`PanelWindow` per pannello, ridimensionata durante l'animazione | ogni resize è un giro col compositor: animazione a scatti, e la pill non potrebbe "diventare" il pannello (sarebbero due superfici diverse) |
| Finestra del pannello già grande, separata dalla barra | si può animare, ma le pill della barra (in un'altra finestra) non possono spostarsi in sincronia né fondersi col pannello |
| Finestra a tutto schermo che cattura tutti i clic quando un pannello è aperto | blocca le app sotto senza motivo; `HyprlandFocusGrab` ottiene "clic fuori = chiudi" lasciando passare il clic |

```mermaid
flowchart TB
    subgraph BW[BarWindow — una per monitor, alta come lo schermo]
        direction TB
        B[Bar: Row sinistra · centro · destra]
        B --> EP[ExpandingPill<br/>progress 0→1]
        EP --> L[Loader → pannello]
    end
    GS[GlobalStates<br/>openPanel, panelScreen] -->|expanded| EP
    BW -. mask: Region sui tre gruppi .-> H[Hyprland: input]
    BW -. HyprlandFocusGrab .-> H
    IPC[qs ipc call panel toggle X] --> GS
```

Dettagli e "ricetta" per nuove pill: `componenti/espansione.md`.

## Pannelli con più pagine (Fase 5)

La pill di stato ha un solo pannello (`StatusPanel`) con più pagine: `quicksettings`, `wifi`, `bluetooth`, `audio`.
Non sono pannelli separati perché devono espandersi **dallo stesso punto** della barra e passare l'uno nell'altro
senza chiudersi: il nome della pagina è semplicemente il valore di `GlobalStates.openPanel`, quindi IPC e keybind
(`panel toggle wifi`) funzionano come per qualsiasi pannello. `StatusPill` si considera espansa se `openPanel` è una
delle sue pagine; `StatusPanel` carica la pagina con un `Loader` e anima l'altezza (le pagine hanno la stessa larghezza).

Servizi di sistema nuovi, tutti con moduli nativi (niente parsing di `nmcli`/`bluetoothctl`):
`NetworkService` (Quickshell.Networking → NetworkManager), `BluetoothService` (Quickshell.Bluetooth → BlueZ),
`NightLight` (processo `hyprsunset`), `User` (`getent` + `~/.face`).

## Sfondi (tra Fase 5 e 6)

Lo sfondo resta disegnato da **hyprpaper** (già in uso): la shell gli dice solo quale immagine mostrare
(`services/Wallpaper.qml`, via `hyprctl hyprpaper`). Alternativa scartata: disegnare lo sfondo in una finestra
Quickshell sul layer Background, che permetterebbe transizioni animate ma duplicherebbe hyprpaper (che l'utente avvia
da `hyprland.lua`, file che non tocchiamo). Si può riconsiderare nella Fase 10 (rifinitura).

## Notifiche (Fase 6)

`NotificationService` contiene il `NotificationServer` nativo e tutto lo stato (cronologia = notifiche "tracked",
toast = sottoinsieme in `popups`). Due viste lo leggono:
- **Toast**: una `PanelWindow` separata (layer Overlay, `exclusionMode: Normal` per stare sotto la barra, maschera
  di input sui soli toast) perché devono apparire anche quando nessun pannello della barra è aperto e sopra le finestre.
- **Centro notifiche**: un normale pannello che si espande dalla campanella (`ExpandingPill`).

Le liste usano `ScriptModel` (Quickshell): quando l'array cambia aggiorna solo gli elementi aggiunti/tolti, invece di
ricreare tutto (un `Repeater` su un array semplice ricreerebbe i toast, facendo ripartire timer e animazioni).

## Launcher (Fase 7)

Si espande dalla lente al centro della barra (stesso `ExpandingPill` di tutti i pannelli): coerenza prima di tutto.
La modalità dipende dal primo carattere del campo; ogni vista dei risultati espone la stessa piccola interfaccia
(`move(dx, dy)`, `activate()`, `remove()`), così `LauncherPanel` inoltra i tasti senza sapere quale vista c'è.
Il campo di testo non perde mai il focus: i tasti di spostamento vengono intercettati (`StyledTextField.navigation`).
I servizi che lanciano processi (`Calculator` → qalc, `Clipboard` → cliphist, `Emoji` → generatore) restano in `services/`.

## Sessione e blocco (Fase 8)

- **Menu sessione:** finestra a sé (layer Overlay, tastiera esclusiva) e non un pannello della barra: è un momento
  "di sistema", centrato, e deve stare sopra tutto. Stato in `GlobalStates.sessionMenuOpen`.
- **Blocco:** `WlSessionLock` (protocollo ext-session-lock) con una superficie per monitor; la grafica è in
  `LockContent` (un `Item` normale, così si può provare in una finestra qualsiasi senza bloccare la sessione).
  `LockService.locked` è in `PersistentProperties`: un ricaricamento non sblocca.
- **Sospensione sicura:** `Session` blocca e aspetta `WlSessionLock.secure` (il compositor conferma che il blocco è
  a schermo) prima di chiamare `systemctl suspend`, con un limite di 2 s.
- **Inattività:** hypridle (esterno) chiama la shell via IPC; `loginctl lock-session` passa da logind, così anche
  la sospensione dal coperchio blocca prima.

## Menu della shell e sfondo (Fase 9)

- **Impostazioni in una finestra vera** (`FloatingWindow`), non in un pannello della barra: è un posto dove si resta
  a lungo, con molte sezioni, e deve poter convivere con altre finestre. Flottante e centrata da una regola in
  `shell.lua`. Le sezioni sono file separati caricati da un `Loader` per nome (`<Id>Section.qml`).
- **Sfondo disegnato dalla shell** (`modules/background/`): permette la dissolvenza fra uno sfondo e l'altro e lo
  stesso sfondo nel blocco schermo, senza dipendere da hyprpaper. `Wallpaper.current` è *calcolato* dalle
  impostazioni (nessuno stato da "riapplicare" all'avvio).
- **Forme della foto profilo:** `UserAvatar` disegna il contenuto in una texture e lo ritaglia con una maschera
  (`MultiEffect`), così qualunque forma (anche quelle M3 Expressive) funziona allo stesso modo.

## Prestazioni (Fase 10)

Misure prima → dopo (musica in pausa, nessun pannello aperto, schermo a 144 Hz):
CPU **25 % → 0 %**, memoria **1,6 GB → 0,45 GB**.

- **Il costo è il fotogramma, non l'area:** a 144 Hz qualsiasi animazione continua costa ~20 % di CPU anche se
  muove pochi pixel (il tempo va soprattutto nei thread Wayland, non nel disegno). Quindi: nessuna animazione
  infinita a riposo. Batteria: tre "respiri" solo all'inizio della carica vera (prima respirava per sempre col
  limite di carica raggiunto). Titolo nella barra: una passata al cambio brano e poi solo col mouse sopra.
  Equalizzatore: scatti ogni 500 ms con un movimento di 150 ms.
- **Grafica integrata:** `//@ pragma Env __EGL_VENDOR_LIBRARY_FILENAMES=…50_mesa.json` in `shell.qml`. Senza, la
  libreria EGL caricava il driver NVIDIA (~1 GB di memoria e scheda dedicata sveglia), mentre Hyprland disegna con
  la Intel.
- **Barra sempre a tutto schermo:** per un periodo la finestra della barra era bassa a riposo, ma misurando non
  cambiava nulla (stessa CPU nelle animazioni: conta il numero di fotogrammi, non la loro area) e a ogni cambio
  d'altezza le pill lampeggiavano per un fotogramma. Tolto.
- **Caricamento pigro:** pannelli (`Loader` in `ExpandingPill`), impostazioni (`LazyLoader`), blocco schermo
  (superfici create solo a sessione bloccata).
- **Immagini:** sfondo decodificato alla misura dello schermo, sfondo del blocco a metà (tanto è sfocato).
- **Niente polling:** tutto a eventi (Pipewire, UPower, NetworkManager, BlueZ, Hyprland, udev per la luminosità);
  i timer rimasti sono a scatto singolo.

## Robustezza del blocco

All'avvio `LockService` chiede `hyprctl locked`: se la sessione è già bloccata (shell riavviata o andata in crash a
schermo bloccato) riprende subito il blocco, che grazie a `misc.allow_session_lock_restore` subentra al vecchio.
