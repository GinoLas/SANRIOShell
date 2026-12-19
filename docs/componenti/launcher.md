# Launcher (`modules/launcher/`)

## Dove si apre e perché
`SUPER + Spazio` (o clic sulla **lente** al centro della barra, accanto alla musica): il launcher **si espande dalla
lente**, come tutti gli altri pannelli. Scelta rispetto a un pannello centrato sullo schermo: è coerente con il resto
della shell (ogni pannello nasce da un elemento della barra, con la stessa animazione), e il centro della barra è già
dove cade lo sguardo. A riposo la lente è piccola: il launcher si usa soprattutto da tastiera.

## Modalità (scelte dal primo carattere)
| Scrivi | Modalità | Invio |
|---|---|---|
| testo qualsiasi | **App** — ricerca fuzzy sul nome, nome generico, parole chiave e descrizione | avvia l'app |
| `=` | **Calcolatrice** (`qalc`): `=2+2*3`, `=15% * 80`, `=sqrt(2)`, `=100 EUR to USD` | copia il risultato |
| `:` | **Emoji**, nomi in inglese: `:cat`, `:heart`, `:star` | copia l'emoji |
| `;` | **Cronologia appunti** (`cliphist`), filtrabile; anche con `SUPER + SHIFT + V` | rimette la voce negli appunti |
| `@` | **Screenshot**: miniature degli ultimi 60, i più recenti prima; filtra per data o nome (`@oggi`, `@ieri`, `@13 dic`) | copia l'immagine (`Ctrl+Invio` = apri, `Maiusc+Canc` = cestino) |

A campo vuoto sotto la ricerca ci sono quattro "chip" che ricordano i prefissi (cliccabili).
Dopo una copia basta `Ctrl+V` nell'app: la shell non può "digitare" al posto tuo (servirebbe `wtype`).

## Tastiera
| Tasto | Effetto |
|---|---|
| scrivi | filtra subito |
| `↑` `↓` / `Tab` `Maiusc+Tab` / `PagSu` `PagGiù` | sposta la selezione |
| `←` `→` | (solo emoji) emoji precedente/successiva |
| `Invio` | conferma il risultato selezionato |
| `Maiusc+Canc` | (solo appunti) elimina la voce dalla cronologia |
| `Esc` | chiude |

La prima voce è sempre già selezionata: `SUPER+Spazio`, "fir", `Invio` = Firefox aperto.
Il mouse cambia la selezione solo se lo muovi (se è già lì quando il launcher si apre, non conta).

## App più usate
Ogni avvio aumenta un contatore in `config/settings.json` (`launcher.usage`). A ricerca vuota le app sono in ordine di
uso; durante la ricerca l'uso dà un piccolo vantaggio a parità di corrispondenza.

**Ricerca fuzzy:** contano di più le corrispondenze all'inizio del nome (100) o di una parola (85), poi in mezzo
(70), poi le lettere sparse nell'ordine giusto ("ffx" → Firefox), con meno punti quanto più sono distanti.

## Emoji: da dove vengono
`scripts/generate-emoji.py` crea `generated/emoji.json` senza scaricare nulla: prende i caratteri del font
**Noto Color Emoji** (`fc-query`) e i nomi ufficiali Unicode (`unicodedata` di Python). Viene eseguito da solo se il
file manca. Limiti: nomi solo in inglese; niente bandiere, toni della pelle e sequenze composte (es. 👨‍👩‍👧).

## Appunti: come si riempie la cronologia
`~/.config/hypr/shell.lua` avvia al login `wl-paste --watch cliphist store`: ogni volta che copi qualcosa (testo o
immagine) finisce nell'archivio di cliphist. Il launcher lo legge con `cliphist list`.

## File
| File | Ruolo |
|---|---|
| `services/AppSearch.qml` | Elenco app, punteggio fuzzy, contatore d'uso, avvio |
| `services/Calculator.qml` | `qalc` con attesa di 200 ms dopo l'ultimo tasto |
| `services/Emoji.qml` | Elenco e ricerca emoji, copia |
| `services/Clipboard.qml` | `cliphist list / decode / delete` |
| `modules/launcher/SearchPill.qml` | La lente nella barra |
| `modules/launcher/LauncherPanel.qml` | Campo, modalità, tastiera |
| `modules/launcher/AppResults.qml`, `CalcResult.qml`, `EmojiResults.qml`, `ClipboardResults.qml` | Le quattro viste |
| `modules/launcher/ResultRow.qml` | Riga di un risultato |

## Comandi da terminale
```bash
qs ipc call launcher toggle       # SUPER+Spazio
qs ipc call launcher clipboard    # SUPER+SHIFT+V
qs ipc call launcher open "=2+2"  # con un testo già scritto
```

## Screenshot (`@`, `ScreenshotResults.qml`, servizio `ScreenshotGallery`)
Griglia di miniature 16:9 della cartella `~/Pictures/Screenshots` (solo immagini; i video no). Frecce per muoversi,
`Invio` copia l'immagine negli appunti, `Ctrl+Invio` (o Ctrl+clic) la apre col visualizzatore, `Maiusc+Canc` la sposta
nel **cestino** (`gio trash`, si recupera). Una miniatura si può anche **trascinare** in un'app come file.
La lista si rilegge entrando nella modalità e dopo ogni nuovo screenshot, non di continuo.

![Screenshot nel launcher](../screenshot/launcher-screenshot.png)
