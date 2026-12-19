// Meteo del desktop: scheda tinta col colore della condizione (come la pill), con icona grande,
// temperatura, condizione, località e minima/massima di oggi. Clic = pannello meteo.
import QtQuick
import qs.common
import qs.components
import qs.services

Rectangle {
    id: root

    readonly property var today: Weather.days[0] ?? null

    implicitWidth: Theme.desktop.weatherWidth
    implicitHeight: content.implicitHeight + Theme.spacing.lg * 2
    radius: Theme.shape.extraLarge
    color: Weather.ready ? Weather.surfaceFor(Weather.condition, Theme.surfaceContainer) : Theme.surfaceContainer
    opacity: Theme.desktop.cardOpacity

    Behavior on color {
        ColorAnim {}
    }

    Column {
        id: content

        anchors.left: parent.left
        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter
        anchors.margins: Theme.spacing.lg
        spacing: Theme.spacing.xs

        Row {
            spacing: Theme.spacing.md

            MaterialIcon {
                anchors.verticalCenter: parent.verticalCenter
                icon: Weather.icon
                fill: 1
                size: Theme.desktop.iconLarge
                color: Weather.hue
            }
            StyledText {
                anchors.verticalCenter: parent.verticalCenter
                text: Weather.temperature
                font.family: Theme.titleFontFamily
                font.pixelSize: Theme.font.displayMedium
                font.weight: Theme.weight.bold
            }
        }

        StyledText {
            width: parent.width
            elide: Text.ElideRight
            text: Weather.label
            font.pixelSize: Theme.font.titleMedium
            font.weight: Theme.weight.semibold
        }

        StyledText {
            width: parent.width
            elide: Text.ElideRight
            text: Settings.weather.name + (root.today ? ` · ${Weather.formatTemp(root.today.min)} / ${Weather.formatTemp(root.today.max)}` : "")
            color: Theme.onSurfaceVariant
            font.pixelSize: Theme.font.bodyMedium
        }
    }

    TapHandler {
        onTapped: GlobalStates.toggle("weather", null)
    }
}
