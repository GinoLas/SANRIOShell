# Widget del desktop (`modules/background/Desktop*.qml`)

## Cosa fa
Quando il workspace attivo è **vuoto** (e lo scratchpad è chiuso) sullo sfondo compaiono tre widget:
- **orologio** in tre stili: **Pixel** (ore sopra i minuti in cifre enormi, Roboto Flex al peso e alla larghezza
  massimi, come la schermata di blocco dei Google Pixel), **una riga**, **classico** (bianco, come il blocco).
  Colori dal tema (ruoli M3 *fixed*: cambiano col personaggio/sfondo ma sono uguali in chiaro e scuro, quindi
  sempre leggibili sopra lo sfondo), in due toni o bianchi;
- **meteo**: scheda tinta col colore della condizione (icona, temperatura, condizione, località, min/max di oggi);
- **musica**: lo stesso pannello che si apre dalla pill (classico o copertina intera, testi compresi), su una
  scheda tinta col colore della copertina. La barra di avanzamento qui avanza una volta al secondo e l'onda è ferma:
  il widget resta visibile a lungo e un'animazione continua a 144 Hz costerebbe molta CPU;
- **santino**: un'immagine a scelta, ritagliata in una delle forme della foto profilo.

Le **pill corrispondenti lasciano la barra** (si stringono e sfumano): il contenuto "scende" sul desktop. Appena si
apre un'app i widget sfumano via e le pill tornano in alto. Meteo e musica compaiono solo se c'è una località / un
lettore.

## Uso
- **Dimensione**: rotellina sopra il widget, oppure trascina la maniglia che compare nell'angolo in basso a destra.
  Va a **scatti uguali per tutti** (`Theme.desktop.sizeSteps`: 0.6, 0.8, 1, 1.25, 1.5, 2), così i widget restano
  proporzionati fra loro. Salvata in `desktop.sizes`. (Ctrl+rotellina non si può: lo strato non ha il focus della
  tastiera e Wayland non gli dice quali modificatori sono premuti.)
- **Trascina** un widget dove vuoi: mentre lo muovi si **aggancia** (con una linea guida sottile) ai bordi e ai centri
  degli altri widget, accanto a loro con uno spazio fisso (16 px), al centro dello schermo e ai margini; lontano da
  tutto, a una griglia di 16 px. Logica in `DesktopSnap.js` (funzioni pure, provabili con node): la posizione (centro, in frazioni dello schermo) resta in `config/settings.json`
  → `desktop.positions`. Il trascinamento parte solo muovendo il mouse: i pulsanti funzionano normalmente.
- **Clic** sull'orologio = calendario; sul meteo = pannello meteo; su copertina o titolo = pannello musica. La pill
  ricompare nella barra e si espande; alla chiusura torna a nascondersi.

## Impostazioni
**Impostazioni → Desktop**:
- *Widget*: interruttore generale, uno per widget, "Ripristina" le posizioni;
- *Orologio*: stile (Pixel / Una riga / Classico), dimensione (S/M/L), colore (Tema / Due toni / Bianco),
  font (Pixel / Personaggio), data sotto l'ora;
- *Santino*: immagine (selettore della cartella Immagini), forma (le stesse della foto profilo), rimuovi.

Nel file: `config/settings.json` → `desktop` (`widgets`, `clock`, `weather`, `media`, `clockStyle`, `clockSize`,
`clockColor`, `clockFont`, `clockDate`, `santino`, `santinoPath`, `santinoShape`, `positions`, `sizes`).


![Impostazioni dei widget](../screenshot/impostazioni-widget-desktop.png)

## Come funziona
Uno strato per monitor (`DesktopWidgets.qml`, livello Bottom, sopra lo sfondo e sotto le finestre) con la maschera di
input solo sui widget. `Workspaces.onDesktop(nome, schermo)` decide se un widget è sul desktop; la barra lo usa per
`ExpandingPill.tucked` (larghezza e opacità animate da `presence`). `DesktopWidget.qml` è il contenitore comune:
posizione, comparsa con la molla, trascinamento, dimensione a scatti (`scale` del contenuto) e salvataggio. Chi usa
`layer` (ombra dell'orologio, ritaglio del santino) riceve `renderScale` per disegnare le texture alla misura
ingrandita, altrimenti sarebbero sfocate.

![Widget del desktop](../screenshot/desktop-widget.jpg)

![Orologio stile Pixel, due toni](../screenshot/desktop-orologio-pixel.jpg)

![Dimensioni diverse: orologio 0.6, musica 0.8, meteo 1.25](../screenshot/desktop-dimensioni.jpg)
