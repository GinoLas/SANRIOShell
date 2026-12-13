# Quick settings, Wi-Fi e Bluetooth (`modules/quicksettings/`)

## Cosa fa
Si espande dalla **pill di stato** a destra (rete · Bluetooth · volume · luminosità · batteria).
Il pannello ha più **pagine**, tutte larghe uguali; passando da una all'altra cambia solo l'altezza (con la molla)
e il contenuto compare in dissolvenza. La pagina è il nome del pannello aperto in `GlobalStates.openPanel`.

| Pagina | Come si apre | Contenuto |
|---|---|---|
| `quicksettings` | `SUPER + A`, clic sulla pill o sulla batteria | foto e nome utente, batteria, riquadri, profilo energetico, volume e luminosità |
| `wifi` | `SUPER + W`, clic sull'icona della rete, freccia del riquadro Wi-Fi | interruttore, elenco reti, password, disconnetti/dimentica |
| `bluetooth` | `SUPER + B`, clic sull'icona Bluetooth, freccia del riquadro | interruttore, associati, ricerca e associazione |
| `audio` | clic su volume/luminosità, freccia accanto al volume | la pagina Suono della Fase 3 |
| `account` | clic sulla **foto profilo** nell'intestazione (compare una matita) | foto profilo: attuale, "Rimuovi foto", immagini di `~/Pictures/Propics` |
| `performance` | riquadro **Prestazioni** (o `qs ipc call panel open performance`) | CPU con storico dell'ultimo minuto, memoria e swap, temperatura, processi più pesanti per CPU o memoria |

Nelle pagine di dettaglio la freccia ← torna ai quick settings. Clic sull'intestazione o `Esc` = chiudi.
Riclic su un'icona della pill con il pannello aperto = chiudi.

