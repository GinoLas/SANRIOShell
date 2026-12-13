# Concetti QML e Quickshell (per chi conosce il C)

Un glossario che cresce fase dopo fase. Ogni voce: idea, paragone col C quando aiuta, esempio minimo, link.

---

## QML in una frase

QML è un linguaggio **dichiarativo**: invece di scrivere *i passi* per costruire l'interfaccia (come faresti in C con una libreria grafica),
descrivi *com'è fatta*: un albero di oggetti, ognuno con proprietà. Il motore Qt si occupa di disegnarli e tenerli aggiornati.
Dentro il QML si può scrivere JavaScript per la logica.

```qml
Rectangle {          // un oggetto di tipo Rectangle
    width: 100       // proprietà = valore
    height: 50
    color: "pink"
    Text { text: "Ciao" }   // oggetto figlio: è "dentro" il rettangolo
}
```

Paragone C: è come inizializzare un albero di `struct` annidate, ma le struct restano "vive" e si ridisegnano da sole quando cambi un campo.

Documentazione: https://doc.qt.io/qt-6/qmlapplications.html

---

## `import`

Equivalente di `#include`: rende disponibili i tipi di un modulo.
`import QtQuick` porta i tipi grafici base (`Rectangle`, `Text`…), `import Quickshell` quelli di Quickshell, `import Quickshell.Io` processi, file e IPC.

---

## `ShellRoot`

Il tipo radice di una config Quickshell: il contenitore in cui si mettono finestre, servizi e tutto il resto.
In `shell.qml` è l'equivalente del `main()`.

Documentazione: https://quickshell.org/docs/types/Quickshell/ShellRoot

---

## Funzioni e tipi

Le funzioni si scrivono in JavaScript; con le annotazioni di tipo (`: string`) diventano più simili al C:

```qml
function ping(): string { return "pong"; }
```

---

## `IpcHandler` (comandi da terminale verso la shell)

Espone funzioni chiamabili dall'esterno con `qs ipc call <target> <funzione> [argomenti]`.
È il ponte tra i keybind di Hyprland e la shell: Hyprland esegue un comando, la shell riceve la chiamata.
Paragone C: come registrare dei *callback* che un altro processo può invocare per nome.

```qml
IpcHandler {
    target: "shell"
    function ping(): string { return "pong"; }
}
```
```bash
qs ipc call shell ping     # → pong
qs ipc show                # elenca target e funzioni disponibili
```

Le funzioni devono avere argomenti e ritorno **tipizzati** (`string`, `int`, `bool`, `real`, `void`).

Documentazione: https://quickshell.org/docs/types/Quickshell.Io/IpcHandler

---

## Pragma (`//@ pragma ...`)

Righe speciali in testa a `shell.qml` che sembrano commenti ma configurano Quickshell prima dell'avvio.
`//@ pragma UseQApplication` fa usare a Qt la "QApplication" completa (necessaria per alcuni menu, come quelli della system tray).

---

## Ricaricamento a caldo

Quickshell osserva i file: quando salvi un `.qml`, ricarica la config da solo. Se c'è un errore, la versione precedente resta in funzione e l'errore compare nel log.

---

# Concetti introdotti in Fase 1

## Proprietà tipizzate e `readonly`

