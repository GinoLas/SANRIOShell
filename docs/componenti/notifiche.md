# Notifiche (`modules/notifications/`)

## Cosa fa
La shell è il **server delle notifiche** del sistema (`org.freedesktop.Notifications`): ogni programma che manda una
notifica (browser, chat, `notify-send`…) la manda a lei.

### Toast
- Compaiono in **alto a destra**, subito sotto la barra, sul monitor col focus; entrano scivolando da destra.
- Contengono: icona dell'app (o l'immagine allegata, es. la foto di chi scrive), app e ora, titolo, testo con
  formattazione semplice e link, **pulsanti delle azioni**, **"Rispondi"** se l'app supporta la risposta in linea.
- **Durata in base all'urgenza:** bassa 4 s, normale 6,5 s (o quella chiesta dall'app), **critica: resta finché non
  la chiudi** (bordo rosso). Il tempo si ferma mentre il mouse è sopra o stai scrivendo una risposta.
- **Chiusura:** ✕, oppure **trascinala di lato** (swipe) oltre un terzo della larghezza. Gli altri toast risalgono
  con la molla.
- **Clic sul testo** = azione predefinita dell'app (di solito: apri la conversazione/pagina).
- Al massimo 4 toast insieme; quelli in eccesso restano solo nel centro notifiche.
- Un toast scaduto **non** cancella la notifica: resta nel centro. ✕ e swipe invece la cancellano.

### Centro notifiche (`SUPER + N`, clic sulla campanella)
Si espande dalla **campanella** all'estrema destra della barra.
- Interruttore **Non disturbare**: i toast non compaiono (tranne le notifiche **critiche**), ma tutto finisce comunque
  nella cronologia. È lo stesso interruttore del riquadro nei quick settings.
- **Cronologia raggruppata per app** (l'app con la notifica più recente in alto). Ogni gruppo: intestazione con icona,
  nome e numero, pulsante per cancellare il gruppo; mostra 3 notifiche e "Mostra altre N".
- **Cancella tutto** nell'intestazione.
- Con il centro aperto i nuovi arrivi vanno direttamente nell'elenco, senza toast.

### Campanella
Vuota a riposo; **piena e colorata con il numero** delle notifiche arrivate da quando hai aperto il centro l'ultima
volta; **barrata** con Non disturbare. **Clic destro** = Non disturbare on/off.

## File
| File | Ruolo |
|---|---|
| `services/NotificationService.qml` | `NotificationServer`, cronologia, toast, gruppi, non lette, ora relativa, Non disturbare |
| `modules/notifications/NotificationPopups.qml` | Finestra dei toast (layer Overlay, maschera di input sui toast) |
| `modules/notifications/NotificationToast.qml` | Un toast: entrata/uscita, timer, swipe |
| `modules/notifications/NotificationCard.qml` | Contenuto di una notifica (toast e centro) |
| `modules/notifications/NotificationIcon.qml` | Immagine allegata / icona dell'app / campanella |
| `modules/notifications/NotificationPill.qml` | Campanella nella barra |
| `modules/notifications/NotificationCenter.qml`, `NotificationGroup.qml` | Centro notifiche |

## Disattivare mako (o un altro demone)
**Già fatto (13/12):** `mako` è stato fermato e "mascherato".

Un solo programma alla volta può essere il server delle notifiche. Su questo sistema `mako` non parte al login: viene
avviato da D-Bus la prima volta che arriva una notifica. Siccome la shell parte prima, di solito vince lei; per
esserne sicuri:
```bash
systemctl --user mask --now mako.service
```
(`--now` lo ferma subito, `mask` impedisce a D-Bus di riavviarlo. Per tornare indietro: `systemctl --user unmask mako.service`.)
Se il nome è occupato, la shell lo scrive nel log e lo prende da sola appena si libera.

## Comandi da terminale
```bash
qs ipc call notifications toggle | clear | get
qs ipc call dnd toggle
notify-send "Titolo" "Testo"                        # prova
notify-send -u critical "Batteria" "Collega il caricatore"
notify-send -A "ok=Va bene" -A "no=Annulla" "Domanda" "Con azioni"
```

## Personalizzare
`Theme.notifications` (larghezza, dimensione icone, righe di testo, toast visibili, notifiche per gruppo, soglia
dello swipe), `Motion.toastLowTimeout` / `toastNormalTimeout`.
