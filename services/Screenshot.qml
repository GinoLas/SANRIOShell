pragma Singleton
// Screenshot e registrazioni dello schermo. La scelta (regione, finestra, schermo) la fa
// ScreenshotOverlay; qui si scatta con grim (o si registra con wf-recorder, se installato),
// si salva in ~/Pictures/Screenshots, si copia l'immagine negli appunti e si manda una
// notifica con l'anteprima e i pulsanti Apri / Cartella.
import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import qs.common

Singleton {
    id: root

    readonly property string directory: `${User.picturesRoot}/Screenshots`
    // wf-recorder presente? (la registrazione compare solo in quel caso)
    property bool canRecord: false
    readonly property bool recording: recorder.running
    property real recordingStarted: 0
    // Finestre visibili sul monitor scelto, per la modalità "finestra" (coordinate globali).
    property var windows: []

    // Nuovo screenshot salvato su disco (la raccolta del launcher si aggiorna).
    signal saved

    function _stamp(): string {
        return Qt.formatDateTime(new Date(), "yyyy-MM-dd_HH-mm-ss");
    }

    // geometry: "x,y wxh" in coordinate globali (logiche); output: nome del monitor se schermo intero.
    function capture(geometry: string, output: string): void {
        if (shot.running)
            return;
        const file = `${directory}/Screenshot_${_stamp()}.png`;
        const target = output !== "" ? `-o '${output}'` : `-g '${geometry}'`;
        shot.file = file;
        shot.command = ["sh", "-c", `mkdir -p "$1" && grim ${target} "$2" && wl-copy --type image/png < "$2"`, "sh", directory, file];
        // Si aspetta che la finestra di selezione sia sparita dallo schermo.
        shotDelay.restart();
    }

    function startRecording(geometry: string, output: string): void {
        if (!canRecord || recorder.running)
            return;
        const file = `${directory}/Registrazione_${_stamp()}.mp4`;
        recorder.file = file;
        recorder.command = ["sh", "-c", `mkdir -p "$1" && exec wf-recorder ${output !== "" ? `-o '${output}'` : `-g '${geometry}'`} -f "$2"`, "sh", directory, file];
        recordDelay.restart();
    }

    function stopRecording(): void {
        if (recorder.running)
            // SIGINT: wf-recorder chiude il file in modo corretto (con SIGTERM il video resterebbe rovinato).
            Quickshell.execDetached(["kill", "-INT", String(recorder.processId)]);
    }

    // Elenco delle finestre del workspace visibile su un monitor (per la modalità "finestra").
    function loadWindows(monitorName: string): void {
        clients.monitorName = monitorName;
        clients.running = true;
    }

    function _notify(file: string, video: bool): void {
        const name = file.split("/").pop();
        const title = video ? "Registrazione salvata" : "Screenshot salvato";
        const body = video ? name : `${name} · copiato negli appunti`;
        // notify-send con -A aspetta la risposta: gira staccato e apre il file o la cartella se richiesto.
        Quickshell.execDetached(["sh", "-c", `a=$(notify-send -a "${title}" ${video ? "" : `-h "string:image-path:$1"`} -i "${video ? "video-x-generic" : "$1"}" -A open=Apri -A folder=Cartella "${title}" "$2"); case "$a" in open) xdg-open "$1";; folder) xdg-open "$3";; esac`, "sh", file, body, directory]);
    }

    Timer {
        id: shotDelay

        interval: Motion.screenshotHideDelay
        onTriggered: shot.running = true
    }

    Timer {
        id: recordDelay

        interval: Motion.screenshotHideDelay
        onTriggered: {
            root.recordingStarted = Date.now();
            recorder.running = true;
        }
    }

    Process {
        id: shot

        property string file: ""

        onExited: code => {
            if (code === 0) {
                root._notify(file, false);
                root.saved();
            } else
                console.warn("Screenshot non riuscito, codice", code);
        }
    }

    Process {
        id: recorder

        property string file: ""

        onExited: code => root._notify(file, true)
    }

    Process {
        running: true
        command: ["sh", "-c", "command -v wf-recorder"]
        onExited: code => root.canRecord = code === 0
    }

    Process {
        id: clients

        property string monitorName: ""

        command: ["hyprctl", "clients", "-j"]
        stdout: StdioCollector {
            onStreamFinished: {
                const mon = Hyprland.monitors.values.find(m => m.name === clients.monitorName);
                const ws = mon?.activeWorkspace?.id;
                try {
                    root.windows = JSON.parse(text).filter(c => c.mapped && !c.hidden && c.workspace.id === ws).map(c => ({
                                x: c.at[0],
                                y: c.at[1],
                                width: c.size[0],
                                height: c.size[1],
                                title: c.title,
                                floating: c.floating
                            }))
                    // Le flottanti stanno sopra: vanno controllate per prime.
                    .sort((a, b) => b.floating - a.floating);
                } catch (e) {
                    root.windows = [];
                }
            }
        }
    }
}