```qml
property int count: 0                 // come una variabile membro di una struct
readonly property bool dark: ...      // calcolata: non si può assegnare da fuori (come `const`)
required property string characterId  // obbligatoria: chi crea l'oggetto DEVE fornirla
```
`var` = "qualsiasi tipo JavaScript": lo usiamo solo quando la struttura viene da un file (l'elenco dei personaggi).

https://doc.qt.io/qt-6/qtqml-syntax-objectattributes.html

## Binding (il concetto più importante)

Quando scrivi `width: parent.width / 2` **non** assegni un valore una volta: crei un *binding*, cioè una formula che
QML ricalcola da solo ogni volta che `parent.width` cambia. Come una cella di un foglio di calcolo.

Paragone C: immagina che ogni campo di una struct si ricordi la funzione che lo calcola e venga richiamata
automaticamente quando una delle sue dipendenze cambia. Nessun "observer" da scrivere a mano.

```qml
readonly property color primary: _primary        // binding: segue sempre _primary
Component.onCompleted: onPrimary = Qt.binding(() => _onPrimary)   // binding creato da codice
someProp = 5                                       // assegnazione: ROMPE il binding precedente
```
Attenzione all'ultima riga: assegnare con `=` da JavaScript sostituisce la formula con un valore fisso.

https://doc.qt.io/qt-6/qtqml-syntax-propertybinding.html

## Segnali e gestori (`signal`, `on…`)

Un segnale è un evento che un oggetto emette; chi è interessato scrive un gestore `on<NomeSegnale>`.
Ogni proprietà genera in automatico il segnale `<nome>Changed`.

```qml
signal clicked                         // dichiarazione (WorkspaceSlot.qml)
MouseArea { onClicked: root.clicked() }// emissione
WorkspaceSlot { onClicked: Workspaces.focus(wsId) }   // gestione, da chi usa il componente
```
Paragone C: una lista di puntatori a funzione (callback) che il motore chiama per te.

⚠️ **Trappola scoperta in questo progetto:** per QML un nome che inizia con `on` + Maiuscola è un gestore.
Una proprietà chiamata `onPrimary` (ruolo colore M3) non può avere un valore iniziale né un `Behavior`.
Soluzione in `Theme.qml`: animare `_onPrimary` e collegare `onPrimary` in `Component.onCompleted`.

`Connections` serve a gestire i segnali di un oggetto che non hai creato tu (es. un singleton):
```qml
Connections { target: Characters; function onCurrentIdChanged() { pop.restart() } }
```

https://doc.qt.io/qt-6/qtqml-syntax-signals.html

## Componenti = file

Ogni file `Nome.qml` definisce un nuovo tipo `Nome` usabile dagli altri file. `Pill.qml` → `Pill { ... }`.
Il tipo radice del file è la "classe base": `Pill.qml` è un `Rectangle` con qualcosa in più.

`id` dà un nome a un oggetto *dentro il file*; `root` per convenzione è l'oggetto radice.

## Moduli `qs.*` (import delle cartelle del progetto)

Quickshell trasforma ogni cartella del progetto in un modulo: `import qs.common`, `import qs.components`,
`import qs.services`, `import qs.modules.bar`. È l'equivalente di aggiungere una cartella agli include path.

https://quickshell.org/docs/v0.3.0/guide/qml-language/#manual-imports

## Singleton (`pragma Singleton` + `Singleton {}`)

Un oggetto di cui esiste **una sola istanza**, accessibile da ovunque col nome del file: `Theme.primary`,
`Characters.next()`. Paragone C: una variabile globale (con le sue funzioni) in un modulo `.c`.
Viene creato la prima volta che qualcuno lo usa.

```qml
pragma Singleton          // DEVE essere la prima riga del file (vedi sotto)
import Quickshell
Singleton {
    property int counter: 0
}
```
⚠️ **Trappola scoperta in questo progetto:** Quickshell legge l'inizio del file per capire se è un singleton e
smette alla prima `{`. Un commento con una graffa *prima* di `pragma Singleton` fa sì che il file non venga
riconosciuto: nessun errore, ma le sue funzioni risultano "non è una funzione". Per questo nel progetto
`pragma Singleton` è sempre la riga 1.

https://quickshell.org/docs/v0.3.0/guide/qml-language/#singletons

## Lettura e scrittura di file JSON: `FileView` + `JsonAdapter`

`FileView` carica un file (e con `watchChanges` lo ricarica quando cambia su disco).
`JsonAdapter` trasforma il JSON in proprietà QML, e viceversa: le proprietà dichiarate corrispondono alle chiavi.
```qml
FileView {
    path: Quickshell.shellPath("config/settings.json")   // percorso relativo alla config
    watchChanges: true
    onFileChanged: reload()            // modificato da fuori → rileggi
    onAdapterUpdated: writeAdapter()   // modificato dalla shell → salva
    JsonAdapter {
        property string character: "my-melody"   // valore di default se manca nel file
        property JsonObject bar: JsonObject { property int height: 44 }  // oggetto annidato
    }
}
```
https://quickshell.org/docs/types/Quickshell.Io/FileView · https://quickshell.org/docs/types/Quickshell.Io/JsonAdapter

## `Process` (lanciare un comando)

Esegue un programma esterno. Nel progetto lo usano **solo** i servizi (`services/PaletteGenerator.qml`).
```qml
Process { id: proc; command: ["scripts/generate-palettes.sh", "kuromi"]; onExited: ... }
proc.running = true    // avvia
```
https://quickshell.org/docs/types/Quickshell.Io/Process

## `PanelWindow` (finestra della shell)

Una finestra "speciale" di Wayland (layer surface) agganciata ai bordi dello schermo: barre, pannelli, sfondi.
```qml
PanelWindow {
    anchors { top: true; left: true; right: true }   // attaccata in alto, larga quanto lo schermo
    implicitHeight: 44
    exclusiveZone: 44          // spazio riservato: le finestre normali non ci vanno sotto
    color: "transparent"
}
```
https://quickshell.org/docs/types/Quickshell/PanelWindow

## `Variants` (un oggetto per ogni elemento di una lista)

Crea una copia del suo contenuto per ogni elemento del `model`, passandole l'elemento come `modelData`.
Usato per avere una barra per ogni monitor; se colleghi o scolleghi uno schermo, la barra nasce o sparisce.
```qml
Variants { model: Quickshell.screens; BarWindow {} }   // BarWindow riceve `modelData` = lo schermo
```
Paragone C: un `for` sull'array dei monitor, ma "vivo": si riesegue quando l'array cambia.

https://quickshell.org/docs/types/Quickshell/Variants

## `Repeater` (elementi grafici ripetuti)

Come `Variants` ma per elementi grafici dentro un altro elemento: i pallini dei workspace.
```qml
Repeater { model: 5; WorkspaceSlot { required property int index } }
```
https://doc.qt.io/qt-6/qml-qtquick-repeater.html

## Posizionamento: `anchors`, `Row`, `x/y`

- `anchors.fill: parent`, `anchors.centerIn: parent`, `anchors.left: parent.left` agganciano i bordi di un elemento a quelli di un altro.
- `Row` / `Column` mettono i figli in fila con uno `spacing`.
- `implicitWidth/implicitHeight` = la dimensione "naturale" che un elemento chiede; chi lo contiene può rispettarla o no.

https://doc.qt.io/qt-6/qtquick-positioning-anchors.html

## `Behavior` (animare ogni cambiamento di una proprietà)

"Ogni volta che questa proprietà cambia, non saltare al nuovo valore: arrivaci con questa animazione."
```qml
radius: mouse.pressed ? Theme.shape.medium : size / 2
Behavior on radius { SpatialAnim { speed: "fast" } }     // morphing del raggio
```
È così che tutta la shell cambia colore al cambio di personaggio: ogni colore di `Theme` ha il suo `Behavior`.

⚠️ Un `Behavior` fa sì che *leggere* la proprietà restituisca il valore **intermedio** dell'animazione. Se un'altra
proprietà calcola da quella, eredita il ritardo (bug trovato e corretto nell'indicatore dei workspace).

https://doc.qt.io/qt-6/qml-qtquick-behavior.html

## Curve di animazione (`Easing.BezierSpline`)

Una curva di Bézier descrive *come* il valore va da A a B nel tempo. Se la curva supera 1 (es. `[0.38, 1.21, …]`)
il valore va oltre la destinazione e torna indietro: è l'effetto "molla" di Material 3 Expressive, ma con
durata fissa e prevedibile (più semplice da ridurre con "Riduci animazioni" di una vera simulazione fisica).

https://doc.qt.io/qt-6/qml-qtquick-propertyanimation.html#easing-prop

## `MouseArea`, `WheelHandler`

Zone che ricevono il mouse: `MouseArea` per clic e hover (`hoverEnabled: true`, `containsMouse`, `pressed`),
`WheelHandler` per la rotellina e lo scroll del touchpad.

## `QtQuick.Shapes` (forme vettoriali)

Disegna forme arbitrarie da un percorso. `MaterialShape.qml` calcola i punti di una curva polare
r(θ) = R·(1 + a·cos(nθ)) e li passa a un `PathPolyline`: è così che nascono "cookie", fiori e stelle morbide.

https://doc.qt.io/qt-6/qml-qtquick-shapes-shape.html

## `FolderListModel` (osservare una cartella)

Elenca i file di una cartella (con filtri sul nome) e si aggiorna da solo quando cambiano.
Usato per scoprire se hai messo `icon.png` di un personaggio, senza polling.

https://doc.qt.io/qt-6/qml-qt-labs-folderlistmodel-folderlistmodel.html

## Font variabili (`font.variableAxes`)

Un font variabile ha "manopole" continue invece di stili fissi. Material Symbols ha `FILL` (contorno → pieno),
`wght` (spessore), `opsz` (dimensione ottica). In `MaterialIcon.qml` `fill` è animato: un'icona può "riempirsi".

## Binding loop (ciclo di binding)

Se A dipende da B e B (anche indirettamente) da A, QML non sa quale calcolare prima e scrive nel log
"Binding loop detected". Esempio vero del progetto: la misura dell'avatar dipendeva da "l'immagine è caricata", ma
cambiare misura ricaricava l'immagine. Rimedio: spezzare la catena, cioè far dipendere le misure solo da dati
stabili (il file esiste) e lo stato di caricamento solo da ciò che si vede.

---

# Concetti introdotti in Fase 2

## `Scope`

Un contenitore "invisibile" di Quickshell: raggruppa oggetti (timer, finestre, connessioni) senza disegnare nulla.
`Osd.qml` è uno `Scope` che contiene la logica e la sua finestra. Paragone C: un modulo `.c` con le sue variabili statiche.

https://quickshell.org/docs/types/Quickshell/Scope

## Pipewire e `PwObjectTracker`

`Pipewire.defaultAudioSink` è il dispositivo di uscita predefinito (`PwNode`); `node.audio.volume` e `node.audio.muted`
si leggono **e si scrivono** direttamente: assegnare `sink.audio.volume = 0.5` cambia davvero il volume di sistema.
Per risparmiare risorse Pipewire non invia questi dati finché qualcuno non "tiene d'occhio" il nodo:
```qml
PwObjectTracker { objects: [root.sink, root.source] }
```
https://quickshell.org/docs/types/Quickshell.Services.Pipewire/Pipewire

## `Process` sempre attivo + `SplitParser`

Un `Process` può restare in esecuzione e consegnare l'output **riga per riga** mentre arriva:
```qml
Process {
    running: true
    command: ["udevadm", "monitor", "--kernel", "--subsystem-match=backlight"]
    stdout: SplitParser { onRead: line => { if (line.includes(" change ")) root.refresh() } }
}
```
Paragone C: un `popen()` letto con `fgets()` in un ciclo, ma senza bloccare: ogni riga arriva come evento.
Per output brevi da leggere tutti insieme si usa invece `StdioCollector` (`onStreamFinished: … text …`).

https://quickshell.org/docs/types/Quickshell.Io/SplitParser

## Layer Wayland (`WlrLayershell.layer`)

Le finestre della shell stanno su "strati" sopra o sotto le app: `Background`, `Bottom`, `Top` (default, la barra),
`Overlay` (sopra tutto, anche le app a schermo intero: l'OSD). `WlrLayershell.namespace` dà un nome alla finestra,
visibile in `hyprctl layers` e utile per le regole di Hyprland.

https://quickshell.org/docs/types/Quickshell.Wayland/WlrLayershell

## Maschera di input (`mask` + `Region`)

Una finestra riceve i clic su tutta la sua area, anche dove è trasparente. `mask` dice quale parte deve davvero
riceverli; `Region {}` vuota = nessuna: i clic "attraversano" la finestra. In Fase 3 la maschera coprirà solo le
pill e i pannelli aperti di una finestra grande e quasi tutta trasparente.

https://quickshell.org/docs/types/Quickshell/Region

## `PopupWindow` e ancoraggio

Una finestra figlia di un'altra (come un menu a tendina), posizionata rispetto a un elemento:
```qml
PopupWindow {
    anchor.item: iconaCliccata          // rispetto a cosa
    anchor.edges: Edges.Bottom          // da quale bordo dell'elemento
    anchor.gravity: Edges.Bottom        // in che direzione si apre
    anchor.adjustment: PopupAdjustment.Slide | PopupAdjustment.FlipY   // se non c'è spazio: scorri o capovolgi
}
```
https://quickshell.org/docs/types/Quickshell/PopupWindow

## `HyprlandFocusGrab` (chiudere cliccando fuori)

Chiede a Hyprland di dare il focus solo alle finestre indicate; appena clicchi altrove emette `cleared`.
È il modo standard per i menu: `onCleared: root.close()`.

https://quickshell.org/docs/types/Quickshell.Hyprland/HyprlandFocusGrab

## `QsMenuOpener` (leggere un menu D-Bus)

Le app della tray descrivono il loro menu via D-Bus. `QsMenuOpener { menu: item.menu }` lo apre e ne espone le voci in
`children`, che diventano il modello di un `Repeater`. Ogni voce (`QsMenuEntry`) ha `text`, `icon`, `enabled`,
`isSeparator`, `buttonType`, `checkState`, `hasChildren` e la funzione `triggered()`.

https://quickshell.org/docs/types/Quickshell/QsMenuOpener

## `IconImage` e temi di icone

`IconImage` (da `Quickshell.Widgets`) mostra un'icona per nome o URL alla dimensione giusta. I nomi ("application-exit")
vengono cercati nel tema di icone scelto con `//@ pragma IconTheme <nome>`.

## Animazioni in sequenza e infinite

```qml
SequentialAnimation on opacity {        // "on opacity" = anima questa proprietà dell'oggetto che la contiene
    running: Battery.charging           // parte e si ferma da sola seguendo il binding
    loops: Animation.Infinite
    NumberAnimation { to: 0.55; duration: Motion.breathDuration }
    NumberAnimation { to: 1;    duration: Motion.breathDuration }
}
```
`SequentialAnimation` esegue le animazioni una dopo l'altra, `ParallelAnimation` tutte insieme.

---

# Concetti introdotti in Fase 3

## `Component` e `Loader` (creare oggetti solo quando servono)

Un `Component` è una "ricetta" non ancora cucinata: descrive un oggetto senza crearlo. Un `Loader` la usa per
creare l'oggetto quando `active` diventa vero e lo distrugge quando torna falso.
```qml
panel: Component { CalendarPanel {} }                  // ricetta passata come proprietà
Loader { active: root.expanded; sourceComponent: root.panel }   // cucinata solo se serve
```
Paragone C: passare un puntatore a funzione "costruttore" invece di un oggetto già allocato; `malloc` solo all'uso,
`free` quando non serve più. Così i pannelli chiusi non consumano memoria.

https://doc.qt.io/qt-6/qml-qtquick-loader.html

## Un solo numero animato, tutto il resto calcolato

Invece di animare larghezza, altezza, raggio e opacità separatamente (rischiando che vadano fuori sincrono),
`ExpandingPill` anima solo `progress` da 0 a 1 e tutto il resto è un binding:
```qml
property real progress: expanded ? 1 : 0
Behavior on progress { SpatialAnim {} }
implicitWidth: lerp(collapsedWidth, expandedWidth, progress)
opacity: Math.max(0, 1 - progress * 3)
```
È il modo più semplice di coordinare animazioni complesse: un solo "cursore temporale".

## `clip` (ritaglio)

`clip: true` su un elemento nasconde tutto ciò che dei figli esce dai suoi bordi. Il pannello ha già la misura finale,
ma si vede solo la parte dentro la superficie che sta crescendo: effetto "rivelazione".
(Il ritaglio di `clip` è rettangolare; per angoli arrotondati veri serve `ClippingRectangle`, vedi Fase 1.)

## Focus da tastiera e `Keys`

Solo un elemento alla volta riceve i tasti: quello con il focus attivo (`forceActiveFocus()`).
Se non gestisce un tasto, l'evento **risale** ai genitori: per questo basta un solo `Keys.onEscapePressed` in `Bar.qml`.
```qml
Keys.onLeftPressed: changeMonth(-1)
Keys.onPressed: event => { if (event.key === Qt.Key_Home) { goToday(); event.accepted = true } }
```
https://doc.qt.io/qt-6/qtquick-input-focus.html

## Tastiera per le finestre della shell (`WlrLayershell.keyboardFocus`)

Una finestra layer-shell di default non riceve la tastiera. `OnDemand` la riceve quando ci clicchi (o con un focus
grab), `Exclusive` la ruba finché resta aperta, `None` mai. La barra usa `OnDemand` solo a pannello aperto.

## `Region` legata a un elemento

```qml
mask: Region { Region { item: bar.leftGroup } Region { item: bar.rightGroup } }
```
Con `item` la regione segue posizione e misure dell'elemento, anche durante un'animazione. Le regioni figlie si
sommano (si possono anche sottrarre o intersecare con `intersection`).

## `Grid`, `transform`, `Translate`

`Grid { columns: 7 }` dispone i figli in righe e colonne (i giorni del calendario).
`transform: Translate { x: … }` sposta un elemento *solo nel disegno*, senza cambiare il layout: utile per animazioni
di scorrimento che non devono spostare gli altri elementi.

## Angoli diversi per ogni lato

```qml
Rectangle { topLeftRadius: 12; bottomLeftRadius: 12; topRightRadius: 2; bottomRightRadius: 2 }
```
È il "contrasto di forma" di Material 3 Expressive (lo slider: tondo fuori, quasi squadrato vicino alla maniglia).

## `RectangularShadow`

Ombra morbida di un rettangolo arrotondato (modulo `QtQuick.Effects`), molto più leggera di un effetto di sfocatura generico.
https://doc.qt.io/qt-6/qml-qtquick-effects-rectangularshadow.html

## `Repeater` con un modello di oggetti

Con un modello che è un elenco di oggetti (es. i dispositivi audio), ogni elemento creato riceve l'oggetto in
`modelData`; dichiararlo `required property var modelData` rende esplicito cosa il delegato si aspetta.

## `HoverHandler` (sapere se il mouse è sopra)

Rileva il passaggio del mouse senza "rubare" clic agli elementi sottostanti (a differenza di un `MouseArea`).
```qml
HoverHandler { onHoveredChanged: hovered ? autoClose.stop() : autoClose.restart() }
```
Usato dal menu della tray per chiudersi quando il mouse esce.
https://doc.qt.io/qt-6/qml-qtquick-hoverhandler.html

---

# Concetti introdotti in Fase 4

## MPRIS

Lo standard D-Bus con cui i lettori multimediali (Spotify, browser, mpv…) espongono brano, copertina e comandi.
`Mpris.players` è l'elenco dei lettori; ognuno (`MprisPlayer`) ha `trackTitle`, `trackArtist`, `trackArtUrl`,
`isPlaying`, `position`, `length` e funzioni come `togglePlaying()`, `next()`, `previous()`.
Attenzione: `position` non viene notificata di continuo; si chiede un aggiornamento con `player.positionChanged()`.

https://quickshell.org/docs/types/Quickshell.Services.Mpris/MprisPlayer

## `component` in linea

Un piccolo tipo riutilizzabile definito **dentro** un file, senza crearne uno nuovo:
```qml
component ControlButton: Rectangle { property string icon; ... }
ControlButton { icon: "skip_next" }
```
Utile quando un "mattoncino" serve solo a quel file (i tre pulsanti della musica).

## `Flow`

Come `Row`, ma se gli elementi non stanno su una riga vanno a capo (i chip dei lettori).

## `TapHandler`

Gestisce tocchi/clic senza un `MouseArea` che copre tutto: `TapHandler { acceptedButtons: Qt.MiddleButton; onTapped: … }`
aggiunge il clic centrale alla pill senza disturbare il clic sinistro, gestito altrove.

## `NumberAnimation on <proprietà>` e `ScriptAction`

`NumberAnimation on phase { … loops: Animation.Infinite; running: … }` anima per sempre una proprietà dell'oggetto che
la contiene (l'onda). `ScriptAction { script: … }` dentro una `SequentialAnimation` esegue codice in un punto preciso
della sequenza (finita la dissolvenza della copertina, la nuova diventa la "vecchia").

## `Image.asynchronous`

Carica e decodifica l'immagine in un thread separato: la shell non si blocca mentre scarica una copertina da internet.

## `renderType` del testo

Qt può disegnare il testo in modi diversi. Il default usa "distance field" (veloce, ma imperfetto con alcuni font
variabili); `Text.CurveRendering` disegna le curve vere del font. Le icone del progetto usano il secondo.

## `FrameAnimation` (codice a ogni fotogramma)

Esegue `onTriggered` a ogni fotogramma disegnato e fornisce `frameTime` (secondi trascorsi dal precedente).
È il modo di far avanzare qualcosa in modo perfettamente fluido quando il dato vero arriva di rado:
```qml
FrameAnimation { running: Media.isPlaying && root.visible; onTriggered: root.position += frameTime }
```
Paragone C: il corpo di un game loop, con il `delta time` già calcolato. Va sempre fermato quando non serve.
https://doc.qt.io/qt-6/qml-qtquick-frameanimation.html

## `Gradient`

Riempimento sfumato di un `Rectangle`: una serie di `GradientStop { position: 0…1; color: … }` dall'alto in basso.
Usato per il velo scuro sopra la copertina.

---

# Concetti introdotti in Fase 5

## `Instantiator`

Come `Repeater`, ma crea oggetti **non grafici** (es. un `Connections` per ogni rete Wi-Fi, per ricevere il segnale
`connectionFailed` di ciascuna). Paragone C: un ciclo che registra una callback per ogni elemento di una lista, e la
toglie da solo quando l'elemento sparisce.

## `Binding`

Collega una proprietà di **un altro oggetto** a un'espressione, solo `when` una condizione è vera:
`Binding { target: wifiDevice; property: "scannerEnabled"; value: scanning }`. Serve quando l'oggetto non l'hai creato
tu (qui la scheda Wi-Fi fornita da Quickshell) e quindi non puoi scrivere il binding dentro la sua dichiarazione.

## `ListView`

Elenco che scorre (con la rotellina o trascinando), creando solo le righe visibili: adatto a liste lunghe (reti
Wi-Fi). `model` = i dati, `delegate` = come disegnare una riga, `contentHeight` = altezza totale del contenuto.
Qui l'altezza è `min(contentHeight, massimo)`: cresce con le righe fino a un limite, poi scorre.

## `Grid`

Come `Row`/`Column` ma su più colonne (`columns: 2`): i riquadri dei quick settings.

## `TextInput`

Il campo di testo "nudo" di Qt Quick (senza stile): `echoMode: TextInput.Password` mostra pallini, `onAccepted`
scatta con Invio. `StyledTextField` gli aggiunge sfondo, bordo e segnaposto del tema.

## Angoli diversi per lato

`Rectangle` accetta `topLeftRadius`, `topRightRadius`, `bottomLeftRadius`, `bottomRightRadius`: così il gruppo di
pulsanti del profilo energetico ha angoli grandi all'esterno e piccoli tra un pulsante e l'altro (stile Expressive).

---

# Concetti introdotti in Fase 6

## D-Bus e "nomi" dei servizi

D-Bus è il sistema con cui i programmi del desktop si parlano. Un servizio si registra con un nome
(`org.freedesktop.Notifications`); chi vuole mandare una notifica chiama quel nome. **Un nome ha un solo
proprietario alla volta**: per questo la shell e mako non possono essere entrambi il server delle notifiche.
Paragone C: come due programmi che vogliono fare `bind()` sulla stessa porta TCP.

## `ScriptModel`

Un modello (fornito da Quickshell) costruito da un array JavaScript che, quando l'array cambia, calcola le differenze:
gli elementi rimasti tengono il loro delegato (con timer e animazioni in corso), solo i nuovi vengono creati e solo
quelli tolti distrutti. Con `objectProp: "appName"` riconosce come "lo stesso" due oggetti diversi con lo stesso nome.

## `DragHandler`

Rende trascinabile l'elemento che lo contiene (qui solo in orizzontale: `yAxis.enabled: false`). Al rilascio
(`active` torna falso) si decide: oltre la soglia il toast esce, altrimenti torna al suo posto con la molla.

## Transizioni di `Column` (`move`)

`Column { move: Transition { … } }` anima gli elementi che si **spostano** perché un altro è entrato o uscito:
i toast sotto risalgono con la molla invece di saltare.

## `Text.StyledText`

Formato di testo con un sottoinsieme di HTML (`<b>`, `<i>`, `<a href>`…): le notifiche possono contenere testo
formattato e link (`onLinkActivated`).

---

# Concetti introdotti in Fase 7

## `DesktopEntries`

L'elenco delle app installate, letto dai file `.desktop` (lo standard freedesktop): nome, icona, parole chiave,
comando. `entry.execute()` avvia l'app come farebbe il menu di qualsiasi desktop.

## Inoltrare i tasti (`Keys.onPressed`, `event.accepted`)

Un tasto arriva prima all'elemento con il focus (il campo di testo). Se il gestore mette `event.accepted = true`
il tasto si ferma lì; altrimenti "risale" ai genitori (così `Esc` arriva fino alla barra, che chiude il pannello).
Il launcher intercetta ↑ ↓ prima che muovano il cursore e li manda all'elenco.

## "Interfaccia" informale tra componenti

QML non ha le interfacce di Java/C++, ma basta una convenzione: le quattro viste dei risultati hanno tutte le
funzioni `move`, `activate`, `remove`. Paragone C: una tabella di puntatori a funzione con la stessa firma,
scelta in base alla modalità.

## Attesa prima di calcolare (debounce)

Un `Timer` che riparte a ogni tasto (`restart()`) e scatta solo dopo una pausa: la calcolatrice lancia `qalc` una
volta sola quando hai finito di scrivere, invece che a ogni carattere.

---

# Concetti introdotti in Fase 8

## `WlSessionLock` e `WlSessionLockSurface`

Il protocollo Wayland per i blocchi schermo: quando `locked` diventa vero il compositor nasconde tutto il resto e
manda l'input solo alle superfici del blocco (una per monitor, create da sole come le `Variants`). Se il programma
muore a schermo bloccato, il compositor **non** sblocca: è una garanzia di sicurezza.

## `PamContext`

PAM è la libreria di Linux che verifica le password (la usano login, sudo, hyprlock…). `PamContext` avvia una
"conversazione": PAM manda messaggi (`onPamMessage`), alcuni chiedono una risposta (`responseRequired`) e noi
rispondiamo con `respond(password)`; alla fine `onCompleted(result)` dice se è andata bene.

## `PersistentProperties`

Proprietà che sopravvivono al ricaricamento della config (identificate da `reloadableId`). Paragone C: una
variabile `static` che non viene azzerata quando si "ricarica il programma".

## `states` / `transitions`

Uno stato è un insieme di valori di proprietà (`PropertyChanges`) attivo quando la sua condizione `when` è vera;
la `Transition` anima il passaggio. Il blocco schermo ha uno stato "shown": contenuto visibile finché non c'è lo
sblocco, poi la transizione lo fa svanire.

## `MultiEffect`

Effetti grafici (sfocatura, ombra, saturazione) applicati a un altro elemento (`source`), che di solito si
nasconde (`visible: false`) per mostrare solo la versione con l'effetto.

---

# Concetti introdotti in Fase 9

## `FloatingWindow`

Una finestra normale (con titolo, gestita dal compositor come le altre app), a differenza di `PanelWindow` che è
una superficie "layer-shell" incollata ai bordi dello schermo. Le regole di Hyprland (`hl.window_rule`) la
riconoscono da classe (`org.quickshell`) e titolo.

## Livelli layer-shell

Le superfici di una shell stanno su quattro livelli: **Background** (sfondo), **Bottom** (sopra lo sfondo, sotto
le finestre), **Top** (sopra le finestre: la barra), **Overlay** (sopra tutto: OSD, toast, menu sessione).
Sullo stesso livello vince chi arriva dopo.

## `Loader` con `source`

Un `Loader` può caricare un file per nome: `source: "AccountSection.qml"`. Cambiando il nome, il vecchio contenuto
viene distrutto e il nuovo creato. Paragone C: caricare un modulo diverso a seconda di una stringa.

## Maschere (`layer.enabled` + `MultiEffect`)

`layer.enabled: true` fa disegnare un elemento in una texture fuori schermo. `MultiEffect` con `maskSource` mostra
la sorgente solo dove la maschera è opaca: si ottiene un ritaglio di forma qualsiasi (cerchio, fiore, biscotto…).

## Proprietà "FINAL"

Alcune proprietà di base di `Item` (es. `right`, `left`) non si possono ridichiarare: dichiarare
`property bool right` in un `Rectangle` impedisce il caricamento del file.

---

# Concetti introdotti in Fase 10

## `LazyLoader`

Come `Loader`, ma per finestre intere (Quickshell): con `active: false` la finestra non esiste proprio e non occupa
memoria. Le impostazioni si creano quando le apri e si distruggono quando le chiudi.

## `sourceSize` delle immagini

Dice a Qt a che misura decodificare un'immagine. Senza, una foto 3000×2500 occupa ~30 MB in memoria anche se viene
mostrata piccola. Paragone C: allocare il buffer della misura che serve, non di quella del file.

## Perché le animazioni "costano"

Finché un'animazione è in corso, Qt ridisegna la finestra a ogni aggiornamento dello schermo (qui 144 volte al
secondo) e la manda al compositor. Un'animazione ferma non costa nulla. Per questo le animazioni della shell sono
brevi e partono solo in risposta a qualcosa.
