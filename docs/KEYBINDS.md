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
| Launcher | `SUPER + Spazio` | 7 | — |
| Quick settings | `SUPER + A` | 5 | — |
| Centro notifiche | `SUPER + N` | 6 | — |
| Pill musica | `SUPER + SHIFT + M` | 4 | — |
| Pannello Wi-Fi | `SUPER + W` | 5 | — |
| Pannello Bluetooth | `SUPER + B` | 5 | — |
| Menu della shell | `SUPER + ,` | 9 | — |
| Cambia personaggio | `SUPER + .` | 9 | — |
| Menu sessione | `SUPER + Esc` | 8 | — |
| Blocca schermo | `SUPER + L` | 8 | — |
| Cronologia appunti | `SUPER + SHIFT + V` | 7 | — |
| Chiudi pannello | `Esc` | 3 | — |

## Mouse (Fase 1)

| Dove | Azione | Effetto |
|---|---|---|
| Icona del personaggio | clic | personaggio successivo |
| Pill dei workspace | clic su un pallino | vai a quel workspace |
| Pill dei workspace | rotellina su / giù | workspace successivo / precedente |
