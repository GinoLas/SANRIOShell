// Scelta del fuso orario nelle impostazioni: campo di ricerca ed elenco filtrato (es. "rome",
// "new york"). Clic su un fuso = lo imposta (chiede la password di amministratore).
import QtQuick
import qs.common
import qs.components
import qs.services

Column {
    id: root

    // Fusi che contengono tutte le parole cercate (spazi = "_" nei nomi, es. New_York).
    readonly property var matches: {
        const words = field.text.toLowerCase().split(/\s+/).filter(w => w !== "");
        return DateTime.timezones.filter(tz => {
            const t = tz.toLowerCase().replace(/_/g, " ");
            return words.every(w => t.includes(w));
        });
    }

    spacing: Theme.spacing.sm

    Component.onCompleted: {
        DateTime.loadTimezones();
        field.focusInput();
    }

    StyledTextField {
        id: field

        width: parent.width
        icon: "search"
        placeholder: "Cerca una città (es. Roma, Tokyo, New York)"
    }

    ListView {
        id: list

        width: parent.width
        height: Math.min(contentHeight, Theme.quickSettings.listMaxHeight)
        clip: true
        boundsBehavior: Flickable.StopAtBounds
        model: root.matches

        delegate: ListRow {
            required property string modelData

            width: list.width
            icon: modelData === DateTime.timezone ? "check" : "public"
            title: modelData.replace(/_/g, " ").replace(/\//g, " / ")
            highlighted: modelData === DateTime.timezone
            onClicked: DateTime.setTimezone(modelData)
        }
    }

    StyledText {
        visible: root.matches.length === 0 && DateTime.timezones.length > 0
        width: parent.width
        horizontalAlignment: Text.AlignHCenter
        text: "Nessun fuso orario trovato"
        color: Theme.onSurfaceVariant
    }
}
