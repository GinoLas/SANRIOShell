// Pill con ora e data, all'estrema destra della barra. Clic = si espande nel calendario.
// SystemClock con precisione ai minuti: la shell si "sveglia" solo una volta al minuto.
import QtQuick
import Quickshell
import qs.common
import qs.components
import qs.modules.panels

ExpandingPill {
    id: root

    required property ShellScreen screen

    expanded: GlobalStates.isOpen("calendar", screen)
    anchorSide: "right"
    hoverable: true
    padding: Theme.spacing.md
    panel: Component {
        CalendarPanel {}
    }
    onPillClicked: GlobalStates.toggle("calendar", screen)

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
