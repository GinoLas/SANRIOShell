# Dipendenze

Versioni rilevate il 2026-12-13 (Fase 0):

| Componente | Versione |
|---|---|
| Quickshell | 0.3.2 (pacchetto `quickshell`, repo `extra`) |
| Hyprland | 0.57.2 (config in Lua) |
| Qt | 6.12.0 (`qt6-base`, `qt6-declarative`) |
| matugen (da installare) | 4.2.0 (repo `extra`) |
| curl | già installato (meteo: Open-Meteo, senza chiave) |

La documentazione di riferimento è quella di **Quickshell 0.3.x** (https://quickshell.org/docs/) e del wiki Hyprland (https://wiki.hypr.land/).

## Comando unico per installare ciò che manca

```bash
sudo pacman -S --needed matugen cliphist hyprsunset jq imagemagick xdg-desktop-portal-hyprland
yay -S --needed ttf-roboto-flex ttf-material-symbols-variable-git
```

## Elenco completo

| Pacchetto | Fonte | Stato | A cosa serve | Fase |
|---|---|---|---|---|
| `quickshell` | extra | ✅ | Il motore della shell (comando `qs`) | 0 |
| `qt6-svg`, `qt6-imageformats`, `qt6-5compat`, `qt6-wayland`, `qt6-shadertools`, `qt6-multimedia` | extra | ✅ | Moduli Qt usati da Quickshell (SVG, formati immagine, effetti) | 0 |
| `matugen` | extra | ❌ **da installare** | Genera la palette Material 3 dal colore seme del personaggio | 1 |
| `jq` | extra | ❌ **da installare** | Lettura di `characters.json` negli script `scripts/` | 1 |
| `ttf-roboto-flex` | AUR | ❌ **da installare** | Font principale (variabile) | 1 |
| `ttf-material-symbols-variable-git` | AUR | ❌ **da installare** | Font delle icone *Material Symbols Rounded* (variabile, asse FILL) | 1 |
| `brightnessctl` | extra | ✅ | Regolazione luminosità dello schermo | 2 |
| `pipewire`, `wireplumber` | extra | ✅ | Audio (letto dal modulo nativo `Quickshell.Services.Pipewire`) | 2 |
| `upower` | extra | ✅ | Batteria (modulo nativo `Quickshell.Services.UPower`) | 2 |
| `power-profiles-daemon` | extra | ✅ | Profili energetici | 2, 5 |
| `asusctl`, `rog-control-center` | extra | ✅ | Funzioni specifiche ASUS ROG | 2, 5 |
| `playerctl` | extra | ✅ | Usato dai keybind multimediali già presenti in `hyprland.lua` (la shell usa Mpris nativo) | 4 |
| `networkmanager` | extra | ✅ | Wi-Fi (modulo nativo `Quickshell.Networking`) | 5 |
| `bluez`, `bluez-utils` | extra | ✅ | Bluetooth (modulo nativo `Quickshell.Bluetooth`) | 5 |
| `hyprsunset` | extra | ❌ **da installare** | Luce notturna | 5 |
| `libnotify` | extra | ✅ | `notify-send`, per provare le notifiche | 6 |
| `libqalculate` | extra | ✅ | Calcolatrice del launcher (`qalc`) | 7 |
| `wl-clipboard` | extra | ✅ | Copia/incolla da riga di comando (`wl-copy`) | 7 |
| `cliphist` | extra | ❌ **da installare** | Cronologia degli appunti | 7 |
| `noto-fonts-emoji` | extra | ✅ | Emoji nel launcher | 7 |
| `pam` | core | ✅ | Autenticazione della lockscreen (modulo `Quickshell.Services.Pam`) | 8 |
| `hypridle` | extra | ✅ | Blocco dopo inattività / prima della sospensione | 8 |
| `xdg-desktop-portal`, `xdg-desktop-portal-gtk` | extra | ✅ | Selettore file di sistema: **non usato** (vedi note Fase 9) | 9 |
| `xdg-desktop-portal-hyprland` | extra | ✅ | Portale ufficiale per Hyprland (condivisione schermo, ecc.). Non strettamente necessario alla shell, ma su Hyprland andrebbe sempre installato | 9 |
| `xdg-user-dirs` | extra | ✅ | Trova la cartella Immagini (`xdg-user-dir PICTURES`) | 9 |
| `imagemagick` | extra | ✅ | Ritaglio quadrato della foto profilo prima di salvarla in `~/.face` | 9 |
| `grim`, `slurp` | extra | ✅ | Screenshot (usati per la verifica delle fasi) | tutte |
| `git` | extra | ✅ | Versionamento del progetto | 0 |

## Note emerse in Fase 2

- **`udevadm`** (parte di `systemd`, già presente) serve al servizio luminosità per ricevere gli eventi del kernel.
- **Tema icone Breeze** (`breeze-icons`, già installato) usato per le icone dei menu della tray.
- `powerprofilesctl` da terminale non funziona (manca il modulo Python `gi`, pacchetto `python-gobject`).
  **Alla shell non serve** (parla direttamente via D-Bus); se vuoi il comando: `sudo pacman -S python-gobject`.

## Moduli nativi di Quickshell disponibili (0.3.2)

Presenti in `/usr/lib/qt6/qml/Quickshell/`: `Hyprland`, `Io`, `Wayland` (layer shell, session lock, idle, screencopy…),
`Widgets`, `Bluetooth`, `Networking`, `DBusMenu`, `Services.{Pipewire, Mpris, Notifications, Pam, Polkit, SystemTray, UPower, Greetd}`.
Grazie a `Networking` e `Bluetooth` **non servirà fare parsing di `nmcli`/`bluetoothctl`**.

## Note emerse in Fase 5

- **`bluetooth.service` è installato (bluez 5.88) ma spento e disabilitato.** Senza, il Bluetooth non funziona
  (né nella shell né altrove). Comando: `sudo systemctl enable --now bluetooth.service`.
  Finché è spento, il log della shell mostra un avviso `Failed to create DBusObjectManagerInterface for "org.bluez"`.
  **Dopo averlo attivato va riavviata la shell**: il modulo Bluetooth di Quickshell si collega a BlueZ solo all'avvio
  e non riprova se il servizio compare dopo (verificato). Al prossimo login parte da solo, quindi nessun problema.
- **Fuso orario di sistema non configurato:** `/etc/localtime` punta a `/usr/share/zoneinfo/Area/Location`
  (un segnaposto rimasto dall'installazione), quindi Qt avvisa "Unable to determine system time zone".
  Comando: `sudo timedatectl set-timezone Europe/Rome` (o il tuo fuso).
- `hyprsunset` (luce notturna), `NetworkManager` e i moduli nativi `Networking`/`Bluetooth`: già presenti.

## Note emerse in Fase 7

- `cliphist` ora è installato ✅. Il registratore `wl-paste --watch cliphist store` parte da `shell.lua` al login.
- `qalc` usa la lingua del sistema: "of" non è capito (`15% * 80` sì).
- Le emoji si generano dal font **Noto Color Emoji** (già installato) con `scripts/generate-emoji.py`: niente download.
- `wtype` **non** installato: il launcher copia negli appunti ma non può incollare da sé. Facoltativo:
  `sudo pacman -S wtype` (non usato per ora).

## Note emerse in Fase 8

- `hypridle` era installato ma non avviato: ora parte da `shell.lua`. Config nuova in `~/.config/hypr/hypridle.conf`
  (prima non esisteva, quindi niente backup). Il servizio utente `hypridle.service` resta disattivato (non serve).
- `hyprlock` resta installato e non viene più usato dalla shell (puoi tenerlo come riserva).
- Il blocco usa PAM con `config/pam/lockscreen` (solo `pam_unix`): nessun file in `/etc` da modificare.

## Note emerse in Fase 9

- **Selettore file di sistema (portale XDG):** il portale manda la risposta solo al processo che ha fatto la
  richiesta e annulla la richiesta se quel processo se ne va. Da QML e da script con `gdbus` non si riesce a tenere
  aperta la conversazione (verificato: `gdbus call` esce subito → richiesta annullata). Il `FileDialog` di Qt con
  `QT_QPA_PLATFORMTHEME=xdgdesktopportal` non ha aperto nulla. Si usa quindi l'alternativa prevista: un selettore
  interno che sfoglia `xdg-user-dir PICTURES` e le sottocartelle. Per il portale servirebbe `python-gobject`
  (facoltativo, non installato): `sudo pacman -S python-gobject`.
- **hyprpaper:** lo sfondo ora lo disegna la shell. hyprpaper è ancora avviato da `hyprland.lua` (riga
  `hl.exec_cmd("hyprpaper")` nell'autostart): non serve più e occupa memoria. Per disattivarlo commenta quella riga
  (`-- hl.exec_cmd("hyprpaper")`); `~/.config/hypr/hyprpaper.conf` può restare. Finché è attivo non dà fastidio:
  la shell disegna lo sfondo sul livello "Bottom", sopra quello di hyprpaper.

## Facoltativo: registrazione dello schermo

| Pacchetto | A cosa serve |
|---|---|
| `wf-recorder` | Registrare lo schermo (video) dalla selezione dello screenshot. Senza, ci sono solo le foto. |

```bash
sudo pacman -S wf-recorder
```
Non serve riavviare nulla a mano: la shell controlla all'avvio se c'è (oppure ricaricala).

## Facoltativo: schermata di accesso SDDM

| Pacchetto | A cosa serve |
|---|---|
| `sddm` | Schermata di accesso all'accensione nello stile della shell (tema in `sddm/`). |
| `xorg-server` | Il greeter di SDDM si disegna con X11 (solo la schermata di accesso). |

Comandi completi (installazione, tema, tastiera italiana): [componenti/accesso.md](componenti/accesso.md).
