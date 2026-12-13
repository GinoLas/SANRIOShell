// Pagina Bluetooth: interruttore, dispositivi associati (clic = collega/scollega, cestino =
// dimentica) e dispositivi trovati dalla ricerca (clic = associa e collega). La ricerca parte
// da sola quando la pagina è aperta e si ferma alla chiusura, come su Android.
import QtQuick
import qs.common
import qs.components
import qs.services

Column {
    id: root

    spacing: Theme.spacing.md

    // Ricerca attiva mentre la pagina è visibile e il Bluetooth è acceso.
    readonly property bool wantDiscovery: BluetoothService.enabled
    onWantDiscoveryChanged: BluetoothService.setDiscovering(wantDiscovery)
    Component.onCompleted: BluetoothService.setDiscovering(wantDiscovery)
    Component.onDestruction: BluetoothService.setDiscovering(false)

    PanelHeader {
        width: parent.width
        title: "Bluetooth"
        subtitle: BluetoothService.statusText
        showBack: true
        onBackClicked: GlobalStates.open("quicksettings", GlobalStates.panelScreen)
        onClicked: GlobalStates.close()

        M3Switch {
            visible: BluetoothService.available
            checked: BluetoothService.enabled
            onToggled: BluetoothService.toggle()
        }
    }

    StyledText {
        visible: !BluetoothService.enabled
        width: parent.width
        wrapMode: Text.WordWrap
        text: BluetoothService.available ? "Bluetooth disattivato" : "Il servizio Bluetooth del sistema non è attivo (bluetooth.service)."
        color: Theme.onSurfaceVariant
        horizontalAlignment: Text.AlignHCenter
        topPadding: Theme.spacing.lg
        bottomPadding: Theme.spacing.lg
    }

    Column {
        visible: BluetoothService.enabled && BluetoothService.pairedDevices.length > 0
        width: parent.width
        spacing: Theme.spacing.xs

        SectionLabel {
            text: "Dispositivi memorizzati"
        }

        Repeater {
            model: BluetoothService.pairedDevices

            BluetoothDeviceRow {
                required property var modelData

                width: root.width
                device: modelData
            }
        }
    }

    Column {
        visible: BluetoothService.enabled
        width: parent.width
        spacing: Theme.spacing.xs

        Item {
            width: parent.width
            height: Math.max(available.implicitHeight, rescan.height)

            SectionLabel {
                id: available

                anchors.verticalCenter: parent.verticalCenter

                text: "Dispositivi disponibili"
            }

            // Indicatore della ricerca in corso: tre puntini che pulsano.
            Row {
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                spacing: Theme.spacing.xs
                visible: BluetoothService.discovering

                Repeater {
                    model: 3

                    Rectangle {
                        required property int index

                        width: Theme.spacing.xs + Theme.spacing.xxs
                        height: width
                        radius: width / 2
                        color: Theme.primary

                        SequentialAnimation on opacity {
                            running: BluetoothService.discovering
                            loops: Animation.Infinite

                            PauseAnimation {
                                duration: index * Motion.effectsDefaultDuration
                            }
                            EffectAnim {
                                to: 0.2
                                speed: "slow"
                            }
                            EffectAnim {
                                to: 1
                                speed: "slow"
                            }
                        }
                    }
                }
            }

            // Ricerca ferma (BlueZ la interrompe da sé dopo un po'): pulsante per farla ripartire.
            IconButton {
                id: rescan

                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                visible: !BluetoothService.discovering
                flat: true
                size: Theme.iconButtonSize - Theme.spacing.sm
                icon: "refresh"
                iconColor: Theme.primary
                onClicked: BluetoothService.setDiscovering(true)
            }
        }

        ListView {
            id: list

            width: parent.width
            height: Math.min(contentHeight, Theme.quickSettings.listMaxHeight / 2)
            clip: true
            spacing: Theme.spacing.xxs
            boundsBehavior: Flickable.StopAtBounds
            model: BluetoothService.availableDevices

            Behavior on height {
                SpatialAnim {
                    speed: "fast"
                }
            }

            delegate: BluetoothDeviceRow {
                required property var modelData

                width: list.width
                device: modelData
            }
        }

        StyledText {
            visible: list.count === 0
            width: parent.width
            text: BluetoothService.discovering ? "Ricerca in corso…" : "Nessun dispositivo trovato · premi ↻ per cercare ancora"
            color: Theme.onSurfaceVariant
            horizontalAlignment: Text.AlignHCenter
            topPadding: Theme.spacing.sm
        }
    }
}
