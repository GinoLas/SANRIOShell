// Pagina principale dei quick settings: utente e batteria, riquadri (Wi-Fi, Bluetooth,
// Non disturbare, Luce notturna, Prestazioni), profilo energetico, volume e luminosità.
// I riquadri con la freccia e la freccia del volume aprono le pagine di dettaglio.
import QtQuick
import qs.common
import qs.components
import qs.services

Column {
    id: root

    function openPage(page: string): void {
        GlobalStates.open(page, GlobalStates.panelScreen);
    }

    spacing: Theme.panel.sectionGap

    // Il riquadro Prestazioni mostra CPU e memoria: si leggono finché questa pagina è aperta.
    Component.onCompleted: Performance.users++
    Component.onDestruction: Performance.users--

    QuickSettingsHeader {
        width: parent.width
    }

    Grid {
        width: parent.width
        columns: 2
        spacing: Theme.spacing.sm

        readonly property real tileWidth: (width - spacing) / 2

        QuickTile {
            width: parent.tileWidth
            icon: NetworkService.wiredConnected && !NetworkService.activeNetwork ? "lan" : NetworkService.wifiEnabled ? NetworkService.icon : "wifi_off"
            title: "Wi-Fi"
            subtitle: NetworkService.statusText
            active: NetworkService.wifiEnabled
            available: NetworkService.wifiAvailable
            hasDetails: true
            onToggled: NetworkService.toggleWifi()
            onDetailsClicked: root.openPage("wifi")
        }

        QuickTile {
            width: parent.tileWidth
            icon: BluetoothService.icon
            title: "Bluetooth"
            subtitle: BluetoothService.statusText
            active: BluetoothService.enabled
            hasDetails: true
            // Senza adattatore (servizio spento) il clic apre comunque la pagina, che spiega il motivo.
            onToggled: BluetoothService.available ? BluetoothService.toggle() : root.openPage("bluetooth")
            onDetailsClicked: root.openPage("bluetooth")
        }

        QuickTile {
            width: parent.tileWidth
            icon: Settings.notifications.doNotDisturb ? "do_not_disturb_on" : "do_not_disturb_off"
            title: "Non disturbare"
            subtitle: Settings.notifications.doNotDisturb ? "Attivo" : "Disattivato"
            active: Settings.notifications.doNotDisturb
            onToggled: Settings.notifications.doNotDisturb = !Settings.notifications.doNotDisturb
        }

        QuickTile {
            width: parent.tileWidth
            icon: "nightlight"
            title: "Luce notturna"
            subtitle: NightLight.enabled ? `${NightLight.temperature} K` : "Disattivata"
            active: NightLight.enabled
            onToggled: NightLight.toggle()
        }
    }

    // Largo quanto la griglia: è l'unico riquadro senza interruttore, apre solo la pagina.
    QuickTile {
        width: parent.width
        icon: "monitoring"
        title: "Prestazioni"
        subtitle: Performance.memTotal > 0 ? `CPU ${Math.round(Performance.cpu * 100)}% · Memoria ${Performance.formatBytes(Performance.memUsed)} di ${Performance.formatBytes(Performance.memTotal)}` : "Lettura…"
        hasDetails: true
        onToggled: root.openPage("performance")
        onDetailsClicked: root.openPage("performance")
    }

    Column {
        width: parent.width
        spacing: Theme.spacing.xs

        SectionLabel {
            text: "Profilo energetico"
        }

        PowerProfileSelector {
            width: parent.width
        }
    }

    Column {
        width: parent.width
        spacing: Theme.spacing.xs

        SectionLabel {
            text: "Volume e luminosità"
        }

        Row {
            width: parent.width
            spacing: Theme.spacing.sm

            M3Slider {
                anchors.verticalCenter: parent.verticalCenter
                width: parent.width - Theme.iconButtonSize - parent.spacing
                value: Audio.muted ? 0 : Audio.volume
                icon: Audio.icon
                onMoved: v => Audio.setVolume(v)
            }

            // Pagina Suono: uscite, microfono, volume per app.
            IconButton {
                anchors.verticalCenter: parent.verticalCenter
                icon: "chevron_right"
                onClicked: root.openPage("audio")
            }
        }

        M3Slider {
            visible: Brightness.available
            width: parent.width - Theme.iconButtonSize - Theme.spacing.sm
            value: Brightness.brightness
            icon: Brightness.icon
            onMoved: v => Brightness.setBrightness(v)
        }
    }
}
