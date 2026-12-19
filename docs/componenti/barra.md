# Barra (`modules/bar/`)

## Cosa fa
Una barra in alto **su ogni monitor**, fatta di pill separate che "galleggiano" sullo sfondo:

| Posizione | Pill | Interazione |
|---|---|---|
| sinistra | **Angolo dei temi** (`ThemePill`): vedi [temi.md](temi.md) | clic = pannello personaggi e sfondi, rotellina = cambia personaggio |
| sinistra | **Workspace** (`WorkspacesPill` + `WorkspaceSlot`) | clic = vai al workspace; rotellina su = successivo, giù = precedente (non ricomincia dal fondo; in su, dopo l'ultimo workspace con finestre, ne crea **uno** nuovo) |
| centro | **Lente** (`SearchPill`): vedi [launcher.md](launcher.md) | clic = launcher |
| centro | **Musica** (`MediaPill`): vedi [musica.md](musica.md) | clic, rotellina, clic centrale |
| destra | **Tray** e **indicatori** (rete, Bluetooth, volume, luminosità, batteria): vedi [indicatori.md](indicatori.md); si espandono nei [quick settings](quicksettings.md) | rotellina, clic |
| destra | **Ora e data** (`ClockPill`) | clic = calendario |
| destra (in fondo) | **Campanella** (`NotificationPill`): vedi [notifiche.md](notifiche.md) | clic = centro notifiche, clic destro = Non disturbare |

## File
| File | Ruolo |
|---|---|
| `BarWindow.qml` | La finestra (`PanelWindow`) ancorata in alto, trasparente, con `exclusiveZone` |
| `Bar.qml` | Il contenuto: tre gruppi di pill. Separato dalla finestra per poterlo spostare in Fase 3 |
| `../themes/ThemePill.qml` | Pill del personaggio (angolo dei temi): "pop" al cambio, rotellina |
| `WorkspacesPill.qml` | Pallini dei workspace e indicatore dell'attivo (effetto "bruco") |
| `WorkspaceSlot.qml` | Un singolo workspace |
| `ClockPill.qml` | Data e ora |

Componenti generici usati: `components/Pill.qml`, `StateLayer.qml`, `StyledText.qml`, `CharacterAvatar.qml`, `MaterialShape.qml`.

## Da dove prende i dati
- Workspace: `services/Workspaces.qml` (modulo nativo `Quickshell.Hyprland`, aggiornato a eventi).
- Personaggio: `common/Characters.qml`. Ora: `SystemClock` di Quickshell (si aggiorna una volta al minuto).

## Come funziona l'indicatore "a bruco"
L'indicatore del workspace attivo ha due bordi, `leftEdge` e `rightEdge`, ognuno con la sua animazione.
Andando a destra il bordo destro usa la molla veloce e il sinistro quella lenta: la pillola prima si allunga, poi
"raggiunge" la nuova posizione. Al contrario andando a sinistra.

## Scroll veloce senza passi persi
Ogni tacca della rotellina vale 120; scorrendo veloce un singolo evento può valerne 2 o 3, e gli eventi arrivano
prima che Hyprland confermi il cambio. Per questo `WorkspacesPill` consuma tutte le tacche accumulate e calcola la
destinazione a partire dall'ultima richiesta inviata (`_pendingId`), non dal workspace attivo, che è ancora "vecchio".

## Come personalizzarlo
- **Spazio tra barra e finestre:** `Theme.bar.exclusiveZone` (altezza della barra meno `spacing.md`). Hyprland aggiunge sotto il suo `gaps_out` (20 px); il valore sottratto deve restare minore di `gaps_out`, altrimenti le finestre toccherebbero le pill.
- **Altezza della barra:** `config/settings.json` → `"bar": { "height": 44 }` (si applica al volo).
- **Ora 12/24h:** `"clock": { "use24h": false }`.
- **Numero minimo di workspace mostrati:** `minShown` in `services/Workspaces.qml`.
- **Fin dove arriva la rotellina:** `scrollLimit` in `services/Workspaces.qml` (ultimo occupato + 1, almeno `minShown`).
- **Formato della data:** `ClockPill.qml`, stringa `"ddd d MMM"` (formati Qt: https://doc.qt.io/qt-6/qml-qtqml-qt.html#formatDateTime-method).

## Pill al centro e pannelli
Lente e musica svaniscono mentre è aperto un pannello che arriva al centro (temi, quick settings, calendario,
notifiche; la musica anche col launcher). Non ricevono clic finché sono nascoste.

## Icone delle app nei workspace
Un workspace con finestre mostra le icone delle sue app al posto del pallino: al massimo 2 (`Theme.bar.appIcons`),
diverse fra loro, nell'ordine di Hyprland. Quello attivo mostra il numero e le icone. Vuoto = pallino come prima.

- L'app si riconosce dall'`appId` Wayland della finestra (o dalla classe di Hyprland) e l'icona dal suo file
  `.desktop` (`DesktopEntries.heuristicLookup`); senza icona compare una finestra generica.
- Gli slot hanno larghezze diverse: `WorkspacesPill` calcola larghezze e posizioni dalle destinazioni (non dai
  valori animati), così la pillola dell'attivo e gli slot arrivano insieme, con l'effetto "bruco" di sempre.
- Tutto a eventi (Hyprland segnala finestre aperte, chiuse e spostate): nessun costo a riposo.

![Workspace con le icone](../screenshot/workspace-icone.png)

## Workspace speciale (`SpecialWorkspacePill.qml`)
A destra dei workspace. **Non esiste** finché il workspace speciale (scratchpad, `SUPER+S`; ci mandi una finestra con
`SUPER+SHIFT+S`) è vuoto e chiuso (aperto ma vuoto si vede, con la sola stellina); appena contiene una finestra compare con una stellina e le icone delle sue app (al massimo
`Theme.bar.appIcons`). Mentre è aperto su quello schermo si colora (`primaryContainer`). Clic = mostra/nasconde.

Dati in `Workspaces`: `specialOccupied` (workspace con id negativo e finestre) e `shownSpecial` (quale è aperto su ogni
monitor), aggiornato dall'evento `activespecial` di Hyprland.

![Workspace speciale](../screenshot/barra-workspace-speciale.png)

## Indicatore privacy del microfono (`PrivacyPill.qml`)
Prima del vassoio. **Compare solo mentre un'app usa il microfono**, come su Android e iOS: icona arancio e nome
dell'app (o "2 app" se sono di più). Se il microfono è silenziato l'icona diventa barrata: l'app lo tiene aperto ma
non sente nulla. Clic = pannello Audio.

Dati in `Audio.micUsers`: nodi PipeWire di tipo `AudioInStream` (stream di cattura), esclusi quelli che catturano
l'uscita (monitor) e quelli della shell. IPC: `qs ipc call audio micUsers`.

![Privacy microfono](../screenshot/barra-privacy-microfono.png)
