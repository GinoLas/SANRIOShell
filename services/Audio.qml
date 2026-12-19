pragma Singleton
// Audio tramite il modulo nativo Pipewire di Quickshell: volume e muto dell'uscita
// predefinita (sink) e muto del microfono predefinito (source). Si aggiorna a eventi:
// qualunque cosa cambi il volume (tasti, wpctl, pavucontrol…) si riflette qui.
import QtQuick
import Quickshell
import Quickshell.Services.Pipewire

Singleton {
    id: root

    readonly property PwNode sink: Pipewire.defaultAudioSink
    readonly property PwNode source: Pipewire.defaultAudioSource

    // I dati audio di un nodo sono disponibili solo quando è "ready" e tracciato.
    readonly property bool ready: sink?.ready ?? false
    readonly property real volume: sink?.audio?.volume ?? 0
    readonly property bool muted: sink?.audio?.muted ?? false
    readonly property bool micMuted: source?.audio?.muted ?? false

    // Volume massimo raggiungibile dalla shell (1.0 = 100%, come "wpctl -l 1" nei tasti).
    readonly property real maxVolume: 1.0
    readonly property real step: 0.05

    readonly property real micVolume: source?.audio?.volume ?? 0

    // Dispositivi di uscita (casse, cuffie…): nodi "veri" (non stream) che ricevono audio.
    readonly property list<PwNode> sinks: Pipewire.nodes.values.filter(n => !n.isStream && n.isSink && n.audio)
    // App che stanno producendo audio: stream in uscita (tipo esatto: isSink vale anche per loro).
    readonly property list<PwNode> appStreams: Pipewire.nodes.values.filter(n => n.type === PwNodeType.AudioOutStream)

    readonly property string icon: muted || volume <= 0.001 ? "volume_off" : volume < 0.34 ? "volume_mute" : volume < 0.67 ? "volume_down" : "volume_up"
    readonly property string micIcon: micMuted ? "mic_off" : "mic"

    function setVolume(value: real): void {
        if (!sink?.audio)
            return;
        // Arrotondiamo a passi del 5%: niente 0.30000000004 e scroll "a scatti" regolari.
        const v = Math.round(Math.max(0, Math.min(maxVolume, value)) / step) * step;
        sink.audio.volume = v;
        if (v > 0 && sink.audio.muted)
            sink.audio.muted = false;
    }

    function changeVolume(delta: real): void {
        setVolume(volume + delta);
    }

    function setMicVolume(value: real): void {
        if (source?.audio)
            source.audio.volume = Math.max(0, Math.min(1, value));
    }

    function setStreamVolume(node: PwNode, value: real): void {
        if (node?.audio)
            node.audio.volume = Math.max(0, Math.min(maxVolume, value));
    }

    // Cambia il dispositivo di uscita predefinito (come sceglierlo in pavucontrol).
    function setDefaultSink(node: PwNode): void {
        Pipewire.preferredDefaultAudioSink = node;
    }

    // App che stanno usando il microfono: stream di cattura audio (Stream/Input/Audio).
    // Esclusi quelli che catturano l'uscita (monitor, es. visualizzatori o pavucontrol)
    // e quelli della shell stessa.
    // Nota: si guarda il tipo esatto; isSink è vero anche per gli stream in uscita (riproduzione).
    readonly property list<PwNode> micUsers: Pipewire.nodes.values.filter(n => n.type === PwNodeType.AudioInStream && n.properties["stream.capture.sink"] !== "true" && n.properties["stream.monitor"] !== "true" && n.properties["application.process.id"] !== String(Quickshell.processId))
    // Nomi delle app senza doppioni (un'app può aprire più stream).
    readonly property var micUserNames: [...new Set(micUsers.map(n => nodeName(n)).filter(s => s !== ""))]

    // Nome leggibile di un nodo: per le app il nome dell'applicazione.
    function nodeName(node: PwNode): string {
        return node?.properties["application.name"] ?? node?.description ?? node?.nickname ?? node?.name ?? "";
    }

    // Icona Material per un dispositivo di uscita. Per il Bluetooth vale il tipo dichiarato dal
    // dispositivo (cassa, cuffie…); altrimenti si deduce dal nome.
    function deviceIcon(node: PwNode): string {
        const d = (node?.description ?? "").toLowerCase() + (node?.name ?? "").toLowerCase();
        const bt = BluetoothService.devices.find(dev => d.includes(dev.address.replace(/:/g, "_").toLowerCase()));
        if (bt)
            return BluetoothService.deviceIcon(bt);
        if (/headphone|headset|cuffi|bluez/.test(d))
            return "headphones";
        if (/hdmi|displayport|monitor/.test(d))
            return "tv";
        return "speaker";
    }

    function toggleMute(): void {
        if (sink?.audio)
            sink.audio.muted = !sink.audio.muted;
    }

    function toggleMicMute(): void {
        if (source?.audio)
            source.audio.muted = !source.audio.muted;
    }

    // Senza tracker Pipewire non invia volume e muto dei nodi (risparmio di risorse).
    PwObjectTracker {
        objects: [root.sink, root.source, ...root.sinks, ...root.appStreams, ...root.micUsers]
    }
}
