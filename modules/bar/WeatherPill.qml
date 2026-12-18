// Pill del meteo, a destra dei workspace: icona e temperatura, tinta del colore della condizione
// (sole ambra, pioggia blu, temporale viola…). Clic = si espande nel pannello meteo.
// Senza località mostra solo un'icona: il pannello si apre sul campo per sceglierla.
import QtQuick
import Quickshell
import qs.common
import qs.components
import qs.modules.panels
import qs.services

ExpandingPill {
    id: root

    required property ShellScreen screen

    expanded: GlobalStates.isOpen("weather", screen)
    hoverable: true
    padding: Theme.spacing.md
    surfaceColor: Weather.ready ? Weather.surfaceFor(Weather.condition, Theme.surfaceContainer) : Theme.surfaceContainer
    panel: Component {
        WeatherPanel {}
    }
    onPillClicked: GlobalStates.toggle("weather", screen)

    Behavior on surfaceColor {
        ColorAnim {}
    }

    MaterialIcon {
        anchors.verticalCenter: parent.verticalCenter
        icon: !Weather.hasLocation ? "add_location" : Weather.ready ? Weather.icon : "cloud_sync"
        fill: 1
        color: Weather.ready ? Theme.onSurface : Theme.onSurfaceVariant
    }

    StyledText {
        anchors.verticalCenter: parent.verticalCenter
        visible: Weather.ready
        text: Weather.temperature
        font.pixelSize: Theme.font.titleMedium
        font.weight: Theme.weight.bold
    }
}
