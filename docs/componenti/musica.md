# Musica: pill e pannello (`modules/media/`)

## Cosa fa
**Pill** al centro della barra (nascosta se non c'è nessun lettore):
copertina piccola · titolo e artista che scorrono se troppo lunghi · tre barrette che "ballano" mentre suona.

| Azione sulla pill | Effetto |
|---|---|
| clic (o `SUPER + SHIFT + M`) | si espande nel pannello multimediale |
| rotellina | lettore (fonte MPRIS) successivo / precedente |
| clic centrale | play / pausa |

**Pannello** (si espande dalla pill verso entrambi i lati), in due layout che si alternano col pulsantino in alto a
destra (la scelta è salvata in `settings.json`, `"media": { "layout": "classic" | "immersive" }`):
- **classico**: copertina in alto, testi e controlli sotto;
- **copertina intera**: pannello **quadrato** (`immersiveHeight` = `panelWidth`), così la copertina si vede tutta senza
  tagli; riempie il pannello fino ai bordi arrotondati, con sopra un velo nero
  sfumato (più scuro in alto e in basso, dove ci sono testi e pulsanti) e tutti i controlli in bianco.
Al cambio l'altezza del pannello si adatta con la molla e il nuovo layout compare in dissolvenza.

Contenuto (in entrambi i layout):
- intestazione con il nome del lettore e lo stato (clic = chiudi);
- **selettore delle fonti**: un chip per ogni lettore MPRIS (Spotify, Firefox, Metrolist, mpv…), visibile se ce n'è più d'uno;
- copertina grande (con dissolvenza quando cambia brano);
- titolo, artista, album;
- barra di avanzamento **trascinabile**: la parte ascoltata è un'onda che scorre mentre suona (si appiattisce in pausa);
- controlli precedente / play-pausa / successivo: il pulsante premuto si allarga e i vicini si stringono; play-pausa è
  un **cerchio in pausa** e un **quadrato arrotondato mentre suona**.
- Tastiera a pannello aperto: `Spazio` = play/pausa, `←` `→` = brano precedente/successivo, `Esc` = chiudi.

## Quale lettore è "attivo"
In ordine: quello **scelto a mano** (chip o rotellina) finché esiste › quello che **sta suonando** › l'**ultimo che ha
suonato** (se lo metti in pausa resta lui) › il primo disponibile. Se tutti i lettori spariscono, la pill si nasconde
e il pannello si chiude.

## File
| File | Ruolo |
|---|---|
| `services/Media.qml` | MPRIS nativo: lettore attivo, dati del brano, comandi, `cycle()`, `select()` |
| `modules/media/MediaPill.qml` | La pill (`ExpandingPill`) |
| `modules/media/MediaPanel.qml` | Il pannello: sceglie il layout, anima l'altezza, tastiera |
| `modules/media/ClassicLayout.qml`, `ImmersiveLayout.qml` | I due layout (controlli) |
| `modules/media/ImmersiveBackdrop.qml` | Copertina + velo del layout intero, come sfondo della superficie |
| `modules/media/MediaHeader.qml` | Intestazione + pulsante del layout |
| `modules/media/TrackInfo.qml` | Titolo, artista, album |
| `modules/media/MediaProgress.qml` | Barra + tempi, con avanzamento fluido |
| `modules/media/MediaControls.qml` | Gruppo di pulsanti Expressive |
| `modules/media/PlayerSwitcher.qml` | Chip delle fonti |
| `components/CoverArt.qml` | Copertina arrotondata con dissolvenza e segnaposto (nota musicale) |
| `components/MarqueeText.qml` | Testo che scorre se non entra |
| `components/Equalizer.qml` | Barrette animate (decorative) |
| `components/WavyProgress.qml` | Barra di avanzamento a onda, trascinabile |

## Note tecniche
- La **posizione** nel brano MPRIS non arriva da sola e al massimo una volta al secondo: usata così la barra andrebbe
  "a scatti". `MediaProgress` la fa avanzare da sé a ogni fotogramma (`FrameAnimation`: posizione += tempo del
  fotogramma × velocità del lettore) e ogni secondo chiede quella vera al lettore, correggendo solo se lo scarto supera
  ¼ di secondo. Si riallinea anche a cambio brano, play/pausa e seek. Tutto fermo se il pannello è chiuso o in pausa.
- Nel layout a copertina intera bianco e nero non vengono dalla palette (`Theme.media.onImage`, `scrim…`): sopra una
  foto qualsiasi serve il massimo contrasto, indipendentemente dal personaggio.
- **Firefox/YouTube**: dopo ogni seek pubblica i metadati senza durata; `Media.length` conserva quindi la durata più
  lunga vista per il brano corrente. In pausa Firefox a volte non dichiara affatto la durata: la barra resta nascosta
  finché il video non riparte.
- Nel layout a copertina intera la copertina **non** sta dentro il pannello ma nello sfondo (`backdrop`) di
  `ExpandingPill`, che riempie la superficie vera: durante il rimbalzo la superficie supera la misura del pannello e
  altrimenti si vedrebbe il suo colore oltre la copertina.
- Le copertine possono essere file locali o URL `https` (es. YouTube Music): `Image` le scarica da sé, in modo asincrono.
- Barrette, onda e testo che scorre si fermano con "Riduci animazioni" e quando non sono visibili.

## Comandi da terminale
```bash
qs ipc call media toggle | playPause | next | previous | get
```

## Personalizzare
`Theme.media` (larghezza del pannello, misure dei pulsanti, onda), `Motion` (`marqueeSpeed`, `waveDuration`,
`equalizerInterval`).

## Con un pannello laterale aperto
Angolo dei temi, quick settings, calendario e notifiche sono larghi e possono arrivare al centro: mentre uno di loro è
aperto sullo stesso schermo la pill svanisce (`MediaPill.yielding`) e non riceve clic; torna alla chiusura.

![Copertina intera, quadrata](../screenshot/musica-intera-quadrata.png)

## Testi delle canzoni (`services/Lyrics.qml`, `LyricsView.qml`)
Pulsante con le virgolette (`format_quote`) nell'intestazione del pannello (accanto a quello del layout); la scelta resta in
`settings.json` → `media.lyrics`. Nel layout classico i testi prendono il posto della copertina nello stesso riquadro;
in quello a copertina intera stanno sopra la copertina (scurita di più, `Theme.media.lyricsScrim`) al posto del titolo.

- **Sincronizzati:** la riga che si sta cantando è in grassetto e piena, le altre attenuate; la lista scorre da sola
  tenendola poco sopra il centro. **Clic su una riga = salta lì** nel brano (se il lettore lo permette).
- **Non sincronizzati:** testo semplice da scorrere. Stati senza righe: "Ricerca del testo…", "Brano strumentale",
  "Testo non disponibile", "Testo non raggiungibile".
- **Fonte:** [LRCLIB](https://lrclib.net), gratuito e senza chiave. Si inviano artista, titolo e durata del brano,
  **solo quando i testi sono aperti**; un brano già cercato resta in memoria (cache) fino al riavvio della shell.
  Prima la ricerca esatta, poi quella libera con il titolo ripulito da "(Official Video)" e simili.
- **Costo:** la posizione si rilegge ogni `Motion.lyricsPollInterval` (200 ms) solo con i testi visibili e il brano in
  riproduzione; a pannello chiuso nulla.
- IPC: `qs ipc call media lyrics` (mostra/nasconde), `qs ipc call media lyricsStatus`.

![Testi, copertina intera](../screenshot/musica-testi-intera.png)
![Testi, classico](../screenshot/musica-testi-classico.png)

## Pill tinta dalla copertina
La pill (e il pannello nel layout classico) prende una tinta dal colore **più vivace** della copertina:
`ColorQuantizer` di Quickshell ne estrae gli 8 principali e vince quello con saturazione × luminosità più alta
(`Media.albumColor`), mescolato alla superficie del tema con `Theme.media.albumTint`. Senza copertina o con una
copertina grigia resta il colore del tema.

`ColorQuantizer` legge solo file locali: le copertine web (Metrolist, browser) vengono scaricate in
`~/.cache/quickshell/by-shell/<id>/covers/`, che tiene solo quella del brano corrente.
IPC: `qs ipc call media albumColors`.

![Pill tinta](../screenshot/musica-pill-tinta.png)

### Colore della copertina nel layout a copertina intera
Barra di avanzamento e pulsante play prendono il colore della copertina, schiarito per restare leggibile sopra
l'immagine scurita (`Media.albumLight`: stessa tinta, luminosità 72–82%); l'icona sul pulsante usa la versione molto
scura (`Media.albumDark`). Copertina grigia o assente: bianco e nero come prima. Al cambio di brano il pulsante sfuma
nel nuovo colore.

![Colore della copertina](../screenshot/musica-intera-colore.png)
