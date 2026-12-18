# Schermata di accesso (SDDM)

All'accensione del PC, al posto del login da terminale, compare una schermata nello stile della shell: è lo
stesso aspetto del blocco schermo (sfondo sfocato, orologio grande, foto profilo nella forma scelta, campo
password a pillola, personaggio in basso a destra), con in più la sessione da avviare e i pulsanti di
alimentazione.

![Schermata di accesso](../screenshot/accesso-sddm.png)

| Dove | Cosa |
|---|---|
| Centro | foto, nome, campo password. **Invio** = accedi, **Esc** = cancella. Password sbagliata: il campo scuote e compare "Password errata". Con Bloc Maiusc attivo compare un avviso. |
| In alto a destra | Sospendi, Riavvia, Spegni. Al passaggio del mouse (o con **Tab**) il cerchio si allarga e mostra il nome. Riavvia e Spegni chiedono conferma: il primo clic li fa diventare rossi ("Conferma?") per 4 s. |
| In basso a sinistra | sessione da avviare (Hyprland / Hyprland con uwsm): clic o **F10** per cambiarla. SDDM ricorda l'ultima usata. |
| In basso a destra | il personaggio attivo nella shell. |

Con più utenti compaiono due frecce ai lati del nome.

## Colori, sfondo e foto restano allineati alla shell
SDDM gira come utente `sddm` e non può leggere la tua home (è privata). Per questo il tema installato è una
**copia**: `scripts/sync-sddm-theme.sh` copia i file QML di `sddm/` in `/usr/share/sddm/themes/sanrio-shell/`
e ci scrive:
- `Colors.qml`: i colori della palette attiva (stesso personaggio e stesso chiaro/scuro della shell);
- `assets/background.jpg` (sfondo), `assets/face.png` (`~/.face`), `assets/character.png` (personaggio).

La shell lo lancia da sola (servizio `services/SddmSync.qml`) 3 s dopo ogni cambio di personaggio, chiaro/scuro,
sfondo, forma o foto profilo. Perciò la cartella del tema appartiene al tuo utente (vedi installazione): così
non serve `sudo` a ogni cambio. Se il tema non è installato, il servizio non fa nulla.

## Installazione (una volta sola)
```bash
sudo pacman -S --needed sddm xorg-server
sudo install -d -o "$USER" -g "$USER" /usr/share/sddm/themes/sanrio-shell
~/.config/quickshell/scripts/sync-sddm-theme.sh
sudo mkdir -p /etc/sddm.conf.d
printf '[Theme]\nCurrent=sanrio-shell\n' | sudo tee /etc/sddm.conf.d/10-theme.conf
sudo localectl set-x11-keymap it
sudo systemctl enable sddm
```
- `xorg-server`: il greeter di SDDM usa X11 per disegnarsi (solo la schermata di accesso; Hyprland resta Wayland).
- `localectl set-x11-keymap it`: senza, la tastiera della schermata di accesso sarebbe americana e la password
  potrebbe non entrare.

**Prova prima di riavviare** (apre la schermata in una finestra, senza accedere davvero):
```bash
sddm-greeter-qt6 --test-mode --theme /usr/share/sddm/themes/sanrio-shell
```

## Se qualcosa va storto all'avvio
`Ctrl + Alt + F3` → login da terminale → `sudo systemctl disable sddm` → `reboot`: si torna al login di prima.

## Anteprima durante lo sviluppo (senza SDDM)
`sddm/preview/Preview.qml` finge gli oggetti di SDDM (la password "giusta" è `ok`):
```bash
scripts/sync-sddm-theme.sh /tmp/prova-tema     # la cartella deve esistere
qml6 sddm/preview/Preview.qml -- /tmp/prova-tema            # finestra interattiva
qml6 sddm/preview/Preview.qml -- /tmp/prova-tema foto.png   # salva un'immagine ed esce
```
Con `QT_QPA_PLATFORM=offscreen` sfocatura e maschere non vengono disegnate (renderer software): usare una finestra vera.

## File
| File | Ruolo |
|---|---|
| `sddm/Main.qml` | schermata: utenti, sessioni, accesso, disposizione |
| `sddm/Theme.qml`, `Colors.qml` | token (copiati da `common/Theme.qml` e `Motion.qml`) e colori |
| `sddm/Background.qml`, `LoginClock.qml`, `Avatar.qml`, `UserName.qml`, `PasswordField.qml`, `Chip.qml` | parti uguali al blocco schermo |
| `sddm/PowerButton.qml`, `SessionChip.qml`, `CharacterBadge.qml` | alimentazione, sessione, personaggio |
| `scripts/sync-sddm-theme.sh` | copia e generazione di colori e immagini |
| `services/SddmSync.qml` | risincronizza dopo i cambi |

Il tema non può importare i componenti della shell (`qs.*` esiste solo dentro Quickshell): alcuni sono copiati
in versione ridotta (`Icon`, `MaterialShape`, `SpatialAnim`, `EffectAnim`).
