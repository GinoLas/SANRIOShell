# Angolo dei temi: personaggi e sfondi (`modules/themes/`)

## Cosa fa
La pill all'estrema sinistra della barra mostra il personaggio attivo. **Clic** (o `SUPER + .`) = si espande in un
pannello diviso in due colonne:

| Colonna | Contenuto |
|---|---|
| **Personaggi** | griglia di 3 per riga (scorre se sono tanti): avatar nella forma del personaggio e nome. Clic = attivalo: tutta la shell cambia colori con una transizione |
| **Sfondi** | pulsante **Sfondo del personaggio** e, sotto, le immagini di `~/Pictures/Wallpapers` (2 per riga, scorre). Clic su un'immagine = diventa lo sfondo |

**Rotellina** sulla pill = personaggio successivo/precedente senza aprire il pannello.
Lo sfondo in uso ha un bordo colorato e un segno di spunta; il sottotitolo del pannello dice personaggio e sfondo.

## Le due modalità dello sfondo
Salvate in `config/settings.json` → `"wallpaper": { "mode": …, "path": … }` e riapplicate a ogni avvio della shell.

- **`custom`** — l'immagine scelta dalla griglia (`path`). Con `path` vuoto la shell non tocca lo sfondo
  (resta quello di `~/.config/hypr/hyprpaper.conf`).
- **`character`** — lo sfondo è `assets/characters/<id>/wallpaper.png` (o `.jpg`, `.jpeg`, `.webp`) del
  personaggio attivo, e **cambia insieme al personaggio**. Se il personaggio non ha quel file, lo sfondo resta
  quello attuale e arriva una **notifica** ("Sfondo del personaggio non trovato"), mandata con `notify-send`
  al demone delle notifiche attivo (oggi mako, dalla Fase 6 la shell stessa). All'avvio non si notifica.

Per aggiungere lo sfondo a un personaggio: metti `wallpaper.png` accanto a `icon.png` in `assets/characters/<id>/`.
Il pannello lo trova la volta successiva che si apre.

## Come funziona
`services/Wallpaper.qml` usa hyprpaper (già avviato da `hyprland.lua`) con
`hyprctl hyprpaper wallpaper "<monitor>,<file>,cover"`, una volta **per ogni monitor**: con il monitor vuoto
hyprpaper 0.8 risponde "ok" ma non cambia niente (verificato). L'elenco delle immagini è un `FolderListModel`
(si aggiorna da solo se aggiungi o togli file); gli sfondi dei personaggi si cercano con `find`.

Nota: al login hyprpaper mostra per un attimo lo sfondo di `hyprpaper.conf`, poi la shell applica quello salvato.

## File
| File | Ruolo |
|---|---|
| `services/Wallpaper.qml` | Modalità, elenco immagini, sfondi dei personaggi, applicazione, notifica |
| `modules/themes/ThemePill.qml` | La pill (avatar + "pop" al cambio, rotellina) |
| `modules/themes/ThemesPanel.qml` | Il pannello a due colonne |
| `modules/themes/CharacterGrid.qml` | Griglia dei personaggi |
| `modules/themes/CharacterWallpaperButton.qml` | Pulsante "Sfondo del personaggio" |
| `modules/themes/WallpaperGrid.qml` | Griglia delle miniature |

## Comandi da terminale
```bash
qs ipc call panel toggle themes
qs ipc call wallpaper set /percorso/immagine.jpg
qs ipc call wallpaper useCharacter
qs ipc call wallpaper get
qs ipc call character next | set <id>
```

## Personalizzare
`Theme.themes` (larghezza delle colonne, altezza delle liste, colonne delle griglie, dimensione degli avatar).

## Tema "Dallo sfondo"
In fondo all'elenco dei personaggi c'è sempre **Dallo sfondo**: i colori vengono estratti dall'immagine di sfondo
scelta (`scripts/generate-wallpaper-palette.sh`, con matugen) e si rigenerano da soli quando la cambi. In modalità
automatica il tema è scuro se l'immagine è scura (luminosità media < 0,5). La miniatura è lo sfondo stesso.

- File generati: `generated/wallpaper.{light,dark}.json` (palette) e `generated/wallpaper.meta.json` (immagine di
  origine, colore di partenza, scuro sì/no). Se l'immagine è la stessa lo script non rifà nulla.
- matugen con più colori candidati chiederebbe quale usare: `--source-color-index 0` prende il dominante.
- Non è in `characters.json`: lo aggiunge `Characters.qml` in coda (`builtin: true`), con forma `cookie12`.

![Dallo sfondo](../screenshot/tema-dallo-sfondo.png)

## Chiara / scura
In alto a destra nell'angolo dei temi: **Auto** (quella del personaggio, o dell'immagine per "Dallo sfondo"), **Chiara**, **Scura**. È la stessa impostazione di Impostazioni → Aspetto (`Settings.colorMode`).

![Chiara/scura](../screenshot/temi-chiara-scura.png)
