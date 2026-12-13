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

    // Due sezioni (memorizzate / disponibili) in un'unica area che scorre oltre l'altezza massima.
    Flickable {
        id: list

        readonly property int count: NetworkService.networks.length

        visible: NetworkService.wifiEnabled && NetworkService.wifiAvailable
        width: parent.width
        height: Math.min(contentHeight, Theme.quickSettings.listMaxHeight)
        contentHeight: sections.implicitHeight
        clip: true
        boundsBehavior: Flickable.StopAtBounds

        Behavior on height {
            SpatialAnim {
                speed: "fast"
            }
        }

        Column {
            id: sections

            width: list.width
            spacing: Theme.spacing.xs

            SectionLabel {
                visible: NetworkService.knownNetworks.length > 0
                text: "Reti memorizzate"
            }

            Repeater {
                model: NetworkService.knownNetworks

                WifiNetworkRow {
                    required property var modelData

                    width: sections.width
                    network: modelData
                    expanded: root.expandedName === modelData.name
                    onToggleExpanded: root.expandedName = expanded ? "" : modelData.name
                }
            }

            SectionLabel {
                topPadding: NetworkService.knownNetworks.length > 0 ? Theme.spacing.sm : 0
                text: "Reti disponibili"
            }

            Repeater {
                model: NetworkService.otherNetworks

                WifiNetworkRow {
                    required property var modelData

                    width: sections.width
                    network: modelData
                    expanded: root.expandedName === modelData.name
                    onToggleExpanded: root.expandedName = expanded ? "" : modelData.name
                }
            }

            // La scansione impiega qualche secondo: nel frattempo lo diciamo.
            StyledText {
                visible: NetworkService.otherNetworks.length === 0
                width: sections.width
                text: "Ricerca delle reti…"
                color: Theme.onSurfaceVariant
                font.pixelSize: Theme.font.bodyMedium
                leftPadding: Theme.spacing.lg
                bottomPadding: Theme.spacing.sm
            }
        }
    }
}
