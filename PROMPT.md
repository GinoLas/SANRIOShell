<!--
ISTRUZIONI PER TE (non fanno parte del prompt, Claude Code può ignorarle)

1. Crea la cartella e mettici questo file:
     mkdir -p ~/.config/quickshell && cp PROMPT-shell-sanrio.md ~/.config/quickshell/PROMPT.md
2. Avvia Claude Code da lì, in modalità auto (nessuna richiesta di conferma, ma con controlli di sicurezza automatici):
     cd ~/.config/quickshell && claude --permission-mode auto
3. Scrivi: "Leggi PROMPT.md e inizia dalla Fase 0."
4. Alla fine di ogni fase Claude Code si ferma e ti dice come provare. Se va bene scrivi "procedi", altrimenti descrivi cosa non va.
5. Le immagini dei personaggi le metti tu in ~/.config/quickshell/assets/characters/<id>/ (vedi Fase 1).
-->

# Progetto: shell desktop "Sanrio × Material 3 Expressive" per Hyprland, in Quickshell

Sei l'unico sviluppatore di questo progetto. Io sono l'utente: conosco il C, ma **non conosco QML né Quickshell** e non ho tempo di scrivere il codice. Voglio però **capire** quello che costruisci, attraverso la documentazione che produrrai. Scrivi documentazione e commenti **in italiano**; il codice (nomi di variabili, file, tipi) in inglese.

---

## 1. Contesto del sistema

- **Distribuzione:** Arch Linux, installazione pulita e recente.
- **Compositor:** Hyprland, versione recente, con configurazione in **Lua** (`~/.config/hypr/hyprland.lua`). Il vecchio formato `hyprland.conf` **non è più supportato**: non usarlo e non copiare esempi in quel formato.
- **Hardware:** portatile ASUS ROG con grafica ibrida Intel + NVIDIA RTX 4060. Sono installati `asusctl`, `rog-control-center`, `power-profiles-daemon`.
- **Servizi:** PipeWire + WirePlumber (audio), NetworkManager (rete), BlueZ (Bluetooth).
- **Shell:** Quickshell (comando `qs`), config in `~/.config/quickshell/`, che è anche la cartella di questo progetto.

