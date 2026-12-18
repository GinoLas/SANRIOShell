// Pannello del meteo: località e condizione, temperatura grande con percepita/umidità/vento,
// prossime 24 ore e 7 giorni. La matita nell'intestazione apre la ricerca della località
// (aperta da sola finché non ce n'è una). Dati: services/Weather.qml (Open-Meteo).
import QtQuick
import qs.common
import qs.components
import qs.services

Item {
    id: root

    property bool editing: !Weather.hasLocation

    implicitWidth: Theme.weather.panelWidth
    implicitHeight: content.implicitHeight

    Column {
        id: content

        width: parent.width
        spacing: Theme.panel.sectionGap

        PanelHeader {
            width: parent.width
            title: Weather.hasLocation ? Settings.weather.name : "Meteo"
            subtitle: Weather.hasLocation ? (Weather.ready ? Weather.label : Weather.loading ? "Aggiornamento…" : Weather.error) : "Scegli una località"
            onClicked: GlobalStates.close()

            IconButton {
                visible: Weather.hasLocation
                icon: "refresh"
                flat: true
                onClicked: Weather.refresh()
            }
            IconButton {
                visible: Weather.hasLocation
                icon: "edit_location_alt"
                flat: true
                checkable: true
                checked: root.editing
                onClicked: root.editing = !root.editing
            }
        }

        Loader {
            width: parent.width
            active: root.editing
            visible: active

            sourceComponent: WeatherLocationEditor {
                onChosen: root.editing = false
            }
        }

        // Adesso: icona e temperatura a sinistra, dettagli a destra.
        Item {
            width: parent.width
            height: Math.max(now.implicitHeight, details.implicitHeight)
            visible: Weather.ready && !root.editing

            Row {
                id: now

                anchors.left: parent.left
                anchors.verticalCenter: parent.verticalCenter
                spacing: Theme.spacing.md

                MaterialIcon {
                    anchors.verticalCenter: parent.verticalCenter
                    icon: Weather.icon
                    fill: 1
                    size: Theme.weather.iconLarge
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

            Column {
                id: details

                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                spacing: Theme.spacing.xxs

                Repeater {
                    model: Weather.ready ? [`Percepita ${Weather.formatTemp(Weather.current.apparent_temperature)}`, `Umidità ${Weather.current.relative_humidity_2m}%`, `Vento ${Math.round(Weather.current.wind_speed_10m)} km/h`] : []

                    StyledText {
                        required property string modelData

                        anchors.right: parent.right
                        text: modelData
                        color: Theme.onSurfaceVariant
                        font.pixelSize: Theme.font.bodyMedium
                    }
                }
            }
        }

        WeatherHourly {
            width: parent.width
            visible: Weather.ready && !root.editing
        }

        WeatherDaily {
            width: parent.width
            visible: Weather.ready && !root.editing
        }
    }
}
