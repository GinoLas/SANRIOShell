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
