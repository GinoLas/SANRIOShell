# Menu della shell — impostazioni (Fase 9)

`SUPER + ,` (oppure ⚙ nei quick settings) apre una finestra flottante e centrata (regola in `shell.lua`).
A sinistra le sezioni, a destra il contenuto. Tutto è salvato in `config/settings.json` e applicato subito.
**Tastiera:** Esc chiude; `Ctrl+PagGiù` / `Ctrl+Tab` sezione successiva, `Ctrl+PagSu` precedente.

| Sezione | Cosa si regola |
|---|---|
| **Account** | Foto profilo: "Cambia foto" → scegli un'immagine (sfoglia `~/Pictures` e sottocartelle) → **ritaglio**: trascina per scegliere la parte, rotellina o cursore per ingrandire → "Salva". La foto precedente va in `~/.face.bak`. "Rimuovi" torna all'iniziale. **Forma**: cerchio, quadrato arrotondato, biscotto 9/12, fiore, quadrifoglio (vale ovunque compaia la foto) |
| **Aspetto** | Modalità colori Auto/Chiara/Scura · formato ora 24/12 · sfondo (immagine scelta o del personaggio; scelta dell'immagine nell'angolo dei temi) · luce notturna e temperatura |
| **Personaggio** | La griglia dei personaggi con l'**anteprima della palette** (quattro pallini: primary, secondary, tertiary, container) |
| **Barra** | Altezza delle pill (36–56 px) · quali elementi mostrare (workspace, lente, musica, tray, stato, campanella) |
| **Desktop** | Widget dei workspace vuoti (generale, orologio, meteo, musica, posizioni) · orologio (stile Pixel/una riga/classico, dimensione, colore, font, data) · santino (immagine, forma) · ripristino di posizioni e dimensioni |
| **Notifiche** | Non disturbare · durata dei toast (3–15 s) · cancella la cronologia |
| **Animazioni** | "Riduci animazioni" + anteprima che rimbalza |
| **Info** | Versioni (shell, Quickshell, Hyprland, kernel), percorsi di configurazione e documentazione |

## Scelte e limiti
- **Selettore di sistema:** non usato, vedi `DIPENDENZE.md` (il portale richiede un programma che resti collegato).
  Il selettore interno fa la stessa cosa per le immagini.
- **Posizione della barra:** solo in alto. Tutti i pannelli nascono dalle pill e si espandono verso il basso; una
  barra in basso richiederebbe di rifare l'espansione in tutte le direzioni. Rimandato (vedi DIARIO).
- La griglia di `~/Pictures/Propics` nei quick settings (clic sulla foto) resta: è la scelta rapida; "Altre opzioni"
  porta qui.

## Sfondo gestito dalla shell
`modules/background/Background.qml`: una finestra per monitor sotto tutte le altre; al cambio d'immagine la nuova
entra in dissolvenza con un leggero zoom indietro (`Motion.wallpaperDuration`). L'immagine segue le impostazioni
(`Wallpaper.current`). hyprpaper non serve più: vedi `DIPENDENZE.md` per disattivarlo.

## Comandi da terminale
```bash
qs ipc call settings toggle            # SUPER+,
qs ipc call settings open appearance   # account, appearance, character, bar, notifications, motion, info
qs ipc call settings close
```

## File
| File | Ruolo |
|---|---|
| `modules/settings/SettingsWindow.qml` | finestra, navigazione da tastiera, caricamento della sezione |
| `modules/settings/SettingsNav.qml` | barra laterale |
| `modules/settings/*Section.qml` | le sette sezioni |
| `modules/settings/SettingsCard.qml`, `SettingRow.qml`, `SectionTitle.qml` | mattoni delle sezioni |
| `modules/settings/ImagePicker.qml`, `AvatarCropper.qml` | scelta e ritaglio della foto |
| `components/SegmentedButtons.qml`, `PaletteSwatch.qml`, `UserAvatar.qml` (forme) | componenti riusabili |
| `services/SystemInfo.qml` | versioni per la sezione Info |
| `modules/background/Background.qml` | sfondo del desktop |

## Ora automatica e fuso orario (sezione Aspetto → Ora)
`services/DateTime.qml` legge `timedatectl show` e cambia le impostazioni del **sistema** con `timedatectl set-ntp` e
`set-timezone`. Sono operazioni da amministratore: la password la chiede l'agente polkit della shell
(`PolkitDialog`). Annullare la richiesta non mostra errori.

- **Ora automatica** = systemd-timesyncd. Con Windows sullo stesso PC serve: Windows scrive l'ora locale
  nell'orologio del PC e Linux, che lo legge come UTC, si ritrovava un'ora avanti.
- **Fuso orario:** ricerca per parole ("new york", "rome"). Dopo il cambio la shell confronta lo scarto dall'UTC
  del sistema (`date +%z`) con quello che vede il suo motore JavaScript: se non coincidono ricarica la
  configurazione, così l'orologio si aggiorna senza riavviare.