### Riquadri
Clic = accendi/spegni; la freccia `›` a destra (dove c'è) apre la pagina di dettaglio.
Spento: superficie tonale a pillola. Acceso: `primaryContainer` con angoli più squadrati e cerchio dell'icona pieno.

| Riquadro | Effetto |
|---|---|
| Wi-Fi | accende/spegne la scheda (NetworkManager) |
| Bluetooth | accende/spegne l'adattatore; se il servizio di sistema è spento apre la pagina, che lo spiega |
| Non disturbare | nasconde i toast (tranne i critici); stesso interruttore del centro notifiche |
| Luce notturna | avvia/termina `hyprsunset -t 4000` (temperatura in `settings.json`, `nightLight.temperature`) |

**Profilo energetico**: gruppo di tre pulsanti connessi (Silenzioso · Bilanciato · Prestazioni).
**Menu sessione** (pulsante ⏻ in alto): disattivato fino alla Fase 8.

### Prestazioni

`services/Performance.qml` legge `/proc` (uso della CPU, memoria, processi) e la temperatura del processore
**solo mentre i quick settings sono aperti**: ogni vista che mostra i dati incrementa `Performance.users` e lo
decrementa quando sparisce; a zero il timer si ferma. Una lettura ogni 2 s (`Motion.performanceInterval`) con un
solo comando `sh` che stampa tutto, separato da `@@`.

- **Uso della CPU:** differenza fra due letture di `/proc/stat` (tempo totale e tempo d'inattività); per ogni
  processo la differenza di `utime+stime` di `/proc/<pid>/stat`, divisa per il tempo totale di tutti i thread: i
  valori dei processi si sommano all'uso complessivo. I thread del kernel (memoria 0) sono esclusi.
- **Memoria del processo:** quella propria, da `/proc/<pid>/statm` (residente meno condivisa), come nei monitor di
  sistema. La RSS conterebbe per intero librerie e font condivisi: la shell risultava 1,3 GB perché il font delle
  icone (15 MB) è mappato centinaia di volte, una per ogni variante usata, ma in RAM c'è una volta sola.
- **Chiudere un processo:** ✕ e poi ✓ entro 4 s invia `SIGTERM` (come chiudere la finestra: il programma può
  salvare). Solo per i processi dell'utente e non per quelli essenziali (Hyprland, la shell, audio, D-Bus,
  hypridle…: elenco in `Performance.essential`).
- Le righe seguono il PID (`ScriptModel` di numeri), quindi non vengono ricreate a ogni lettura e la conferma non
  si perde quando cambia l'ordine.
- I valori cambiano a scatti, senza animazione: a 144 Hz anche le barrette che scivolano costavano CPU.

### Foto profilo
- Le immagini proposte sono quelle in **`~/Pictures/Propics`** (png, jpg, webp; la griglia si aggiorna da sola).
- Clic su un'immagine: viene **ritagliata quadrata al centro** (512×512, con ImageMagick) e salvata in **`~/.face`**,
  il percorso standard Linux che userà anche la lockscreen (Fase 8). La miniatura in uso ha anello e spunta.
- "Rimuovi foto" cancella `~/.face`: torna l'iniziale del nome.
- Da terminale: `qs ipc call user setAvatar /percorso/immagine.jpg`, `qs ipc call user removeAvatar`, `qs ipc call user get`.

### Wi-Fi
- Due sezioni: **Reti memorizzate** (la connessa in cima) e **Reti disponibili** (per segnale; "Ricerca delle reti…"
  nei primi secondi, finché la scansione non risponde). Lucchetto = protetta.
- Clic su una rete aperta o salvata → si connette. Clic su una rete protetta nuova → sotto la riga compare il campo
  **password** (Invio o "Connetti"; almeno 8 caratteri).
- Freccia ⌄ sulle reti salvate/connessa → **Disconnetti** / **Connetti** e **Dimentica**.
- Se la connessione fallisce, la riga mostra il motivo in rosso (es. "Password errata o mancante").
- La ricerca delle reti è attiva **solo** mentre la pagina è aperta (consuma batteria).

### Bluetooth
- La **ricerca** parte da sola quando apri la pagina e si ferma quando la chiudi (tre puntini = in corso).
  Se si ferma prima (BlueZ la interrompe da sé), al posto dei puntini compare **↻** per farla ripartire.
- Sezioni **Dispositivi memorizzati** (associati) e **Dispositivi disponibili** (trovati dalla ricerca).
- Clic su un dispositivo memorizzato → collega/scollega (e lo segna come fidato). Cestino → dimentica.
- Clic su un dispositivo trovato → **associa**, lo segna come fidato e lo **collega** appena l'associazione riesce.
- **Batteria** dei dispositivi che la comunicano: icona a tacche + percentuale a destra della riga (rossa sotto il 15%),
  e la percentuale anche nel riquadro Bluetooth dei quick settings ("Cuffie · 80%").
  Se le cuffie non la mostrano: molte la inviano tramite PipeWire, che su alcune versioni di BlueZ richiede
  `Experimental = true` in `/etc/bluetooth/main.conf` (serve `sudo`, poi riavviare `bluetooth.service` e la shell).
- **Agente BlueZ:** Quickshell non ne registra uno, e senza agente l'associazione fallisce ("Authentication attempt
  without agent") e i dispositivi si staccano subito. `BluetoothService` tiene in vita `bluetoothctl` come agente
  predefinito e risponde alle sue domande: **"sì" solo nei 60 s dopo che hai cliccato un dispositivo da associare**,
  "no" in ogni altro caso, così nessuno nelle vicinanze può associarsi di nascosto. I dispositivi che chiedono di
  digitare un PIN (rari, es. vecchie tastiere) per ora non sono supportati.
- **Serve il servizio di sistema `bluetooth.service`** (vedi DIPENDENZE.md). Senza, la pagina lo dice.

## File
| File | Ruolo |
|---|---|
| `services/NetworkService.qml` | Wi-Fi/cavo con `Quickshell.Networking`: reti ordinate, connessione, errori, scansione |
| `services/BluetoothService.qml` | `Quickshell.Bluetooth`: adattatore, elenchi, associa→collega, icone per tipo |
| `services/NightLight.qml` | Processo `hyprsunset` acceso finché serve |
| `services/User.qml` | Nome (GECOS o login), `~/.face` osservato, ritaglio e salvataggio della foto |
| `modules/quicksettings/AccountPage.qml` | Pagina Foto profilo |
| `modules/quicksettings/PerformancePage.qml` | Pagina Prestazioni (`PerformanceStat`, `CpuHistory`, `ProcessRow`) |
| `services/Performance.qml` | Lettura di CPU, memoria, temperatura e processi |
| `modules/quicksettings/StatusPanel.qml` | Contenitore delle pagine |
| `modules/quicksettings/QuickSettingsPage.qml`, `QuickSettingsHeader.qml` | Pagina principale |
| `modules/quicksettings/PowerProfileSelector.qml` | Gruppo di pulsanti del profilo |
| `modules/quicksettings/WifiPage.qml`, `WifiNetworkRow.qml` | Wi-Fi |
| `modules/quicksettings/BluetoothPage.qml`, `BluetoothDeviceRow.qml` | Bluetooth |
| `components/QuickTile.qml`, `M3Switch.qml`, `ListRow.qml`, `TextButton.qml`, `StyledTextField.qml`, `UserAvatar.qml` | Componenti riutilizzabili |

## Comandi da terminale
```bash
qs ipc call panel toggle quicksettings | wifi | bluetooth
qs ipc call network get | toggleWifi
qs ipc call bluetooth get | toggle
qs ipc call nightlight get | toggle
qs ipc call dnd get | toggle
```

## Personalizzare
`Theme.quickSettings` (larghezza, altezza riquadri e righe, altezza massima delle liste), `settings.json`
(`nightLight.temperature`).
