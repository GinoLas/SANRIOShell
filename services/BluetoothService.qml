pragma Singleton
// Bluetooth tramite il modulo nativo Quickshell.Bluetooth (BlueZ via D-Bus).
// Se il servizio di sistema bluetoothd non è attivo non c'è nessun adattatore: `available` è
// falso e l'interfaccia lo dice. Associazione: pair() → trusted → connect() appena associato.
// Agente: Quickshell non registra un "agente" BlueZ (chi risponde a "accetti l'associazione?",
// "autorizzi questo servizio?"); senza, l'associazione fallisce e i dispositivi si staccano subito.
// Teniamo quindi in vita `bluetoothctl` come agente e rispondiamo noi: "sì" solo per poco
// dopo che l'utente ha chiesto un'associazione, "no" in ogni altro caso (sicurezza).
import QtQuick
import Quickshell
import Quickshell.Bluetooth
import Quickshell.Io

Singleton {
    id: root

    readonly property BluetoothAdapter adapter: Bluetooth.defaultAdapter
    readonly property bool available: adapter !== null
    readonly property bool enabled: adapter?.enabled ?? false
    readonly property bool discovering: adapter?.discovering ?? false

    readonly property list<BluetoothDevice> devices: adapter ? adapter.devices.values : []
    // Associati: collegati prima, poi per nome.
    readonly property list<BluetoothDevice> pairedDevices: devices.filter(d => d.paired || d.bonded).sort((a, b) => (b.connected - a.connected) || a.name.localeCompare(b.name))
    // Trovati dalla ricerca e non ancora associati (solo quelli con un nome leggibile).
    readonly property list<BluetoothDevice> availableDevices: devices.filter(d => !d.paired && !d.bonded && d.deviceName !== "")
    readonly property list<BluetoothDevice> connectedDevices: devices.filter(d => d.connected)

    // Dispositivi in attesa di connessione dopo l'associazione.
    property list<BluetoothDevice> _connectAfterPair: []

    // Finestra in cui l'agente accetta le richieste: aperta da un'associazione chiesta dall'utente.
    readonly property bool pairingWindow: pairingTimer.running
    property string _agentBuffer: ""

    Timer {
        id: pairingTimer

        interval: 60000
    }

    Process {
        id: agent

        running: root.available
        command: ["bluetoothctl"]
        stdinEnabled: true
        // bluetoothctl registra da solo un agente all'avvio; lo rendiamo quello predefinito.
        onStarted: write("default-agent\n")
        // Le domande ("… (yes/no): ") non finiscono con un a capo: niente divisione per righe,
        // si accumula l'output e si cerca la domanda.
        stdout: SplitParser {
            splitMarker: ""
            onRead: data => root._agentOutput(data)
        }
    }

    function _agentOutput(data: string): void {
        _agentBuffer = (_agentBuffer + data).slice(-512);
        if (_agentBuffer.includes("(yes/no)")) {
            agent.write(pairingWindow ? "yes\n" : "no\n");
            _agentBuffer = "";
        }
    }

    readonly property string icon: !enabled ? "bluetooth_disabled" : connectedDevices.length > 0 ? "bluetooth_connected" : "bluetooth"
    readonly property string statusText: {
        if (!available)
            return "Non disponibile";
        if (!enabled)
            return "Disattivato";
        if (connectedDevices.length === 1)
            return connectedDevices[0].name + (connectedDevices[0].batteryAvailable ? ` · ${batteryPercent(connectedDevices[0])}%` : "");
        if (connectedDevices.length > 1)
            return `${connectedDevices.length} dispositivi`;
        return "Nessun dispositivo";
    }

    function setEnabled(on: bool): void {
        if (adapter)
            adapter.enabled = on;
    }

    function toggle(): void {
        setEnabled(!enabled);
    }

    function setDiscovering(on: bool): void {
        // Già nello stato chiesto (es. dopo un ricaricamento): BlueZ risponderebbe con un errore.
        if (adapter && adapter.enabled && adapter.discovering !== on)
            adapter.discovering = on;
    }

    // Clic su un dispositivo: associato → collega/scollega; nuovo → associa e poi collega.
    function activate(device: BluetoothDevice): void {
        if (device.paired || device.bonded) {
            if (device.connected) {
                device.disconnect();
            } else {
                // Fidato = BlueZ non chiede il permesso a ogni riconnessione (audio, ecc.).
                device.trusted = true;
                if (isAudio(device))
                    connectAsSpeaker(device);
                else
                    device.connect();
            }
        } else if (device.pairing) {
            device.cancelPair();
        } else {
            _connectAfterPair = [..._connectAfterPair, device];
            pairingTimer.restart();
            device.pair();
        }
    }

    // Dispositivi audio (casse, cuffie, Echo…).
    function isAudio(device: BluetoothDevice): bool {
        return /audio|headset|headphone|speaker/.test(device?.icon ?? "");
    }

    // Collegati ma non usabili come uscita: alcuni (es. Echo Dot) si collegano "al contrario",
    // cioè mandano audio AL PC (profilo "Gateway audio"). Il pannello volume li propone.
    readonly property list<BluetoothDevice> speakerCandidates: connectedDevices.filter(d => isAudio(d) && !Audio.sinks.some(n => (n.name ?? "").includes(d.address.replace(/:/g, "_"))))
    // Indirizzo del dispositivo che si sta ricollegando come altoparlante ("" = nessuno).
    property string switchingAddress: ""

    // Collega chiedendo il profilo "Audio Sink" (il dispositivo fa da altoparlante del PC).
    // Se è già collegato nel verso sbagliato, prima lo scollega: il canale audio è uno solo.
    // Se il dispositivo rifiuta quel profilo, collegamento normale.
    function connectAsSpeaker(device: BluetoothDevice): void {
        if (speakerSwitcher.running)
            return;
        switchingAddress = device.address;
        speakerSwitcher.command = ["sh", "-c", `if bluetoothctl info "$1" | grep -q "Connected: yes"; then bluetoothctl disconnect "$1"; sleep 2; fi; bluetoothctl connect "$1" ${audioSinkUuid} || bluetoothctl connect "$1"`, "sh", device.address];
        speakerSwitcher.running = true;
    }

    readonly property string audioSinkUuid: "0000110b-0000-1000-8000-00805f9b34fb"

    Process {
        id: speakerSwitcher

        onExited: root.switchingAddress = ""
    }

    function forget(device: BluetoothDevice): void {
        device.forget();
    }

    function deviceIcon(device: BluetoothDevice): string {
        const i = device.icon;
        if (i.includes("headset") || i.includes("headphone"))
            return "headphones";
        if (i.includes("audio") || i.includes("speaker"))
            return "speaker";
        if (i.includes("keyboard"))
            return "keyboard";
        if (i.includes("mouse"))
            return "mouse";
        if (i.includes("phone"))
            return "smartphone";
        if (i.includes("computer"))
            return "computer";
        if (i.includes("gaming") || i.includes("joystick"))
            return "sports_esports";
        if (i.includes("watch"))
            return "watch";
        return "bluetooth";
    }

    function batteryPercent(device: BluetoothDevice): int {
        return Math.round(device.battery * 100);
    }

    // Icona Material della batteria (verticale, a tacche) per una percentuale 0–1.
    function batteryIcon(level: real): string {
        if (level >= 0.95)
            return "battery_full";
        if (level <= 0.05)
            return "battery_0_bar";
        return `battery_${Math.max(1, Math.min(6, Math.round(level * 7)))}_bar`;
    }

    function stateText(device: BluetoothDevice): string {
        if (device.pairing)
            return "Associazione…";
        switch (device.state) {
        case BluetoothDeviceState.Connecting:
            return "Connessione…";
        case BluetoothDeviceState.Disconnecting:
            return "Disconnessione…";
        case BluetoothDeviceState.Connected:
            return "Connesso";
        default:
            return device.paired || device.bonded ? "Non connesso" : "";
        }
    }

    // Appena un dispositivo appena associato risulta "paired", lo rendiamo fidato e lo colleghiamo.
    Instantiator {
        model: root._connectAfterPair

        Connections {
            required property BluetoothDevice modelData

            target: modelData
            function onPairedChanged(): void {
                if (!modelData.paired)
                    return;
                modelData.trusted = true;
                modelData.connect();
                root._connectAfterPair = root._connectAfterPair.filter(d => d !== modelData);
                if (root._connectAfterPair.length === 0)
                    pairingTimer.stop();
            }
        }
    }
}
