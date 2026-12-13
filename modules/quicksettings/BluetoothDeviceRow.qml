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

    // Batteria del dispositivo (se la comunica): icona a tacche + percentuale; rossa sotto il 15%.
    Row {
        anchors.verticalCenter: parent.verticalCenter
        visible: root.device.batteryAvailable
        spacing: 0

        readonly property bool low: root.device.battery <= 0.15
        readonly property color tint: low ? Theme.error : root.fg

        MaterialIcon {
            anchors.verticalCenter: parent.verticalCenter
            icon: BluetoothService.batteryIcon(root.device.battery)
            fill: 1
            size: Theme.icon.small
            color: parent.tint
        }

        StyledText {
            anchors.verticalCenter: parent.verticalCenter
            text: `${BluetoothService.batteryPercent(root.device)}%`
            color: parent.tint
            font.pixelSize: Theme.font.labelLarge
            font.weight: Theme.weight.semibold
        }
    }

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
