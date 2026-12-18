// Prossime 24 ore del meteo, scorrevoli in orizzontale: ora, icona, temperatura e (se c'è)
// la probabilità di pioggia. La prima colonna è "Ora".
import QtQuick
import qs.common
import qs.components
import qs.services

ListView {
    id: root

    implicitHeight: contentItem.childrenRect.height
    orientation: ListView.Horizontal
    clip: true
    boundsBehavior: Flickable.StopAtBounds
    model: Weather.hours

    delegate: Column {
        required property var modelData
        required property int index

        width: Theme.weather.hourWidth
        spacing: Theme.spacing.xs

        StyledText {
            anchors.horizontalCenter: parent.horizontalCenter
            text: index === 0 ? "Ora" : modelData.time.slice(11, 16)
            color: Theme.onSurfaceVariant
            font.pixelSize: Theme.font.labelMedium
        }
        MaterialIcon {
            anchors.horizontalCenter: parent.horizontalCenter
            icon: Weather.iconFor(modelData.code, modelData.isDay)
            fill: 1
            color: Weather.hueFor(Weather.categoryFor(modelData.code, modelData.isDay))
        }
        StyledText {
            anchors.horizontalCenter: parent.horizontalCenter
            text: Weather.formatTemp(modelData.temperature)
            font.pixelSize: Theme.font.labelLarge
            font.weight: Theme.weight.semibold
        }
        StyledText {
            anchors.horizontalCenter: parent.horizontalCenter
            text: modelData.rain > 0 ? `${modelData.rain}%` : " "
            color: Theme.weather.rain
            font.pixelSize: Theme.font.labelSmall
        }
    }

    // Rotellina = scorrimento orizzontale.
    WheelHandler {
        onWheel: event => root.flick(event.angleDelta.y * 8, 0)
    }
}
