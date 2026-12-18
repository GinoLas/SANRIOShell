// Scelta della località del meteo: campo di ricerca (Invio = cerca) e risultati del geocoding
// di Open-Meteo; un clic su un risultato la salva in settings.json e scarica le previsioni.
import QtQuick
import qs.common
import qs.components
import qs.services

Column {
    id: root

    signal chosen

    spacing: Theme.spacing.sm

    Component.onCompleted: field.focusInput()

    StyledTextField {
        id: field

        width: parent.width
        icon: "search"
        placeholder: "Cerca una città e premi Invio"
        onAccepted: Weather.search(text)
    }

    StyledText {
        visible: Weather.searching || (Weather.error !== "" && Weather.results.length === 0)
        leftPadding: Theme.spacing.sm
        text: Weather.searching ? "Ricerca…" : Weather.error
        color: Theme.onSurfaceVariant
        font.pixelSize: Theme.font.bodyMedium
    }

    Repeater {
        model: Weather.results

        ListRow {
            required property var modelData

            width: root.width
            icon: "location_on"
            title: modelData.name
            subtitle: modelData.region
            onClicked: {
                Weather.setLocation(modelData);
                root.chosen();
            }
        }
    }
}
