// Pill degli indicatori di sistema: rete, Bluetooth (se acceso), volume, luminosità, batteria.
// Clic = si espande nei quick settings (StatusPanel). Clic su un'icona apre direttamente la
// sua pagina (rete → Wi-Fi, Bluetooth, volume/luminosità → Suono). Rotellina su
// volume/luminosità = regola; clic centrale o destro sul volume = muto.
import QtQuick
import Quickshell
import qs.common
import qs.components
import qs.modules.quicksettings
import qs.services

ExpandingPill {
    id: root

    required property ShellScreen screen
    readonly property list<string> pages: ["quicksettings", "audio", "wifi", "bluetooth", "account", "performance"]

    function show(page: string): void {
        // Riclic su un'icona con il pannello già aperto = chiudi (come ogni pill).
        if (expanded)
            GlobalStates.close();
        else
            GlobalStates.open(page, screen);
    }

    expanded: GlobalStates.panelScreen === screen && pages.includes(GlobalStates.openPanel)
    anchorSide: "right"
    panel: Component {
        StatusPanel {}
    }
    padding: Theme.spacing.xs
    spacing: 0
    onPillClicked: show("quicksettings")

    StatusIcon {
        icon: NetworkService.icon
        fill: 1
        onClicked: root.show("wifi")
    }

    StatusIcon {
        visible: BluetoothService.enabled
        icon: BluetoothService.icon
        fill: 1
        onClicked: root.show("bluetooth")
    }

    StatusIcon {
        icon: Audio.icon
        // Pieno quando l'audio è attivo, vuoto quando è muto: piccolo segnale visivo in più.
        fill: Audio.muted ? 0 : 1
        onClicked: root.show("audio")
        onSecondaryClicked: Audio.toggleMute()
        onScrolled: steps => Audio.changeVolume(steps * Audio.step)
    }

    StatusIcon {
        visible: Brightness.available
        icon: Brightness.icon
        fill: 1
        onClicked: root.show("audio")
        onScrolled: steps => Brightness.changeBrightness(steps * Brightness.step)
    }

    BatteryIndicator {
        visible: Battery.available
        onClicked: root.show("quicksettings")
    }
}
