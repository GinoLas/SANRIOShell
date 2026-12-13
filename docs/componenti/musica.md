# Musica: pill e pannello (`modules/media/`)

## Cosa fa
**Pill** al centro della barra (nascosta se non c'è nessun lettore):
copertina piccola · titolo e artista che scorrono se troppo lunghi · tre barrette che "ballano" mentre suona.

| Azione sulla pill | Effetto |
|---|---|
| clic (o `SUPER + SHIFT + M`) | si espande nel pannello multimediale |
| rotellina | lettore (fonte MPRIS) successivo / precedente |
| clic centrale | play / pausa |

**Pannello** (si espande dalla pill verso entrambi i lati):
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
| `modules/media/MediaPanel.qml` | Il pannello |
| `modules/media/MediaControls.qml` | Gruppo di pulsanti Expressive |
| `modules/media/PlayerSwitcher.qml` | Chip delle fonti |
| `components/CoverArt.qml` | Copertina arrotondata con dissolvenza e segnaposto (nota musicale) |
| `components/MarqueeText.qml` | Testo che scorre se non entra |
| `components/Equalizer.qml` | Barrette animate (decorative) |
| `components/WavyProgress.qml` | Barra di avanzamento a onda, trascinabile |

## Note tecniche
- La **posizione** nel brano MPRIS non arriva da sola: il pannello la chiede (`positionChanged()`) una volta al secondo,
  **solo** se è aperto e il brano suona. A pannello chiuso: zero lavoro.
- Le copertine possono essere file locali o URL `https` (es. YouTube Music): `Image` le scarica da sé, in modo asincrono.
- Barrette, onda e testo che scorre si fermano con "Riduci animazioni" e quando non sono visibili.

## Comandi da terminale
```bash
qs ipc call media toggle | playPause | next | previous | get
```

## Personalizzare
`Theme.media` (larghezza del pannello, misure dei pulsanti, onda), `Motion` (`marqueeSpeed`, `waveDuration`,
`equalizerInterval`).
