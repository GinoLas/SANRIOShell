# Scorciatoie da tastiera

Definite in `~/.config/hypr/shell.lua` (mai in `hyprland.lua`). Ogni scorciatoia chiama la shell con
`qs -p ~/.config/quickshell ipc call <target> <funzione>`.

## Conflitti trovati in Fase 0

`hyprctl binds` e `hyprland.lua` mostrano che due tasti proposti sono già occupati:

| Tasto | Uso attuale in `hyprland.lua` | Proposta |
|---|---|---|
| `SUPER + M` | Esce da Hyprland (`hyprshutdown`) | Pill musica su **`SUPER + SHIFT + M`** (confermato) |
| `SUPER + V` | Finestra flottante on/off | Appunti su **`SUPER + SHIFT + V`** (confermato) |

In alternativa puoi togliere tu quelle due righe da `hyprland.lua` (l'uscita da Hyprland sarà comunque nel menu sessione) e usare i tasti originali.

Nota: i tasti multimediali `XF86Audio*` / `XF86MonBrightness*` sono già definiti in `hyprland.lua` (wpctl/brightnessctl). Vanno bene così: l'OSD della Fase 2 reagisce al **cambiamento** del volume/luminosità, non al tasto, quindi funziona con quei binding esistenti.

## Tabella (si riempie fase dopo fase)

| Azione | Tasti | Fase | Stato |
|---|---|---|---|
| Launcher | `SUPER + Spazio` | 7 | ✅ |
| Quick settings | `SUPER + A` | 5 | ✅ |
| Centro notifiche | `SUPER + N` | 6 | ✅ |
| Pill musica | `SUPER + SHIFT + M` | 4 | ✅ |
| Pannello Wi-Fi | `SUPER + W` | 5 | ✅ |
| Pannello Bluetooth | `SUPER + B` | 5 | ✅ |
| Menu della shell (impostazioni) | `SUPER + ,` | 9 | ✅ |
| Angolo dei temi (personaggi e sfondi) | `SUPER + .` | 5½ | ✅ |
| Menu sessione | `SUPER + Esc` | 8 | ✅ |
| Blocca e sospendi | `SUPER + L` | 8 | ✅ |
| Blocca soltanto | `SUPER + SHIFT + L` | 8 | ✅ |
| Cronologia appunti (launcher con `;`) | `SUPER + SHIFT + V` | 7 | ✅ |
| Chiudi pannello | `Esc` | 3 | ✅ |

## Tasti multimediali (Fase 2)

Erano già in `hyprland.lua`; `shell.lua` li rimuove con `hl.unbind` e li ridefinisce (stessi comandi), così sono in un posto solo.
Funzionano anche a schermo bloccato e si ripetono tenendo premuto.

| Tasto | Comando | Effetto visibile |
|---|---|---|
| `XF86AudioRaiseVolume` / `LowerVolume` | `wpctl set-volume … 5%+/-` (max 100%) | OSD volume |
| `XF86AudioMute` | `wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle` | OSD volume (grigio) |
| `XF86AudioMicMute` | `wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle` | — |
| `XF86MonBrightnessUp` / `Down` | `brightnessctl -e4 -n2 set 5%+/-` | OSD luminosità |
| `XF86AudioPlay/Pause/Next/Prev` | `qs ipc call media playPause/next/previous`, se la shell non risponde `playerctl …` | comandano il lettore mostrato nella pill |

## Mouse (Fase 1)

| Dove | Azione | Effetto |
|---|---|---|
| Icona del personaggio | clic / rotellina | angolo dei temi / personaggio successivo-precedente |
| Pill dei workspace | clic su un pallino | vai a quel workspace |
| Pill dei workspace | rotellina su / giù | workspace successivo / precedente |
| Icona volume | rotellina / clic / clic centrale o destro | volume ±5% / pannello Suono / muto |
| Icona luminosità, batteria, sfondo della pill | clic | pannello Suono |
| Orologio | clic | calendario |
| Calendario | rotellina / ← → / Home | mese precedente-successivo / oggi |
| Pill della musica | clic / rotellina / clic centrale | pannello / cambia lettore / play-pausa |
| Pannello musica | Spazio / ← → | play-pausa / brano precedente-successivo |
| Pill di stato | clic / clic su un'icona | quick settings / pagina di quell'icona (Wi-Fi, Bluetooth, Suono) |
| Campo password Wi-Fi | Invio | connetti |
| Campanella | clic / clic destro | centro notifiche / Non disturbare |
| Launcher | ↑ ↓ Tab PagSu PagGiù / Invio / Maiusc+Canc | selezione / conferma / elimina voce degli appunti |
| Toast | clic / trascina di lato / ✕ | azione predefinita / chiudi / chiudi |
| Fuori da un pannello aperto, o sulla sua intestazione | clic | chiude il pannello |
| Icona luminosità | rotellina | luminosità ±5% |
| Icona nella tray | sinistro / destro / centrale / rotellina | azione dell'app / menu / azione secondaria / inoltrata all'app |
