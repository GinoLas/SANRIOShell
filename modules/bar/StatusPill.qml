// Pill degli indicatori di sistema: volume, luminosità, batteria.
// Rotellina su volume/luminosità = regola (e compare l'OSD); clic sul volume = muto.
// I pannelli dettagliati arriveranno in Fase 3 (volume/luminosità) e 5 (quick settings).
import QtQuick
import qs.common
import qs.components
import qs.services

Pill {
    id: root

    padding: Theme.spacing.xs
    spacing: 0

    StatusIcon {
        anchors.verticalCenter: parent.verticalCenter
        icon: Audio.icon
        // Pieno quando l'audio è attivo, vuoto quando è muto: piccolo segnale visivo in più.
        fill: Audio.muted ? 0 : 1
        onClicked: Audio.toggleMute()
        onScrolled: steps => Audio.changeVolume(steps * Audio.step)
    }

    StatusIcon {
        anchors.verticalCenter: parent.verticalCenter
        visible: Brightness.available
        icon: Brightness.icon
        fill: 1
        onScrolled: steps => Brightness.changeBrightness(steps * Brightness.step)
    }

    BatteryIndicator {
        anchors.verticalCenter: parent.verticalCenter
        visible: Battery.available
    }
}
