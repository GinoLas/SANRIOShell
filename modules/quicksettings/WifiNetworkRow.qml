// Riga di una rete Wi-Fi: intensità del segnale, lucchetto se protetta, stato.
// Si "apre" sotto per: password (rete protetta nuova) oppure Disconnetti/Dimentica.
import QtQuick
import Quickshell.Networking
import qs.common
import qs.components
import qs.services

ListRow {
    id: root

    required property var network
    readonly property bool secure: NetworkService.isSecure(network)
    readonly property bool needsPassword: secure && !network.known
    readonly property bool failed: NetworkService.errorNetwork === network.name
    readonly property bool working: network.stateChanging || network.state === ConnectionState.Connecting

    signal toggleExpanded

    icon: NetworkService.signalIcon(network.signalStrength)
    title: network.name
    highlighted: network.connected
    busy: working
    subtitle: {
        if (failed)
            return NetworkService.errorText;
        if (network.state === ConnectionState.Connecting)
            return "Connessione…";
        if (network.state === ConnectionState.Disconnecting)
            return "Disconnessione…";
        if (network.connected)
            return "Connessa";
        if (network.known)
            return "Salvata";
        return secure ? "Protetta" : "Aperta";
    }
    subtitleColor: failed ? Theme.error : highlighted ? Theme.onPrimaryContainer : Theme.onSurfaceVariant

    // Rete aperta o nota non connessa: si connette subito. Negli altri casi apre le opzioni.
    onClicked: {
        if (!network.connected && !needsPassword && !expanded)
            NetworkService.connect(network);
        else
            toggleExpanded();
    }

    MaterialIcon {
        anchors.verticalCenter: parent.verticalCenter
        visible: root.secure
        icon: "lock"
        size: Theme.icon.small
        color: root.fg
        opacity: Theme.opacity.hint
    }

    // Opzioni della rete nota (anche non connessa): apribili dalla freccia.
    IconButton {
        anchors.verticalCenter: parent.verticalCenter
        visible: root.network.known || root.network.connected
        flat: true
        size: Theme.iconButtonSize - Theme.spacing.sm
        icon: root.expanded ? "expand_less" : "expand_more"
        iconColor: root.fg
        onClicked: root.toggleExpanded()
    }

    expansion: Loader {
        width: parent.width
        active: root.expanded
        sourceComponent: root.needsPassword && !root.network.connected ? passwordForm : actions
    }

    Component {
        id: passwordForm

        Column {
            spacing: Theme.spacing.sm

            function submit(): void {
                if (field.text !== "")
                    NetworkService.connectWithPassword(root.network, field.text);
            }

            StyledTextField {
                id: field

                width: parent.width
                placeholder: "Password"
                password: true
                error: root.failed
                onAccepted: parent.submit()
                Component.onCompleted: focusInput()
            }

            Row {
                anchors.right: parent.right
                spacing: Theme.spacing.sm

                TextButton {
                    text: "Annulla"
                    tonal: true
                    onClicked: root.toggleExpanded()
                }

                TextButton {
                    text: "Connetti"
                    enabledButton: field.text.length >= 8
                    onClicked: parent.parent.submit()
                }
            }
        }
    }

    Component {
        id: actions

        Row {
            layoutDirection: Qt.RightToLeft
            spacing: Theme.spacing.sm

            TextButton {
                text: root.network.connected ? "Disconnetti" : "Connetti"
                onClicked: root.network.connected ? NetworkService.disconnect(root.network) : NetworkService.connect(root.network)
            }

            TextButton {
                visible: root.network.known
                text: "Dimentica"
                tonal: true
                onClicked: {
                    NetworkService.forget(root.network);
                    root.toggleExpanded();
                }
            }
        }
    }
}
