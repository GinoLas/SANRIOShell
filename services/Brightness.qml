pragma Singleton
// Luminosità dello schermo interno. Lettura e scrittura con brightnessctl; per sapere
// quando cambia (anche dai tasti o dal firmware) ascoltiamo gli eventi udev del
// sottosistema "backlight" con `udevadm monitor`: nessun polling.
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    readonly property bool available: device !== ""
    property string device: ""
    property int current: 0
    property int max: 1
    // 0.0 – 1.0
    readonly property real brightness: max > 0 ? current / max : 0
    readonly property real step: 0.05
    // Mai a zero: su molti portatili 0 = schermo completamente spento.
    readonly property real minBrightness: 0.01

    readonly property string icon: brightness < 0.34 ? "brightness_low" : brightness < 0.67 ? "brightness_medium" : "brightness_high"

    // Emesso a ogni cambiamento reale (dopo la prima lettura): lo usa l'OSD.
    signal changed

    function setBrightness(value: real): void {
        if (!available)
            return;
        const v = Math.max(minBrightness, Math.min(1, value));
        // Aggiorniamo subito il valore locale: slider e OSD rispondono senza aspettare udev.
        current = Math.round(v * max);
        root.changed();
        setProc.command = ["brightnessctl", "-q", "-d", device, "set", `${Math.round(v * 100)}%`];
        setProc.running = true;
    }

    function changeBrightness(delta: real): void {
        setBrightness(Math.round((brightness + delta) / step) * step);
    }

    function refresh(): void {
        if (!infoProc.running)
            infoProc.running = true;
    }

    // "brightnessctl -m" stampa: nome,classe,valore,percentuale,massimo
    Process {
        id: infoProc

        running: true
        command: ["brightnessctl", "-m", "-c", "backlight", "info"]
        stdout: StdioCollector {
            onStreamFinished: {
                const f = text.trim().split(",");
                if (f.length < 5)
                    return;
                const wasKnown = root.device !== "";
                const old = root.current;
                root.device = f[0];
                root.max = parseInt(f[4]);
                root.current = parseInt(f[2]);
                if (wasKnown && old !== root.current)
                    root.changed();
            }
        }
    }

    Process {
        id: setProc
    }

    // Ogni riga "change" = la luminosità è cambiata: rileggiamo il valore.
    Process {
        id: monitor

        running: true
        command: ["udevadm", "monitor", "--kernel", "--subsystem-match=backlight"]
        stdout: SplitParser {
            onRead: line => {
                if (line.includes(" change "))
                    root.refresh();
            }
        }
        // Se udevadm terminasse per qualche motivo, lo riavviamo dopo un attimo.
        onExited: restart.start()
    }

    Timer {
        id: restart

        interval: 2000
        onTriggered: monitor.running = true
    }
}
