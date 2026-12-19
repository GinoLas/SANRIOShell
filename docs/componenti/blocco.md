# Blocco schermo, menu sessione, inattività (Fase 8)

## Menu sessione — `SUPER + Esc` (o ⏻ nei quick settings)
Finestra sopra tutto, sul monitor col focus: velo scuro, scheda che entra con un rimbalzo.
In alto la tua foto e "Ciao, <nome>!" con da quanto è acceso il PC; sotto sei pulsanti grandi.

| Pulsante | Lettera | Cosa fa | Conferma |
|---|---|---|---|
| Blocca | `L` | blocco schermo | — |
| Sospendi | `S` | blocca, aspetta che il blocco sia a schermo, poi `systemctl suspend` | — |
| Iberna | `I` | come sopra con `systemctl hibernate` (disattivato se logind dice che non si può) | — |
| Riavvia | `R` | `systemctl reboot` | sì |
| Spegni | `P` | `systemctl poweroff` | sì |
| Esci | `E` | esce da Hyprland | sì |

**Tastiera:** frecce o Tab per spostarsi, Invio/Spazio per scegliere, oppure direttamente la lettera.
**Conferma:** il pulsante diventa rosso con scritto "Conferma?": premi di nuovo (Invio, la lettera o clic) entro 4 s.
Esc annulla la conferma; un secondo Esc chiude il menu. Clic fuori dalla scheda = chiudi.

Il pulsante selezionato passa da cerchio a quadrato arrotondato pieno (forma e colore animati: "expressive").

## Blocco schermo — `SUPER + L` (blocca e sospende) / `SUPER + SHIFT + L` (solo blocco)
`SUPER + L` blocca e, appena il blocco è a schermo (più 1,5 s per lasciare i tasti), sospende il PC (consumo minimo; al risveglio, con un tasto o
aprendo il coperchio, trovi il blocco e scrivi la password). `SUPER + SHIFT + L` blocca senza sospendere.

Usa il protocollo Wayland `ext-session-lock` (`WlSessionLock` di Quickshell): finché è bloccato, il compositor
non mostra né dà input a nessun'altra finestra. Una superficie per **ogni monitor** (anche collegati dopo).

- Sfondo: lo stesso del desktop, sfocato e scurito; orologio grande e data; foto profilo, nome, campo password;
  il personaggio attivo in basso a destra.
- Invio = verifica con **PAM** (`config/pam/lockscreen`: solo `pam_unix`, cioè la tua password di login).
  Durante la verifica il campo è disattivato; se è sbagliata il campo "scuote" e compare il chip rosso
  "Password errata". Esc cancella quanto scritto.
- Il testo è condiviso fra i monitor: scrivi dove vuoi.
- Sblocco riuscito: il contenuto svanisce e poi il blocco viene tolto.
- Ricaricare la config della shell a schermo bloccato **non** sblocca (lo stato è in `PersistentProperties`).
- Tasti volume/luminosità/musica funzionano anche a schermo bloccato.

**Perché niente pam_faillock:** `/etc/pam.d/login` (usato da hyprlock) include `pam_faillock`, che dopo 3 errori
blocca l'account per 10 minuti: non potresti sbloccare nemmeno con la password giusta. `pam_unix` aspetta
comunque ~2 secondi dopo ogni errore.

## Inattività — hypridle (`~/.config/hypr/hypridle.conf`, avviato da shell.lua)
| Dopo | Cosa |
|---|---|
| 5 min | blocco |
| 5 min e mezzo | schermo spento (si riaccende al primo tasto) |
| 15 min | sospensione, **solo a batteria** |
| prima di ogni sospensione (anche chiudendo il coperchio) | blocco |

Video in riproduzione (Firefox, mpv…) impediscono l'inattività.

## ⚠️ Se il blocco non risponde
Il blocco è sicuro "per costruzione": se la shell si chiude mentre è bloccato, Hyprland **resta bloccato**
e mostra uno schermo rosso ("lockscreen died"). Non è un danno, ma serve un'altra TTY:

1. `Ctrl + Alt + F3` → entra con nome utente e password.
2. Se la shell è ancora viva ma non sblocca:
   `qs -p ~/.config/quickshell ipc call lock unlock`
3. Se la shell è morta: riavviala, il nuovo blocco "subentra" (grazie a `misc.allow_session_lock_restore`
   in shell.lua) e potrai sbloccare con la password:
   ```bash
   export HYPRLAND_INSTANCE_SIGNATURE=$(ls -t $XDG_RUNTIME_DIR/hypr | head -1)
   hyprctl dispatch 'hl.dsp.exec_cmd("qs -p ~/.config/quickshell -n")'
   ```
   poi di nuovo `qs -p ~/.config/quickshell ipc call lock unlock` se serve.
4. `Ctrl + Alt + F1` (o F2) per tornare a Hyprland.

## Comandi da terminale
```bash
qs ipc call session toggle    # SUPER+Esc
qs ipc call session suspend   # SUPER+L: blocca e sospende
qs ipc call lock lock         # SUPER+SHIFT+L: solo blocco
qs ipc call lock isLocked
qs ipc call lock unlock       # emergenza: sblocca senza password
```

## File
| File | Ruolo |
|---|---|
| `services/LockService.qml` | stato del blocco, PAM, errori |
| `services/Session.qml` | azioni di sessione, cosa permette logind, tempo di accensione |
| `config/pam/lockscreen` | configurazione PAM del blocco |
| `modules/lock/Lockscreen.qml`, `LockSurface.qml`, `LockContent.qml`, `LockClock.qml`, `LockPrompt.qml` | grafica del blocco |
| `modules/session/SessionMenu.qml`, `SessionCard.qml`, `SessionButton.qml` | menu sessione |

## Agente polkit (`PolkitDialog`, `PolkitCard`, `services/PolkitService.qml`)
Quando un programma chiede i permessi di amministratore (pkexec, timedatectl, gestori di pacchetti grafici…) polkit
passa la richiesta alla shell, registrata come agente con `PolkitAgent` (`Quickshell.Services.Polkit`). Compare
una scheda al centro, sopra tutto, con il velo scuro: cosa viene chiesto (testo di polkit, già tradotto), utente,
campo password. Invio conferma, Esc o clic sul velo annullano; una password errata fa scuotere il campo
(`components/Shake.qml`). La tastiera è in esclusiva finché la richiesta è aperta.

## Meteo
Sotto la data, se nel pannello meteo è scelta una località: icona, temperatura e condizione in una pillola traslucida
(bianco come l'orologio: sta sopra lo sfondo, non sulla palette). Dati da `Weather`, già aggiornati anche a blocco
attivo (dopo una sospensione si aggiornano al primo minuto).

![Meteo nel blocco](../screenshot/blocco-meteo.png)
