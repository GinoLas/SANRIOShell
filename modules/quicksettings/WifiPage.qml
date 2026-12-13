// Pagina Wi-Fi: interruttore, elenco delle reti (connessa in cima, poi note, poi per segnale).
// Clic su una rete: se aperta o già nota si connette; se protetta e nuova si apre il campo
// password sotto la riga. La rete connessa e quelle note mostrano Disconnetti/Dimentica.
// La scansione è attiva solo mentre questa pagina è aperta.
import QtQuick
import qs.common
import qs.components
import qs.services

Column {
    id: root

    // Nome della rete con la riga aperta ("" = nessuna).
    property string expandedName: ""

    spacing: Theme.spacing.md

    Component.onCompleted: NetworkService.scanning = true
    Component.onDestruction: NetworkService.scanning = false

    PanelHeader {
        width: parent.width
        title: "Wi-Fi"
        subtitle: NetworkService.statusText
        showBack: true
        onBackClicked: GlobalStates.open("quicksettings", GlobalStates.panelScreen)
        onClicked: GlobalStates.close()

        M3Switch {
            visible: NetworkService.wifiAvailable
            checked: NetworkService.wifiEnabled
            onToggled: NetworkService.toggleWifi()
        }
    }

    StyledText {
        visible: !NetworkService.wifiEnabled || !NetworkService.wifiAvailable
        width: parent.width
        text: NetworkService.wifiAvailable ? "Wi-Fi disattivato" : "Nessuna scheda Wi-Fi disponibile"
        color: Theme.onSurfaceVariant
        horizontalAlignment: Text.AlignHCenter
        topPadding: Theme.spacing.lg
        bottomPadding: Theme.spacing.lg
    }

    ListView {
        id: list

        visible: NetworkService.wifiEnabled && NetworkService.wifiAvailable
        width: parent.width
        height: Math.min(contentHeight, Theme.quickSettings.listMaxHeight)
        clip: true
        spacing: Theme.spacing.xxs
        boundsBehavior: Flickable.StopAtBounds
        model: NetworkService.networks

        Behavior on height {
            SpatialAnim {
                speed: "fast"
            }
        }

        delegate: WifiNetworkRow {
            required property var modelData

            width: list.width
            network: modelData
            expanded: root.expandedName === modelData.name
            onToggleExpanded: root.expandedName = expanded ? "" : modelData.name
        }
    }

    StyledText {
        visible: list.visible && list.count === 0
        width: parent.width
        text: "Ricerca delle reti…"
        color: Theme.onSurfaceVariant
        horizontalAlignment: Text.AlignHCenter
    }
}
