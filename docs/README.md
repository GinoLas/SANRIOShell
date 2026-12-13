# Shell "Sanrio × Material 3 Expressive"

Una shell desktop per **Hyprland** scritta in **QML** con **Quickshell**: barra, pannelli, notifiche,
launcher, lockscreen… a tema con personaggi Sanrio e lo stile *Material 3 Expressive*.

## Come si avvia

- **Automaticamente** all'avvio di Hyprland, grazie a `~/.config/hypr/shell.lua`.
- **A mano**, da terminale (utile per vedere il log in diretta):
  ```bash
  qs -p ~/.config/quickshell --log-rules "qt.qpa.wayland.textinput.warning=false"
  ```
  (il `--log-rules` nasconde un avviso innocuo di Qt che compare quando si apre un pannello).
- **Riavviarla:** `qs kill -p ~/.config/quickshell && qs -p ~/.config/quickshell -d --log-rules "qt.qpa.wayland.textinput.warning=false"`
  (`-d` la stacca dal terminale).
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
| [KEYBINDS.md](KEYBINDS.md) | Tutte le scorciatoie |
| [DIPENDENZE.md](DIPENDENZE.md) | Pacchetti necessari e a cosa servono |
| [DIARIO.md](DIARIO.md) | Cosa è stato fatto in ogni fase, problemi e soluzioni |
| [componenti/](componenti/) | Un documento per ogni modulo |

## Autocompletamento in VS Code

1. Installa l'estensione **Qt Qml** (ufficiale, di The Qt Company).
2. Nelle impostazioni attiva `qt-qml.qmlls.useQmlImportPathEnvVar`.
3. Il file `.qmlls.ini` vuoto nella cartella del progetto viene sostituito da Quickshell, al primo avvio,
   con un collegamento a una configurazione generata: per questo è escluso da git.
   Limite noto: `qmlls` non mostra la documentazione dei tipi Quickshell e non risolve `PanelWindow`.
