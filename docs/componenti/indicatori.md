# Indicatori di sistema e system tray (`modules/bar/`)

## Cosa fa
A destra nella barra, prima dell'orologio:

| Pill | Contenuto | Interazione |
|---|---|---|
| **Tray** (`TrayPill`) | Icone delle app in background (StatusNotifierItem). Nascosta se non ce ne sono | sinistro = azione dell'app · destro = menu · centrale = azione secondaria · rotellina = inoltrata all'app |
| **Stato** (`StatusPill`) | Volume, luminosità, batteria | rotellina su volume/luminosità = ±5% · clic sul volume = muto |

Dettagli simpatici: l'icona fa un piccolo "pop" quando cambia (es. volume → muto), quella del volume è piena quando
l'audio è attivo e vuota quando è muto, la batteria "respira" lentamente in carica e diventa rossa sotto il 15%.

## File
| File | Ruolo |
|---|---|
| `modules/bar/StatusPill.qml` | Pill degli indicatori |
| `modules/bar/BatteryIndicator.qml` | Icona + percentuale della batteria |
| `modules/bar/TrayPill.qml`, `TrayItem.qml` | Tray e singola icona |
| `modules/bar/TrayMenu.qml`, `TrayMenuEntry.qml` | Menu M3 delle app (al posto del menu Qt grezzo), con sottomenu |
| `components/StatusIcon.qml` | Icona cliccabile/scorribile generica |
| `services/Audio.qml` | Pipewire nativo: volume, muto, microfono |
| `services/Brightness.qml` | brightnessctl + eventi udev |
| `services/Battery.qml` | UPower nativo |
| `services/PowerProfile.qml` | power-profiles-daemon nativo (usato in Fase 5) |

## Da dove arrivano i dati (tutto a eventi, niente polling)
| Dato | Fonte | Come si accorge dei cambiamenti |
|---|---|---|
| Volume/muto | `Quickshell.Services.Pipewire` | eventi Pipewire |
| Luminosità | `brightnessctl -m info` | `udevadm monitor --subsystem-match=backlight`: il kernel annuncia ogni cambio, anche dai tasti o dal firmware |
| Batteria | `Quickshell.Services.UPower` | segnali D-Bus di UPower |
| Profilo energetico | `Quickshell.Services.UPower` (`PowerProfiles`) | segnali D-Bus di power-profiles-daemon |
| Tray | `Quickshell.Services.SystemTray` | protocollo StatusNotifierItem (D-Bus) |

## Il menu della tray
Le voci arrivano dall'app via D-Bus (DBusMenu); `QsMenuOpener` le trasforma in un elenco. Ogni voce può essere
separatore, normale, casella, radio o sottomenu. I sottomenu si aprono nello stesso riquadro, con "Indietro" in cima.
Il menu si chiude:
- quando il mouse **esce** dal menu (dopo 350 ms: se rientri in tempo resta aperto);
- se il mouse **non ci entra** entro 1,5 s dall'apertura;
- riclicando la stessa icona, scegliendo una voce, con Esc o cliccando fuori.
I tempi sono `Motion.menuLeaveDelay` e `Motion.menuReachDelay`.
Le icone delle voci vengono dal tema **Breeze** (`//@ pragma IconTheme breeze` in `shell.qml`).

## Comandi da terminale
```bash
qs ipc call audio up|down|mute|micMute|get
qs ipc call brightness up|down|get
qs ipc call battery get
qs ipc call power get|set <power-saver|balanced|performance>|cycle
```

## Come personalizzarlo
- **Passo di volume/luminosità:** `step` in `services/Audio.qml` e `services/Brightness.qml`.
- **Volume massimo:** `maxVolume` in `Audio.qml` (1.0 = 100%).
- **Soglia "batteria scarica":** `low` in `services/Battery.qml`.
- **Tema delle icone della tray:** pragma `IconTheme` in `shell.qml` (temi installati in `/usr/share/icons/`).
