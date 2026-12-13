// Riga di un processo: nome, PID e memoria, consumo nell'ordinamento scelto e, per i processi
// dell'utente (non essenziali), un pulsante per chiuderlo. Il primo clic arma la conferma (icona rossa), il secondo
// invia SIGTERM; senza secondo clic la conferma scade dopo Motion.confirmTimeout.
import QtQuick
import qs.common
import qs.components
import qs.services

ListRow {
    id: root

    property var process: ({})
    property bool confirming: false

    icon: Performance.sortBy === "mem" ? "memory_alt" : "speed"
    title: process.name
    subtitle: confirming ? "Clicca di nuovo per chiuderlo" : `PID ${process.pid} · ${Performance.formatBytes(process.mem)}`
    subtitleColor: confirming ? Theme.error : Theme.onSurfaceVariant

    StyledText {
        anchors.verticalCenter: parent.verticalCenter
        width: Theme.quickSettings.processValueWidth
        horizontalAlignment: Text.AlignRight
        text: Performance.sortBy === "mem" ? Performance.formatBytes(root.process.mem) : `${(root.process.cpu * 100).toFixed(1).replace(".", ",")}%`
        font.pixelSize: Theme.font.labelLarge
        font.weight: Theme.weight.bold
        font.features: ({
                "tnum": 1
            })
    }

    IconButton {
        anchors.verticalCenter: parent.verticalCenter
        // Spazio tenuto anche se nascosto, così i valori restano in colonna.
        opacity: root.process.closable ? 1 : 0
        enabled: root.process.closable
        flat: true
        icon: root.confirming ? "check" : "close"
        iconColor: root.confirming ? Theme.error : Theme.onSurfaceVariant
        onClicked: {
            if (root.confirming) {
                root.confirming = false;
                Performance.terminate(root.process.pid);
            } else {
                root.confirming = true;
                confirmExpiry.restart();
            }
        }
    }

    Timer {
        id: confirmExpiry

        interval: Motion.confirmTimeout
        onTriggered: root.confirming = false
    }
}
