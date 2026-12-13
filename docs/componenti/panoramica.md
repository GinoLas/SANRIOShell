# Panoramica dei workspace (`modules/Overview*.qml`)

## Cosa fa
`SUPER + Tab` mostra al centro dello schermo, sopra un velo scuro, le miniature di tutti i workspace (almeno 5, più
uno vuoto dopo l'ultimo occupato) con lo sfondo e le finestre nella loro posizione.

- **Clic su un workspace** → ci vai. **Clic su una finestra** → vai a quella finestra.
- **Trascina una finestra** su un altro workspace → viene spostata lì; la vista resta dov'è (il workspace di
  arrivo si colora del terziario mentre ci passi sopra).
- **Tastiera:** frecce o Tab per scegliere, Invio per andarci, 1–9 per andare subito a quel numero, Esc chiude.
  Clic sul velo chiude.

## Scelte
- **Esiste solo da aperta** (`LazyLoader` in `shell.qml`): nessun costo quando è chiusa.
- **Anteprime catturate una volta** (`ScreencopyView` con `live: false`): una foto per finestra all'apertura, non
  un video continuo. Finché la foto non arriva c'è l'icona dell'app.
- **Posizioni** da `lastIpcObject` (`at`, `size`) delle finestre di Hyprland, aggiornate con
  `Hyprland.refreshToplevels()` all'apertura; sono globali, quindi si sottrae la posizione del monitor.
- **Comandi Hyprland (Lua):** `hl.dsp.focus({ window = "address:0x…" })` e
  `hl.dsp.window.move({ workspace = N, window = "address:0x…", follow = false })`. Senza `follow = false` la vista
  segue la finestra.

## File
| File | Ruolo |
|---|---|
| `modules/OverviewWindow.qml` | Finestra, griglia, tastiera, trascinamento |
| `modules/OverviewWorkspace.qml` | Miniatura di un workspace |
| `modules/OverviewWindowItem.qml` | Anteprima di una finestra |

Nessuno screenshot qui: le miniature mostrerebbero il contenuto delle finestre.
