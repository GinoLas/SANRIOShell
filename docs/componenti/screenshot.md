# Screenshot e registrazione (`modules/Screenshot*.qml`, `services/Screenshot.qml`)

## Cosa fa
`Stamp` o `SUPER + SHIFT + P` scuriscono lo schermo col focus e mostrano in basso una barra con le modalità:
- **Regione:** trascini un rettangolo (sotto compaiono le misure); al rilascio scatta.
- **Finestra:** passando sopra una finestra resta chiara solo lei; clic = scatta. Le flottanti hanno la precedenza.
- **Schermo:** tutto il monitor; clic o Invio.

`Maiusc + Stamp` cattura subito lo schermo intero. Esc o ✕ annullano.

Il file va in `~/Pictures/Screenshots/Screenshot_<data>_<ora>.png` e l'immagine negli appunti (`wl-copy`). Arriva
una notifica con anteprima e pulsanti **Apri** / **Cartella**.

**Video** (solo con `wf-recorder` installato: vedi DIPENDENZE.md): stessa selezione con l'interruttore Foto/Video.
Durante la registrazione nella barra c'è una pill rossa col tempo: clic su di essa (o di nuovo `Stamp`) = ferma e
salva `Registrazione_<data>_<ora>.mp4`. Niente audio.

## Scelte
- **Selettore nostro invece di slurp:** stessa grafica della shell e in più la modalità finestra.
- **Prima sparisce, poi scatta:** la selezione si chiude e grim parte dopo `Motion.screenshotHideDelay` (150 ms); in
  `shell.lua` una `layer_rule` toglie la dissolvenza di Hyprland, che altrimenti finirebbe nella foto.
- **Coordinate:** la selezione è in coordinate del monitor; si aggiunge la posizione del monitor (`screen.x/y`)
  per ottenere quelle globali che vuole grim.
- **Finestre:** lette con `hyprctl clients -j` all'apertura (posizione e misura), solo quelle del workspace visibile.
- **Stop della registrazione con SIGINT:** wf-recorder chiude bene il file; con SIGTERM il video resterebbe rovinato.
- **Notifica con azioni:** `notify-send -A` aspetta la scelta, quindi gira staccato; poi apre file o cartella.

## File
| File | Ruolo |
|---|---|
| `modules/ScreenshotOverlay.qml` | Finestra della selezione (velo, zona chiara, mouse, tastiera) |
| `modules/ScreenshotToolbar.qml` | Barra in basso: modalità, foto/video, chiudi |
| `modules/bar/RecordingPill.qml` | Pill rossa durante la registrazione |
| `services/Screenshot.qml` | grim / wf-recorder, salvataggio, appunti, notifica |

![Selezione](../screenshot/giro/18-screenshot.jpg)
