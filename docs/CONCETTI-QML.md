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
