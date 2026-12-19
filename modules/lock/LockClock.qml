// Orologio grande del blocco schermo: ore e minuti, sotto la data per esteso e, se c'è una
// località, il meteo (icona, temperatura, condizione) in una pillola traslucida.
import QtQuick
import Quickshell
import qs.common
import qs.components
import qs.services

Column {
    spacing: Theme.spacing.xs

    StyledText {
        anchors.horizontalCenter: parent.horizontalCenter
        text: Qt.formatTime(Clock.date, "HH:mm")
        color: Theme.media.onImage
        font.family: Theme.titleFontFamily
        font.pixelSize: Theme.lock.clockSize
        font.weight: Theme.weight.bold
    }

    StyledText {
        anchors.horizontalCenter: parent.horizontalCenter
        text: {
            const s = Clock.date.toLocaleDateString(Qt.locale("it_IT"), "dddd d MMMM");
            return s.charAt(0).toUpperCase() + s.slice(1);
        }
        color: Theme.media.onImageVariant
        font.pixelSize: Theme.font.titleLarge
        font.weight: Theme.weight.medium
    }

    // Meteo: piccolo margine sopra, bianco come il resto (sopra lo sfondo, non la palette).
    Item {
        anchors.horizontalCenter: parent.horizontalCenter
        visible: Weather.ready
        width: weather.implicitWidth
        height: weather.implicitHeight + Theme.spacing.md

        Rectangle {
            id: weather

            anchors.bottom: parent.bottom
            implicitWidth: weatherRow.implicitWidth + Theme.spacing.lg * 2
            implicitHeight: weatherRow.implicitHeight + Theme.spacing.sm * 2
            radius: height / 2
            color: Theme.media.imageButton

            Row {
                id: weatherRow

                anchors.centerIn: parent
                spacing: Theme.spacing.sm

                MaterialIcon {
                    anchors.verticalCenter: parent.verticalCenter
                    icon: Weather.icon
                    fill: 1
                    color: Theme.media.onImage
                }
                StyledText {
                    anchors.verticalCenter: parent.verticalCenter
                    text: `${Weather.temperature} · ${Weather.label}`
                    color: Theme.media.onImage
                    font.pixelSize: Theme.font.titleMedium
                    font.weight: Theme.weight.semibold
                }
            }
        }
    }
}
