# OSD di volume e luminosità (`modules/osd/`)

## Cosa fa
Quando volume o luminosità cambiano compare, sul bordo destro del monitor col focus, una scheda con lo **stesso slider
dei quick settings messo in verticale**: traccia spessa che si riempie dal basso, maniglia sottile staccata da uno
spazio, angoli grandi all'esterno e piccoli vicino alla maniglia, icona dentro la traccia, percentuale in alto.
Entra scivolando con una molla e sparisce 1,5 s dopo l'ultimo cambiamento. Da muto lo slider va a zero e l'icona è
barrata, come nei quick settings.

Reagisce al **cambiamento del valore**, non al tasto: funziona con i tasti del portatile, lo scroll sulla barra,
`wpctl`/`brightnessctl` da terminale, pavucontrol… Non compare all'avvio della shell né quando cambi dispositivo audio.

## File
| File | Ruolo |
|---|---|
| `Osd.qml` | Controller: ascolta `Audio` e `Brightness`, decide quando mostrare e cosa |
| `OsdWindow.qml` | Finestra (layer *Overlay*) sul monitor col focus, che non intercetta il mouse |
| `OsdSlider.qml` | Lo slider verticale disegnato (misure da `Theme.slider`, condivise con `M3Slider`) |

## Scelte
- **Finestra senza input:** `mask: Region {}` (regione vuota) → i clic passano attraverso.
- **Visibile solo quando serve:** `visible: shown || slider.x < width` tiene la finestra viva finché l'animazione di
  uscita non è finita, poi la toglie del tutto (nessuna superficie inutile mappata).
- **Stessi token dello slider orizzontale** (`Theme.slider`): cambiandoli si aggiornano insieme OSD e quick settings.
  Il disegno è separato da `M3Slider` perché l'OSD è solo da guardare (niente trascinamento né rotellina).

## Come personalizzarlo
- Dimensioni e distanza dal bordo: `Theme.osd` in `common/Theme.qml`.
- Durata: `Motion.osdHideDelay` in `common/Motion.qml`.

![OSD della luminosità](../screenshot/osd.png)
