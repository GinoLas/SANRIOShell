// Sezione "Uscita" del pannello volume: i dispositivi di uscita (quello attivo evidenziato,
// clic su un altro per spostarci l'audio) e, sotto, i dispositivi Bluetooth audio collegati
// "al contrario" (mandano audio al PC, es. Echo Dot): clic = ricollegali come altoparlante.
import QtQuick
import Quickshell.Bluetooth
import qs.common
import qs.services

Column {
    id: root

    spacing: Theme.spacing.xxs

    Repeater {
        model: Audio.sinks

        AudioDeviceRow {
            required property var modelData

            width: root.width
            icon: Audio.deviceIcon(modelData)
            title: Audio.nodeName(modelData)
            current: modelData === Audio.sink
            onClicked: Audio.setDefaultSink(modelData)
        }
    }

    Repeater {
        model: BluetoothService.speakerCandidates

        AudioDeviceRow {
            required property BluetoothDevice modelData
            readonly property bool switching: BluetoothService.switchingAddress === modelData.address

            width: root.width
            icon: "bluetooth"
            title: modelData.name
            subtitle: switching ? "Collegamento come altoparlante…" : "Manda audio al PC · clic per usarlo come altoparlante"
            busy: switching
            onClicked: BluetoothService.connectAsSpeaker(modelData)
        }
    }
}
