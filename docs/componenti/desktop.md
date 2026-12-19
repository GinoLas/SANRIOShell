# Widget del desktop (`modules/background/Desktop*.qml`)

## Cosa fa
Quando il workspace attivo è **vuoto** (e lo scratchpad è chiuso) sullo sfondo compaiono tre widget:
- **orologio** grande nel font del personaggio con la data, bianco con ombra direttamente sullo sfondo;
- **meteo**: scheda tinta col colore della condizione (icona, temperatura, condizione, località, min/max di oggi);
- **musica**: scheda tinta col colore della copertina (copertina, titolo, artista, ⏮ ⏯ ⏭).

Le **pill corrispondenti lasciano la barra** (si stringono e sfumano): il contenuto "scende" sul desktop. Appena si
apre un'app i widget sfumano via e le pill tornano in alto. Meteo e musica compaiono solo se c'è una località / un
lettore.

## Uso
- **Trascina** un widget dove vuoi: la posizione (centro, in frazioni dello schermo) resta in `config/settings.json`
  → `desktop.positions`. Il trascinamento parte solo muovendo il mouse: i pulsanti funzionano normalmente.
- **Clic** sull'orologio = calendario; sul meteo = pannello meteo; su copertina o titolo = pannello musica. La pill
  ricompare nella barra e si espande; alla chiusura torna a nascondersi.

## Impostazioni
**Impostazioni → Barra → Widget del desktop**: interruttore generale, uno per widget (attenuati se quello generale è
spento) e "Ripristina" per tornare alle posizioni predefinite. Nel file: `config/settings.json` → `desktop`
(`widgets`, `clock`, `weather`, `media`, `positions`).

![Impostazioni dei widget](../screenshot/impostazioni-widget-desktop.png)

## Come funziona
Uno strato per monitor (`DesktopWidgets.qml`, livello Bottom, sopra lo sfondo e sotto le finestre) con la maschera di
input solo sui widget. `Workspaces.onDesktop(nome, schermo)` decide se un widget è sul desktop; la barra lo usa per
`ExpandingPill.tucked` (larghezza e opacità animate da `presence`). `DesktopWidget.qml` è il contenitore comune:
posizione, comparsa con la molla, trascinamento e salvataggio.

![Widget del desktop](../screenshot/desktop-widget.jpg)
