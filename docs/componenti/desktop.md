# Widget del desktop (`modules/background/Desktop*.qml`)

## Cosa fa
Quando il workspace attivo è **vuoto** (e lo scratchpad è chiuso) sullo sfondo compaiono tre widget:
- **orologio** in tre stili: **Pixel** (ore sopra i minuti in cifre enormi, Roboto Flex al peso e alla larghezza
  massimi, come la schermata di blocco dei Google Pixel), **una riga**, **classico** (bianco, come il blocco).
  Colori dal tema (ruoli M3 *fixed*: cambiano col personaggio/sfondo ma sono uguali in chiaro e scuro, quindi
  sempre leggibili sopra lo sfondo), in due toni o bianchi;
- **meteo**: scheda tinta col colore della condizione (icona, temperatura, condizione, località, min/max di oggi);
- **musica**: scheda tinta col colore della copertina (copertina, titolo, artista, ⏮ ⏯ ⏭); a scelta la barra di
  avanzamento e la riga del testo che si sta cantando (testi sincronizzati di LRCLIB).

Le **pill corrispondenti lasciano la barra** (si stringono e sfumano): il contenuto "scende" sul desktop. Appena si
apre un'app i widget sfumano via e le pill tornano in alto. Meteo e musica compaiono solo se c'è una località / un
lettore.

## Uso
- **Trascina** un widget dove vuoi: la posizione (centro, in frazioni dello schermo) resta in `config/settings.json`
  → `desktop.positions`. Il trascinamento parte solo muovendo il mouse: i pulsanti funzionano normalmente.
- **Clic** sull'orologio = calendario; sul meteo = pannello meteo; su copertina o titolo = pannello musica. La pill
  ricompare nella barra e si espande; alla chiusura torna a nascondersi.

## Impostazioni
**Impostazioni → Desktop**:
- *Widget*: interruttore generale, uno per widget, "Ripristina" le posizioni;
- *Orologio*: stile (Pixel / Una riga / Classico), dimensione (S/M/L), colore (Tema / Due toni / Bianco),
  font (Pixel / Personaggio), data sotto l'ora;
- *Musica*: barra di avanzamento, testo della canzone.

Nel file: `config/settings.json` → `desktop` (`widgets`, `clock`, `weather`, `media`, `clockStyle`, `clockSize`,
`clockColor`, `clockFont`, `clockDate`, `mediaProgress`, `mediaLyrics`, `positions`).

Note: posizione e testo sono letti solo mentre il widget è sul desktop e il brano suona (ogni secondo, o al ritmo dei
testi); i testi si scaricano se servono al pannello musica *o* al widget (`Lyrics.users`).

![Impostazioni dei widget](../screenshot/impostazioni-widget-desktop.png)

## Come funziona
Uno strato per monitor (`DesktopWidgets.qml`, livello Bottom, sopra lo sfondo e sotto le finestre) con la maschera di
input solo sui widget. `Workspaces.onDesktop(nome, schermo)` decide se un widget è sul desktop; la barra lo usa per
`ExpandingPill.tucked` (larghezza e opacità animate da `presence`). `DesktopWidget.qml` è il contenitore comune:
posizione, comparsa con la molla, trascinamento e salvataggio.

![Widget del desktop](../screenshot/desktop-widget.jpg)

![Orologio stile Pixel, due toni](../screenshot/desktop-orologio-pixel.jpg)
