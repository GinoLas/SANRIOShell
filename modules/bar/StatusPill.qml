// Pill degli indicatori di sistema: volume, luminosità, batteria.
// Clic = si espande nel pannello Suono (AudioPanel). Rotellina su volume/luminosità = regola;
// clic centrale o destro sul volume = muto.
import QtQuick
import Quickshell
import qs.common
import qs.components
import qs.modules.panels
import qs.services

ExpandingPill {
    id: root

    required property ShellScreen screen

    expanded: GlobalStates.isOpen("audio", screen)
    anchorSide: "right"
    panel: Component {
        AudioPanel {}
    }
    padding: Theme.spacing.xs
    spacing: 0
    onPillClicked: GlobalStates.toggle("audio", screen)

    StatusIcon {
        icon: Audio.icon
        // Pieno quando l'audio è attivo, vuoto quando è muto: piccolo segnale visivo in più.
        fill: Audio.muted ? 0 : 1
        onClicked: GlobalStates.toggle("audio", root.screen)
        onSecondaryClicked: Audio.toggleMute()
        onScrolled: steps => Audio.changeVolume(steps * Audio.step)
    }

    StatusIcon {
        visible: Brightness.available
        icon: Brightness.icon
        fill: 1
        onClicked: GlobalStates.toggle("audio", root.screen)
        onScrolled: steps => Brightness.changeBrightness(steps * Brightness.step)
    }

    BatteryIndicator {
        visible: Battery.available
        onClicked: GlobalStates.toggle("audio", root.screen)
    }
}
