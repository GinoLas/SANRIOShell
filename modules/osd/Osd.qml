// Controller dell'OSD di volume e luminosità: decide QUANDO mostrarlo e cosa.
// Reagisce ai cambiamenti dei servizi (non ai tasti), quindi funziona con qualunque
// fonte: tasti multimediali, scroll sulla barra, wpctl da terminale, pavucontrol…
import QtQuick
import Quickshell
import qs.common
import qs.services

Scope {
    id: root

    // "volume" | "brightness"
    property string kind: "volume"
    property bool shown: false
    // All'avvio i servizi "cambiano" da 0 al valore reale: non è un'azione dell'utente.
    property bool armed: false

    function show(newKind: string): void {
        if (!armed)
            return;
        kind = newKind;
        shown = true;
        hideTimer.restart();
    }

    Timer {
        running: true
        interval: 2000
        onTriggered: root.armed = true
    }

    Timer {
        id: hideTimer

        interval: Motion.osdHideDelay
        onTriggered: root.shown = false
    }

    // Cambio di dispositivo audio (es. cuffie): il volume "salta" ma non va mostrato.
    Timer {
        id: rearm

        interval: 1000
        onTriggered: root.armed = true
    }

    Connections {
        target: Audio

        function onVolumeChanged(): void {
            root.show("volume");
        }
        function onMutedChanged(): void {
            root.show("volume");
        }
        function onSinkChanged(): void {
            root.armed = false;
            rearm.restart();
        }
    }

    Connections {
        target: Brightness

        function onChanged(): void {
            root.show("brightness");
        }
    }

    OsdWindow {
        shown: root.shown
        kind: root.kind
    }
}
