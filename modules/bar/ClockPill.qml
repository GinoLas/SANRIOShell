// Pill con ora e data, all'estrema destra della barra.
// SystemClock con precisione ai minuti: la shell si "sveglia" solo una volta al minuto.
import QtQuick
import Quickshell
import qs.common
import qs.components

Pill {
    id: root

    padding: Theme.spacing.md

    SystemClock {
        id: clock

        precision: SystemClock.Minutes
    }

    StyledText {
        anchors.verticalCenter: parent.verticalCenter
        text: Qt.locale().toString(clock.date, "ddd d MMM")
        color: Theme.onSurfaceVariant
        font.pixelSize: Theme.font.labelLarge
        font.weight: Theme.weight.medium
    }

    StyledText {
        anchors.verticalCenter: parent.verticalCenter
        text: Qt.locale().toString(clock.date, Settings.clock.use24h ? "HH:mm" : "h:mm AP")
        font.pixelSize: Theme.font.titleMedium
        font.weight: Theme.weight.bold
    }
}
