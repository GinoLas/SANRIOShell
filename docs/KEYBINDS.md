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

## Scorciatoie globali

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
| Panoramica dei workspace | `SUPER + Tab` | extra | ✅ |
| Screenshot: selezione (o ferma la registrazione) | `Stamp` · `SUPER + SHIFT + P` | extra | ✅ |
| Screenshot dello schermo intero, subito | `Maiusc + Stamp` | extra | ✅ |
| Chiudi pannello / menu / impostazioni | `Esc` | 3 | ✅ |

## Dentro i pannelli e le finestre

| Dove | Tasti | Effetto |
|---|---|---|
| Launcher | scrivi · ↑ ↓ Tab PagSu PagGiù · ← → (emoji) · Invio · Maiusc+Canc | cerca · scegli · conferma · elimina voce degli appunti |
| Launcher | prefissi `=` `:` `;` | calcolatrice · emoji · appunti |
| Menu sessione | frecce/Tab · Invio/Spazio · lettere L S I R P E · Esc | scegli · conferma (2 volte per riavvia/spegni/esci) · annulla |
| Blocco schermo | scrivi · Invio · Esc | password · sblocca · cancella |
| Panoramica | ← → ↑ ↓ Tab · Invio · 1–9 · Esc | scegli workspace · vai · vai a quel numero · chiudi |
| Selezione screenshot | trascina · clic su una finestra · clic (schermo) · Invio (schermo) · Esc | regione · finestra · schermo intero · annulla |
| Richiesta password (polkit) | scrivi · Invio · Esc | password · conferma · annulla |
| Impostazioni | ↑ ↓ (o Ctrl+PagSu/PagGiù, Ctrl+Tab) · Esc | sezione precedente/successiva · chiudi |
| Pannello musica | Spazio · ← → | play-pausa · brano precedente/successivo |
| Calendario | ← → · Home | mese · oggi |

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

## Mouse

| Dove | Azione | Effetto |
|---|---|---|
| Icona del personaggio | clic / rotellina | angolo dei temi / personaggio successivo-precedente |
| Pill dei workspace | clic su un pallino | vai a quel workspace |
| Pill dei workspace | rotellina su / giù | workspace successivo / precedente |
| Icona volume | rotellina / clic / clic centrale o destro | volume ±5% / pannello Suono / muto |
| Icona luminosità, batteria, sfondo della pill | clic | pannello Suono |
| Orologio | clic | calendario (con timer pomodoro; Spazio = avvia/pausa) |
| Calendario | rotellina | mese precedente-successivo |
| Pill della musica | clic / rotellina / clic centrale | pannello / cambia lettore / play-pausa |
| Pill di stato | clic / clic su un'icona | quick settings / pagina di quell'icona (Wi-Fi, Bluetooth, Suono) |
| Campo password Wi-Fi | Invio | connetti |
| Campanella | clic / clic destro | centro notifiche / Non disturbare |
| Toast | clic / trascina di lato / ✕ | azione predefinita / chiudi / chiudi |
| Fuori da un pannello aperto, o sulla sua intestazione | clic | chiude il pannello |
| Icona luminosità | rotellina | luminosità ±5% |
| Icona nella tray | sinistro / destro / centrale / rotellina | azione dell'app / menu / azione secondaria / inoltrata all'app |
| Foto nei quick settings | clic | pagina Foto profilo (immagini di ~/Pictures/Propics) |
| Riquadro Prestazioni | clic | pagina Prestazioni; nei processi ✕ poi ✓ = chiudi |
| ⚙ / ⏻ nei quick settings | clic | impostazioni / menu sessione |
| Titolo del brano nella barra | mouse sopra | scorre se è troppo lungo |
| Uscita audio (pannello Suono) | clic | sposta l'audio; dispositivi Bluetooth "al contrario" → ricollegati come altoparlante |
