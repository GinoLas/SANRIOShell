pragma Singleton
// Orologio unico della shell, preciso al minuto. I timer di Qt contano un tempo che si ferma
// durante sospensione e ibernazione: al risveglio l'ora restava vecchia fino a un minuto.
// Qui il risveglio arriva da logind (segnale PrepareForSleep false) e l'ora si riallinea subito.
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    property date date: new Date()

    // Riallinea l'ora e riprogramma il prossimo scatto all'inizio del minuto successivo.
    function refresh(): void {
        date = new Date();
        tick.interval = 60000 - (Date.now() % 60000) + 50;
        tick.restart();
    }

    Component.onCompleted: refresh()

    Timer {
        id: tick

        onTriggered: root.refresh()
    }

    // Ascolta logind: una riga per segnale, nessun costo a riposo. Se esce, riparte.
    Process {
        id: sleepWatch

        running: true
        command: ["gdbus", "monitor", "--system", "--dest", "org.freedesktop.login1", "--object-path", "/org/freedesktop/login1"]
        stdout: SplitParser {
            onRead: line => {
                if (line.includes("PrepareForSleep (false"))
                    root.refresh();
            }
        }
        onExited: restartDelay.start()
    }

    Timer {
        id: restartDelay

        interval: 5000
        onTriggered: sleepWatch.running = true
    }
}
