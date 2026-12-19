# Shell "Sanrio × Material 3 Expressive"

Una shell desktop per **Hyprland** scritta in **QML** con **Quickshell**: barra, pannelli, notifiche,
launcher, lockscreen… a tema con personaggi Sanrio e lo stile *Material 3 Expressive*.

## Cosa c'è

| Parte | Come si apre | Documento |
|---|---|---|
| Barra con pill: personaggio, workspace, launcher, musica, tray, stato, orologio, notifiche | sempre visibile | [barra](componenti/barra.md) |
| Angolo dei temi: personaggi (palette) e sfondi | `SUPER + .` · icona del personaggio | [temi](componenti/temi.md) |
| Musica: copertina, controlli, avanzamento, due layout | `SUPER + SHIFT + M` · pill centrale | [musica](componenti/musica.md) |
| Quick settings: Wi-Fi, Bluetooth, suono, luminosità, profili, luce notturna, foto, prestazioni e processi | `SUPER + A` / `W` / `B` | [quicksettings](componenti/quicksettings.md) |
| Notifiche: toast e centro con cronologia | `SUPER + N` · campanella | [notifiche](componenti/notifiche.md) |
| Launcher: app, `=` calcoli, `:` emoji, `;` appunti | `SUPER + Spazio` · `SUPER + SHIFT + V` | [launcher](componenti/launcher.md) |
| Menu sessione e blocco schermo, inattività | `SUPER + Esc` · `SUPER + L` | [blocco](componenti/blocco.md) |
| Schermata di accesso all'accensione (SDDM) | — | [accesso](componenti/accesso.md) |
| Menu della shell (impostazioni), foto profilo, sfondo | `SUPER + ,` | [impostazioni](componenti/impostazioni.md) |
| Widget su workspace vuoti: orologio, meteo, musica (trascinabili; le pill lasciano la barra) | automatico | [desktop](componenti/desktop.md) |
| Raccolta screenshot nel launcher: copia, apri, trascina, cestino | `SUPER+Spazio`, poi `@` | [launcher](componenti/launcher.md) |
| Indicatore privacy: compare quando un'app usa il microfono | automatico | [barra](componenti/barra.md) |
| Testi delle canzoni sincronizzati (clic su una riga = salta lì) | pulsante nel pannello musica | [musica](componenti/musica.md) |
| Meteo con colore della condizione, località scelta a mano | clic sulla pill | [meteo](componenti/meteo.md) |
| Panoramica dei workspace con anteprime, trascina le finestre | `SUPER + Tab` | [panoramica](componenti/panoramica.md) |
| Screenshot (regione, finestra, schermo) e registrazione | `Stamp` · `SUPER + SHIFT + P` | [screenshot](componenti/screenshot.md) |
| OSD di volume e luminosità | tasti multimediali | [osd](componenti/osd.md) |

Tutte le scorciatoie: [KEYBINDS.md](KEYBINDS.md). **Giro con le schermate di ogni parte: [GIRO.md](GIRO.md).**

## Come si avvia

- **Automaticamente** all'avvio di Hyprland, grazie a `~/.config/hypr/shell.lua`.
- **A mano**, da terminale (utile per vedere il log in diretta):
  ```bash
  qs -p ~/.config/quickshell --log-rules "qt.qpa.wayland.textinput.warning=false"
  ```
  (il `--log-rules` nasconde un avviso innocuo di Qt che compare quando si apre un pannello).
- **Riavviarla:** `qs kill -p ~/.config/quickshell && qs -p ~/.config/quickshell -d --log-rules "qt.qpa.wayland.textinput.warning=false"`
  (`-d` la stacca dal terminale). Se lo schermo è bloccato, la nuova istanza riprende il blocco da sola.
- **Vedere il log** di un'istanza già avviata: `qs log -p ~/.config/quickshell`
- **Provare che risponda:** `qs ipc call shell ping` → deve stampare `pong`.
- **Elenco dei comandi IPC:** `qs ipc show` (pannello aperto ora: `qs ipc call panel current`). Esempi: `qs ipc call character next`, `qs ipc call character set kuromi`.
- **Rigenerare le palette:** `scripts/generate-palettes.sh` (oppure `scripts/generate-palettes.sh kuromi`).

Quickshell ricarica da solo i file `.qml` quando li salvi: non serve riavviare per ogni modifica.

## Mappa delle cartelle

```
~/.config/quickshell/
├── shell.qml        punto d'ingresso: istanzia solo i moduli
├── CLAUDE.md        convenzioni per le sessioni di Claude Code
├── PROMPT.md        la specifica del progetto
├── .qmlls.ini       config dell'autocompletamento (gestita da Quickshell, non in git)
├── config/          characters.json (personaggi) e settings.json (impostazioni)
├── generated/       palette generate da matugen (non in git)
├── assets/          immagini dei personaggi (le fornisci tu, non in git: vedi assets/characters/README.md)
├── scripts/         script di supporto (es. rigenerare le palette)
├── common/          singleton condivisi: Theme, Motion, Settings, GlobalStates…
├── services/        singleton che parlano col sistema: audio, rete, batteria…
├── components/      mattoncini grafici riutilizzabili: pill, pulsanti, slider…
├── modules/         le parti visibili della shell: barra, pannelli, launcher…
└── docs/            questa documentazione
```

## Indice dei documenti

| Documento | Contenuto |
|---|---|
| [ARCHITETTURA.md](ARCHITETTURA.md) | Come sono collegati i pezzi e perché |
| [CONCETTI-QML.md](CONCETTI-QML.md) | Glossario QML/Quickshell spiegato a chi conosce il C |
| [GIRO.md](GIRO.md) | Schermate di tutta la UI, una parte alla volta |
| [KEYBINDS.md](KEYBINDS.md) | Tutte le scorciatoie |
| [DIPENDENZE.md](DIPENDENZE.md) | Pacchetti necessari e a cosa servono |
| [DIARIO.md](DIARIO.md) | Cosa è stato fatto in ogni fase, problemi e soluzioni |
| [componenti/](componenti/) | Un documento per ogni modulo |

## Prestazioni

Misurate a fine Fase 10 (schermo a 144 Hz, musica in pausa, nessun pannello aperto): **CPU 0 %**, memoria
~450 MB (di cui ~200 MB propri; il resto sono librerie condivise). Le regole che lo rendono possibile:
nessuna animazione infinita a riposo (ogni fotogramma a 144 Hz costa), pannelli e impostazioni creati solo quando
si aprono, sfondo decodificato alla misura dello schermo, grafica Intel invece
della NVIDIA. Con la musica in riproduzione l'equalizzatore si muove a piccoli scatti per lo stesso motivo.

## Autocompletamento in VS Code

1. Installa l'estensione **Qt Qml** (ufficiale, di The Qt Company).
2. Nelle impostazioni attiva `qt-qml.qmlls.useQmlImportPathEnvVar`.
3. Il file `.qmlls.ini` vuoto nella cartella del progetto viene sostituito da Quickshell, al primo avvio,
   con un collegamento a una configurazione generata: per questo è escluso da git.
   Limite noto: `qmlls` non mostra la documentazione dei tipi Quickshell e non risolve `PanelWindow`.
