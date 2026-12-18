// Prossimi 7 giorni del meteo: giorno, icona, probabilità di pioggia, minima e massima.
import QtQuick
import qs.common
import qs.components
import qs.services

Column {
    id: root

    spacing: Theme.spacing.xs

    Repeater {
        model: Weather.days

        Item {
            required property var modelData
            required property int index

            width: root.width
            height: Theme.iconButtonSize

            StyledText {
                anchors.left: parent.left
                anchors.leftMargin: Theme.spacing.sm
                anchors.verticalCenter: parent.verticalCenter
                text: {
                    if (index === 0)
                        return "Oggi";
                    const s = Qt.locale().toString(new Date(`${modelData.date}T12:00`), "dddd");
                    return s.charAt(0).toUpperCase() + s.slice(1);
                }
                font.pixelSize: Theme.font.bodyLarge
            }

            Row {
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.verticalCenter: parent.verticalCenter
                spacing: Theme.spacing.sm

                MaterialIcon {
                    anchors.verticalCenter: parent.verticalCenter
                    icon: Weather.iconFor(modelData.code, true)
                    fill: 1
                    color: Weather.hueFor(Weather.categoryFor(modelData.code, true))
                }
                StyledText {
                    anchors.verticalCenter: parent.verticalCenter
                    width: Theme.weather.hourWidth
                    text: modelData.rain > 0 ? `${modelData.rain}%` : ""
                    color: Theme.weather.rain
                    font.pixelSize: Theme.font.labelMedium
                }
            }

            StyledText {
                anchors.right: parent.right
                anchors.rightMargin: Theme.spacing.sm
                anchors.verticalCenter: parent.verticalCenter
                text: `${Weather.formatTemp(modelData.min)}  ${Weather.formatTemp(modelData.max)}`
                font.pixelSize: Theme.font.bodyLarge
                font.weight: Theme.weight.semibold
                font.features: ({
                        "tnum": 1
                    })
            }
        }
    }
}
