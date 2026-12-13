pragma Singleton
// Rete tramite il modulo nativo Quickshell.Networking (NetworkManager via D-Bus, niente nmcli).
// Espone: Wi-Fi acceso/spento, rete connessa, elenco reti ordinato, connessione con password,
// errori di connessione, stato del cavo. La scansione è attiva solo mentre serve (pagina Wi-Fi).
import QtQuick
import Quickshell
import Quickshell.Networking

Singleton {
    id: root

    readonly property list<var> devices: Networking.devices.values
    readonly property var wifiDevice: devices.find(d => d.type === DeviceType.Wifi) ?? null
    readonly property var wiredDevice: devices.find(d => d.type === DeviceType.Wired) ?? null

    readonly property bool wifiAvailable: wifiDevice !== null && Networking.wifiHardwareEnabled
    readonly property bool wifiEnabled: Networking.wifiEnabled
    readonly property bool wiredConnected: wiredDevice?.connected ?? false

    // Reti visibili: connessa prima, poi quelle note, poi per segnale. Nomi vuoti esclusi.
    readonly property list<var> networks: {
        const list = wifiDevice ? wifiDevice.networks.values.filter(n => n.name !== "") : [];
        return list.sort((a, b) => (b.connected - a.connected) || (b.known - a.known) || (b.signalStrength - a.signalStrength));
    }
    // Memorizzate (con la connessa in cima) e disponibili (mai usate).
    readonly property list<var> knownNetworks: networks.filter(n => n.known || n.connected)
    readonly property list<var> otherNetworks: networks.filter(n => !n.known && !n.connected)
    readonly property var activeNetwork: networks.find(n => n.connected) ?? null
    readonly property string ssid: activeNetwork?.name ?? ""
    readonly property real signal: activeNetwork?.signalStrength ?? 0

    // Accesa dalla pagina Wi-Fi mentre è visibile: la scansione consuma batteria.
    property bool scanning: false
    Binding {
        when: root.wifiDevice !== null
        target: root.wifiDevice
        property: "scannerEnabled"
        value: root.scanning && root.wifiEnabled
    }

    // Ultimo errore di connessione (nome rete → messaggio), azzerato al tentativo successivo.
    property string errorNetwork: ""
    property string errorText: ""

    readonly property string icon: {
        if (wiredConnected && !activeNetwork)
            return "lan";
        if (!wifiEnabled || !wifiAvailable)
            return "signal_wifi_off";
        if (!activeNetwork)
            return "signal_wifi_0_bar";
        return signalIcon(signal);
    }

    readonly property string statusText: {
        if (activeNetwork)
            return activeNetwork.name;
        if (wiredConnected)
            return "Cavo di rete";
        if (!wifiAvailable)
            return "Non disponibile";
        return wifiEnabled ? "Non connesso" : "Disattivato";
    }

    function signalIcon(strength: real): string {
        if (strength > 0.75)
            return "signal_wifi_4_bar";
        if (strength > 0.5)
            return "network_wifi_3_bar";
        if (strength > 0.25)
            return "network_wifi_2_bar";
        return "network_wifi_1_bar";
    }

    function isSecure(network: var): bool {
        return network.security !== WifiSecurityType.Open && network.security !== WifiSecurityType.Owe;
    }

    function setWifiEnabled(on: bool): void {
        Networking.wifiEnabled = on;
    }

    function toggleWifi(): void {
        setWifiEnabled(!wifiEnabled);
    }

    // Rete nota o aperta: si connette direttamente. Altrimenti serve la password (connectWithPsk).
    function connect(network: var): void {
        errorNetwork = "";
        network.connect();
    }

    function connectWithPassword(network: var, password: string): void {
        errorNetwork = "";
        network.connectWithPsk(password);
    }

    function disconnect(network: var): void {
        network.disconnect();
    }

    function forget(network: var): void {
        network.forget();
    }

    function failMessage(reason: int): string {
        switch (reason) {
        case ConnectionFailReason.NoSecrets:
            return "Password errata o mancante";
        case ConnectionFailReason.WifiAuthTimeout:
            return "Autenticazione scaduta";
        case ConnectionFailReason.WifiNetworkLost:
            return "Rete non più raggiungibile";
        default:
            return "Connessione non riuscita";
        }
    }

    // Un Connections per ogni rete visibile, per ricevere connectionFailed.
    Instantiator {
        model: root.networks

        Connections {
            required property var modelData

            target: modelData
            function onConnectionFailed(reason: int): void {
                root.errorNetwork = modelData.name;
                root.errorText = root.failMessage(reason);
            }
        }
    }
}
