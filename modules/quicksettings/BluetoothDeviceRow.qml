// Riga di un dispositivo Bluetooth: tipo (icona), nome, stato e batteria se disponibile.
// Clic = collega/scollega (associato) o associa (nuovo); cestino = dimentica.
import QtQuick
import Quickshell.Bluetooth
import qs.common
import qs.components
import qs.services

ListRow {
    id: root

    required property BluetoothDevice device
    readonly property bool paired: device.paired || device.bonded

    icon: BluetoothService.deviceIcon(device)
    title: device.name
    subtitle: BluetoothService.stateText(device)
    highlighted: device.connected
    busy: device.pairing || device.state === BluetoothDeviceState.Connecting || device.state === BluetoothDeviceState.Disconnecting
    onClicked: BluetoothService.activate(device)

    IconButton {
        anchors.verticalCenter: parent.verticalCenter
        visible: root.paired
        flat: true
        size: Theme.iconButtonSize - Theme.spacing.sm
        icon: "delete"
        iconColor: root.fg
        onClicked: BluetoothService.forget(root.device)
    }
}