**Regola fondamentale sulle versioni:** Quickshell e Hyprland cambiano spesso e la tua memoria potrebbe essere superata. Prima di usare un tipo o un'API:
1. controlla le versioni installate (`qs --version`, `hyprctl version`);
2. consulta la documentazione **della versione installata** (https://quickshell.org/docs/ e https://wiki.hypr.land/);
3. se un tipo o una proprietà non esiste, non inventarla: cerca l'alternativa nella documentazione.

---

## 2. Regole operative

### Autonomia
- Lavora in autonomia **all'interno di ogni fase**: non chiedermi conferme per leggere file, scrivere codice, lanciare comandi di verifica o fare commit.
- **Alla fine di ogni fase fermati** e scrivimi un resoconto (vedi §6). Non iniziare la fase successiva finché non scrivo "procedi".

### Dove puoi scrivere
- Liberamente in `~/.config/quickshell/`.
- In `~/.config/hypr/` **solo** così: crea un file separato `~/.config/hypr/shell.lua` con keybind e autostart della shell, e aggiungi a `hyprland.lua` **una sola riga** che lo include. Prima di toccare `hyprland.lua` fanne una copia `hyprland.lua.bak-<data>`.
- Altrove nella home solo se strettamente necessario (es. config di `hypridle`), sempre con backup del file originale.
- **Mai** fuori dalla home. **Mai** `rm -rf` su cartelle che non hai creato tu.

### Pacchetti e `sudo`
- **Non puoi usare `sudo`** (non posso digitare la password). Se manca un pacchetto, non cercare scorciatoie: aggiungilo a `docs/DIPENDENZE.md` e, a fine fase, dammi **un unico comando** da eseguire (`sudo pacman -S ...` e/o `yay -S ...`).
- Nella Fase 0 controlla in anticipo tutte le dipendenze di tutte le fasi, così le installo una volta sola.

### Git
- Il progetto è un repository git. **Un commit per ogni passo funzionante** e un tag a fine fase (`fase-0`, `fase-1`, …), così posso tornare indietro.
- `.gitignore` deve escludere: `assets/characters/**` (tranne un `README.md` e i placeholder generati), file generati dal tema, cache, log, qualsiasi credenziale.

### Verifica (obbligatoria prima di chiudere una fase)
1. Avvia la shell in background (`qs -p ~/.config/quickshell`, oppure riavviala se è già attiva) e **leggi il log**: zero errori e zero warning di binding/`TypeError`.
2. Apri i pannelli della fase tramite `qs ipc call ...` e fai **screenshot con `grim`**. Guardali e correggi ciò che non rispetta il design (§4).
3. Controlla che chiudendo tutto la shell resti stabile e che i keybind siano registrati (`hyprctl binds`).
4. Se qualcosa non è verificabile da te (es. tasti fisici di volume), dimmelo nel resoconto e spiegami come provarlo.

---

## 3. Architettura

Struttura delle cartelle (adattala solo se c'è un motivo, e documentalo):

```
~/.config/quickshell/
├── shell.qml                 # punto d'ingresso: istanzia solo i moduli
├── CLAUDE.md                 # convenzioni del progetto, da tenere aggiornato
├── PROMPT.md                 # questo file
├── config/
│   ├── characters.json       # definizione dei personaggi (vedi sotto)
│   └── settings.json         # impostazioni utente (scritto dalla shell)
├── generated/                # palette generate (ignorato da git)
├── assets/characters/<id>/   # immagini dei personaggi, fornite da me
├── scripts/                  # script shell di supporto (es. generazione palette)
├── common/                   # singleton: Theme, Settings, GlobalStates, Motion…
├── services/                 # singleton che parlano col sistema (audio, rete, mpris…)
├── components/               # componenti grafici riutilizzabili (pill, pulsanti, slider…)
├── modules/                  # parti della shell (bar, pannelli, launcher, lockscreen…)
└── docs/                     # documentazione didattica (vedi §5)
```

### Principi
- **Un componente per file**, file piccoli (indicativamente < 200 righe).
- **Separazione netta:** i `services/` espongono dati e azioni come proprietà/funzioni; i `modules/` e `components/` li mostrano. Nessun componente grafico lancia comandi di sistema direttamente.
- **Proprietà tipizzate** (`int`, `real`, `bool`, `color`, `string`…), `var` solo se inevitabile.
- **Segnali** per la comunicazione verso l'esterno (`signal clicked()`), non funzioni passate come proprietà.
- **Mai valori di design scritti a mano nei componenti:** colori, raggi, spaziature, durate e font vengono sempre dai singleton del tema.
- Preferisci i **moduli nativi di Quickshell** (Pipewire, UPower, Mpris, SystemTray, Notifications, Bluetooth, Hyprland, DesktopEntries…) a comandi esterni con parsing del testo. Usa `Process` solo dove non esiste un'alternativa nativa.
- **Stato globale** (quali pannelli sono aperti) in un singleton `GlobalStates`, con un `IpcHandler` per ogni pannello apribile da tastiera.
- **Multi-monitor:** la barra va su ogni schermo; pannelli e popup si aprono sul monitor con il focus.

### Sistema dei personaggi (il cuore del progetto)
- `config/characters.json` contiene un elenco di personaggi. Ogni voce ha almeno: `id`, `name`, `seedColor`, `darkMode` (bool), percorsi opzionali per `icon`, `wallpaper`, ed eventualmente un `font`.
- Crea tre personaggi di esempio con colori seme adatti: **My Melody** (rosa chiaro), **Cinnamoroll** (azzurro chiaro), **Kuromi** (viola scuro/nero, `darkMode: true`). Deve essere facile aggiungerne altri.
- **Non scaricare né generare immagini dei personaggi.** Le metto io in `assets/characters/<id>/`. Se un'immagine manca, mostra un **placeholder** originale: la forma M3 del personaggio riempita col suo `primary`, con l'iniziale del nome.
- La palette M3 di ogni personaggio è generata con **`matugen`** dal `seedColor` (output JSON in `generated/`). Uno script in `scripts/` rigenera tutte le palette.
- Il singleton `Theme` espone i **ruoli colore M3** (`primary`, `onPrimary`, `primaryContainer`, `onPrimaryContainer`, `secondary…`, `tertiary…`, `surface`, `surfaceContainerLowest…Highest`, `onSurface`, `onSurfaceVariant`, `outline`, `outlineVariant`, `error…`) letti dalla palette del personaggio attivo tramite `FileView` + `JsonAdapter`.
- Cambiare personaggio = cambiare una proprietà in `settings.json` → tutta la shell cambia colori **con una transizione animata**, senza riavvio.

### Foto profilo dell'utente
- Come su Windows o Android, l'utente può scegliere una **foto profilo** (avatar).
- Salvala nel percorso standard Linux **`~/.face`** (copia dell'immagine scelta, ritagliata quadrata), così potrà usarla anche una futura schermata di login. Non metterla nel repository.
- Un servizio/singleton `User` espone nome utente, nome visualizzato e percorso dell'avatar, e si aggiorna quando l'avatar cambia (osserva il file).
- Mostrala ritagliata in una **forma M3 Expressive** (cerchio, o una forma giocosa come "cookie" o fiore, selezionabile nelle impostazioni).
- Se non c'è un avatar, mostra un **placeholder** con l'iniziale del nome su sfondo `primaryContainer`.
- Dove appare: **lockscreen** (grande, sopra il campo password, con il nome), **menu sessione** (in alto, "Ciao, <nome>!"), **intestazione dei quick settings** (piccola, cliccabile per aprire le impostazioni dell'account), **menu della shell** (sezione Account, dove si cambia).

---

## 4. Linee guida di design: Material 3 Expressive

Consulta https://m3.material.io/ per i dettagli. In sintesi:

- **Colore:** solo ruoli M3 dal `Theme`. Le superfici "più in alto" usano `surfaceContainer` più alti, non ombre pesanti. Contrasto del testo sempre leggibile.
- **Forma:** raggi generosi da una scala di token (es. `small/medium/large/extraLarge/full`) definita in `Theme`. Usa il **contrasto di forma** tipico di Expressive: angoli asimmetrici nei gruppi di pulsanti (`topLeftRadius` ecc.), **morphing del raggio** tra stati (riposo → premuto → selezionato). Per forme speciali (es. "cookie", fiore) usa `QtQuick.Shapes`, con parsimonia.
- **Movimento:** animazioni **a molla** con leggero rimbalzo. Crea un singleton `Motion` con pochi preset riutilizzabili (es. `spatialFast`, `spatialDefault`, `spatialSlow`, `effects`), usati da tutta la shell. Colori e opacità senza rimbalzo; posizioni e dimensioni con molla. Rispetta l'impostazione **"Riduci animazioni"** (Fase 9): se attiva, durate brevissime e niente rimbalzo.
- **Tipografia:** **Roboto Flex** (variabile) come font principale, con una scala tipografica in `Theme` (display/headline/title/body/label). Icone con il font **Material Symbols Rounded** (variabile; usa l'asse di riempimento per gli stati attivi). Se un personaggio definisce un font, si applica ai titoli.
- **Atmosfera: giocosa e simpatica.** Come le versioni recenti di Android e come prevede Material 3 Expressive, la shell deve avere personalità e far sorridere: colori pastello vivaci, forme morbide e varie, movimento elastico, piccoli dettagli di "delight" (es. un pulsante che rimbalza leggermente quando lo premi, un'icona che si anima quando cambia stato, una forma che pulsa piano durante un caricamento, un messaggio simpatico negli stati vuoti come "Nessuna notifica, goditi la calma ✨"). Il tono Sanrio si sposa con questo: tenero, allegro, mai serioso. Il divertimento però non deve mai sacrificare la leggibilità o la velocità d'uso: ordinato prima, giocoso subito dopo.

### L'animazione "espansione dalla barra" (requisito chiave)
Ogni volta che qualcosa si apre da un elemento della barra (pill della musica, volume, orologio, quick settings…), deve **espandersi a partire dall'elemento stesso**, come le transizioni container-transform di Android: l'elemento cresce in larghezza e in altezza fino a diventare il pannello, con morphing del raggio e il contenuto che appare in dissolvenza a metà animazione. Alla chiusura il pannello si ritrae nella pill.

Mentre un elemento si allarga, **gli altri elementi della barra si spostano fluidamente** a destra o a sinistra per fargli spazio, con la stessa molla.

Suggerimento tecnico (verifica che sia valido nella versione installata): una superficie Wayland non si ridimensiona in modo fluido. Un approccio solido è una `PanelWindow` in alto, a tutta larghezza, **più alta della barra e trasparente**, con:
- `exclusiveZone` pari alla sola altezza della barra (le finestre non finiscono sotto);
- una **maschera di input** (`mask` + `Region`) che copre solo gli elementi visibili, così i clic sulle zone trasparenti arrivano alle finestre sotto;
- tutti i pannelli disegnati **dentro** questa finestra, che quindi possono animarsi liberamente.

Valuta tu se esiste un approccio migliore e documenta la scelta in `docs/ARCHITETTURA.md`.

---

## 5. Documentazione didattica (requisito, non optional)

Lo scopo è che io impari leggendo. Mantieni aggiornati, in italiano:

- **`docs/README.md`:** panoramica, come si avvia, mappa delle cartelle, indice dei documenti.
- **`docs/ARCHITETTURA.md`:** come sono collegati i pezzi (con uno schema testuale o Mermaid), scelte tecniche e perché.
- **`docs/CONCETTI-QML.md`:** glossario che cresce fase dopo fase. Per ogni concetto nuovo (binding, segnali, singleton, `Variants`, `Behavior`, `Loader`, maschere di input…) una spiegazione breve per chi conosce il C, un esempio minimo e il link alla documentazione ufficiale.
- **`docs/componenti/<nome>.md`:** uno per modulo: cosa fa, da quali file è composto, da quali servizi prende i dati, come personalizzarlo.
- **`docs/KEYBINDS.md`:** tabella di tutte le scorciatoie.
- **`docs/DIPENDENZE.md`:** pacchetti necessari e a cosa servono.
- **`docs/DIARIO.md`:** per ogni fase, cosa è stato fatto, i problemi incontrati e come sono stati risolti, i concetti nuovi introdotti.
- **Commenti nel codice:** in testa a ogni file, 2–4 righe su cosa fa il file. Nel corpo, commenta solo ciò che non è ovvio (il *perché*, non il *cosa*).
- **`CLAUDE.md`:** convenzioni e architettura in forma sintetica, per le sessioni future di Claude Code. Aggiornalo quando cambia qualcosa di strutturale.

---

## 6. Formato del resoconto di fine fase

Quando chiudi una fase, scrivimi:
1. **Cosa è stato fatto** (elenco breve).
2. **Come provarlo:** keybind da premere, cosa dovrei vedere, cosa provare a cliccare.
3. **Comando da eseguire**, se servono pacchetti o azioni con `sudo`.
4. **Limiti noti** e cose che non sei riuscito a verificare.
5. **Cosa leggere** nella documentazione per capire questa fase.
6. Screenshot salvati (percorso in `docs/screenshot/`).

---

## 7. Keybind (proposta)

Prima di assegnarli controlla `hyprctl binds` per evitare conflitti; se un tasto è occupato, proponi un'alternativa e documentala.

| Azione | Tasti |
|---|---|
| Launcher | `SUPER + Spazio` |
| Quick settings | `SUPER + A` |
| Centro notifiche | `SUPER + N` |
| Pill musica (espandi/riduci) | `SUPER + M` |
| Pannello rete Wi-Fi | `SUPER + W` |
| Pannello Bluetooth | `SUPER + B` |
| Menu della shell (impostazioni) | `SUPER + ,` |
| Cambia personaggio (popup) | `SUPER + .` |
| Menu sessione (spegni/esci…) | `SUPER + Esc` |
| Blocca schermo | `SUPER + L` |
| Cronologia appunti (nel launcher) | `SUPER + V` |
| Chiudi il pannello aperto | `Esc` |
| Volume, luminosità, play/pausa | tasti multimediali `XF86…` del portatile |

---

## 8. Fasi di sviluppo

Ogni fase deve lasciare la shell **utilizzabile e stabile**. Complessità crescente.

### Fase 0: preparazione
- Verifica versioni (Quickshell, Hyprland, Qt) e annota in `docs/DIPENDENZE.md`.
- Controlla **tutte** le dipendenze del progetto: `quickshell`, `matugen`, `brightnessctl`, `wl-clipboard`, `cliphist`, `hyprsunset`, `grim`, `libqalculate` (calcolatrice), font Roboto Flex e Material Symbols Rounded, `bluez`/`bluez-utils`, `networkmanager`, `power-profiles-daemon`, `asusctl`, e qualunque altra cosa ti serva. Cerca i nomi esatti dei pacchetti (repo ufficiali o AUR).
- `git init`, `.gitignore`, struttura delle cartelle, `CLAUDE.md`, scheletro di `docs/`.
- Configura `qmlls` (file `.qmlls.ini`) per l'autocompletamento in VS Code, seguendo la documentazione di Quickshell.
- Backup di `hyprland.lua`, creazione di `shell.lua` incluso da `hyprland.lua` con l'autostart della shell.
- Se esiste un vecchio autostart di waybar, mako o hyprpaper, **non rimuoverlo**: segnalamelo.
- ✅ **Traguardo:** `qs` parte senza errori con una shell vuota; ho un unico comando per installare tutto ciò che manca.

### Fase 1: tema, personaggi e barra di base
- Singleton `Theme`, `Motion`, `Settings`, `GlobalStates`.
- `characters.json` con i tre personaggi, script `matugen`, palette generate, placeholder per le immagini mancanti, `assets/characters/README.md` che mi spiega che file mettere e con che nomi.
- Barra in alto su ogni monitor, composta da **pill** separate (componente riutilizzabile): a sinistra **icona del personaggio** e **workspace** di Hyprland (cliccabili, scroll per cambiare, quello attivo evidenziato con morphing di forma); al centro spazio per la musica (vuoto per ora); a destra **ora e data**.
- Clic sull'icona del personaggio = passa al successivo (il popup arriva in Fase 9), con transizione animata dei colori.
- ✅ **Traguardo:** barra funzionante e a tema; cambiando personaggio tutto cambia colore in modo fluido.

### Fase 2: indicatori di sistema e OSD
- Servizi `Audio` (Pipewire), `Brightness` (`brightnessctl` o sysfs), `Battery` (UPower), `PowerProfile` (power-profiles-daemon/asusctl).
- Nella barra: icone di **volume**, **luminosità**, **batteria** (percentuale, stato di carica), **system tray** (`SystemTray`, con menu delle app).
- **OSD** per volume e luminosità: compare quando cambiano (anche dai tasti fisici), in stile Android, e sparisce dopo poco. Collega i tasti `XF86Audio*` e `XF86MonBrightness*` in `shell.lua`.
- Scroll del mouse sulle icone volume/luminosità per regolarle.
- ✅ **Traguardo:** i tasti del portatile mostrano l'OSD; la tray funziona.

### Fase 3: sistema di espansione e primi pannelli
- Implementa l'**architettura dell'espansione dalla barra** (§4) come meccanismo generico e riutilizzabile, documentato bene.
- Primi pannelli che lo usano:
  - **Volume e luminosità:** clic sull'icona → pannello con slider M3 (dispositivo di uscita selezionabile, mute, volume per app se fattibile).
  - **Calendario:** clic sull'ora → calendario mensile navigabile.
- Gli altri elementi della barra si spostano fluidamente quando un pannello si apre.
- Chiusura con `Esc`, clic fuori dal pannello o nuovo clic sulla pill.
- ✅ **Traguardo:** l'animazione container-transform è fluida e convincente. **Questa è la fase più importante per l'aspetto: curala.**

### Fase 4: pill della musica
- Servizio `Media` (Mpris): player attivo, cambio player con lo scroll, gestione dei player che compaiono e spariscono.
- Pill al centro della barra: copertina in piccolo, titolo/artista che scorre se troppo lungo; nascosta se non c'è musica.
- Clic o `SUPER + M` → si espande nel **pannello multimediale**: copertina grande, titolo, artista, album, barra di avanzamento trascinabile, controlli (precedente, play/pausa, successivo) con pulsanti M3 Expressive (morphing di forma da cerchio a quadrato arrotondato su play/pausa).
- ✅ **Traguardo:** l'espansione della pill è l'animazione "fiore all'occhiello" della shell.

### Fase 5: quick settings, Wi-Fi e Bluetooth
- **Quick settings** (`SUPER + A`), che si espande dall'area di stato a destra: intestazione con **avatar e nome utente** (vedi §3, per ora con il placeholder se non c'è `~/.face`), riquadri M3 per Wi-Fi, Bluetooth, Non disturbare, luce notturna (`hyprsunset`), profilo energetico (Silent/Balanced/Performance), slider volume e luminosità, batteria, pulsante per il menu sessione.
- **Pannello Wi-Fi** (`SUPER + W`, o dal riquadro): elenco reti, intensità segnale, connessione con richiesta password, disconnessione. Usa il modulo nativo di Quickshell se esiste nella versione installata, altrimenti `nmcli`.
- **Pannello Bluetooth** (`SUPER + B`): accensione/spegnimento, dispositivi associati, ricerca, associazione, connessione, batteria dei dispositivi se disponibile.
- ✅ **Traguardo:** posso connettermi a una rete e a delle cuffie senza aprire il terminale.

### Fase 6: notifiche
- La shell diventa il **server delle notifiche** (`NotificationServer`). Se `mako` o altri daemon sono attivi, dimmi come disattivarli.
- **Toast** in alto a destra (o che emergono dalla barra), con icona dell'app, azioni, risposta in linea se supportata, chiusura con swipe/clic, durata in base all'urgenza.
- **Centro notifiche** (`SUPER + N`): cronologia raggruppata per app, cancella tutto, interruttore Non disturbare.
- ✅ **Traguardo:** le notifiche di sistema arrivano tutte qui.

### Fase 7: launcher
- `SUPER + Spazio`: pannello di ricerca centrato o che emerge dalla barra (scegli la soluzione più coerente e motivala).
- Ricerca fuzzy sulle app (`DesktopEntries`), navigazione completa da tastiera, avvio con Invio, app più usate in alto.
- Modalità extra con prefisso: `=` calcolatrice (`qalc`), `:` emoji, e cronologia appunti con `cliphist` (anche via `SUPER + V`).
- ✅ **Traguardo:** posso usare il PC senza mouse per aprire le app.

### Fase 8: sessione e lockscreen
- **Menu sessione** (`SUPER + Esc`): in alto **avatar e saluto** ("Ciao, <nome>!"), poi blocca, sospendi, iberna, riavvia, spegni, esci da Hyprland. Grandi pulsanti espressivi, conferma per le azioni distruttive, navigazione da tastiera.
- **Lockscreen** con `WlSessionLock` + autenticazione PAM di Quickshell: orologio grande, immagine del personaggio, **avatar grande e nome dell'utente** sopra il campo password, messaggio di errore animato. Deve funzionare su tutti i monitor.
- Integrazione con `hypridle`: blocco dopo inattività e prima della sospensione (con backup della config esistente).
- **Importante:** prima di chiudere la fase, verifica in modo sicuro che lo sblocco funzioni. Se non sei sicuro, dimmelo e spiegami come uscire dal blocco in caso di problemi (es. cambiare TTY).
- ✅ **Traguardo:** sostituisce hyprlock in modo affidabile.

### Fase 9: menu della shell e personalizzazione
- **Menu della shell** (`SUPER + ,`): finestra/pannello impostazioni con sezioni (Account, Aspetto, Personaggio, Barra, Notifiche, Animazioni, Info).
- **Sezione Account:** anteprima dell'avatar e pulsante "Cambia foto". La scelta avviene tramite il selettore file di sistema (portale XDG) se disponibile; in alternativa, una griglia delle immagini in `~/Immagini` (o nella cartella immagini dell'utente secondo `xdg-user-dir PICTURES`). Dopo la scelta: anteprima con ritaglio quadrato, conferma, salvataggio in `~/.face` (con backup del precedente). Opzione per rimuovere la foto e tornare al placeholder, e scelta della forma del ritaglio. Tutte le impostazioni salvate in `settings.json` e applicate al volo. Esempi: posizione e altezza della barra, quali elementi mostrare, formato ora 12/24h, **"Riduci animazioni"**, durata dei toast, modalità chiara/scura forzata.
- **Selettore personaggio** (`SUPER + .` o clic sull'icona): popup a griglia con anteprima della palette di ogni personaggio.
- **Sfondo gestito dalla shell**, legato al personaggio attivo (se l'immagine esiste), con transizione tra uno sfondo e l'altro. Se uso `hyprpaper`, dimmi come disattivarlo.
- ✅ **Traguardo:** posso personalizzare tutto senza toccare file, inclusa la mia foto profilo.

### Fase 10: rifinitura
- Revisione complessiva: coerenza del design tra tutti i moduli, valori fuori dal tema, codice duplicato, file troppo lunghi, errori o warning nel log.
- Prestazioni: niente polling inutile, `Loader`/`LazyLoader` per i pannelli chiusi.
- Accessibilità di base: contrasto, focus da tastiera visibile.
- Documentazione completa e rileggibile dall'inizio alla fine; `KEYBINDS.md` aggiornato.
- ✅ **Traguardo:** shell pronta per l'uso quotidiano.

---

## 9. Cosa fare se ti blocchi

- Se un requisito non è realizzabile con la versione installata, **non simularlo male**: scegli l'alternativa migliore, documentala nel `DIARIO.md` e segnalamela nel resoconto.
- Se due requisiti sono in conflitto, scegli quello più coerente con Material 3 Expressive e spiegami perché.
- Se rompi qualcosa che funzionava in una fase precedente, sistemalo prima di andare avanti.

Inizia dalla **Fase 0**.
