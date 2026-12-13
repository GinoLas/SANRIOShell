# OSD di volume e luminosità (`modules/osd/`)

## Cosa fa
Quando volume o luminosità cambiano compare, sul bordo destro del monitor col focus, una pillola verticale in stile
Android: si riempie dal basso col colore `primary`, ha l'icona in fondo e la percentuale in alto. Entra scivolando con
una molla e sparisce 1,5 s dopo l'ultimo cambiamento. Da muto diventa grigia con l'icona barrata.

Reagisce al **cambiamento del valore**, non al tasto: funziona con i tasti del portatile, lo scroll sulla barra,
`wpctl`/`brightnessctl` da terminale, pavucontrol… Non compare all'avvio della shell né quando cambi dispositivo audio.

## File
| File | Ruolo |
|---|---|
| `Osd.qml` | Controller: ascolta `Audio` e `Brightness`, decide quando mostrare e cosa |
| `OsdWindow.qml` | Finestra (layer *Overlay*) sul monitor col focus, che non intercetta il mouse |
| `OsdSlider.qml` | La pillola disegnata |

## Scelte
- **Finestra senza input:** `mask: Region {}` (regione vuota) → i clic passano attraverso.
- **Visibile solo quando serve:** `visible: shown || slider.x < width` tiene la finestra viva finché l'animazione di
  uscita non è finita, poi la toglie del tutto (nessuna superficie inutile mappata).
- **Riempimento minimo = un cerchio:** l'icona resta leggibile anche a volume 0.

## Come personalizzarlo
- Dimensioni e distanza dal bordo: `Theme.osd` in `common/Theme.qml`.
- Durata: `Motion.osdHideDelay` in `common/Motion.qml`.
