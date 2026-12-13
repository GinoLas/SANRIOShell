// Risultati del launcher in modalità app: elenco che scorre, la prima voce è già selezionata
// (Invio la avvia subito). Avviare un'app chiude il launcher e ne aumenta il contatore d'uso.
import QtQuick
import Quickshell
import qs.common
import qs.components
import qs.services

ListView {
    id: root

    property string query: ""
    readonly property var results: AppSearch.search(query)

    function move(dx: int, dy: int): void {
        if (count > 0)
            currentIndex = Math.max(0, Math.min(count - 1, currentIndex + dx + dy));
    }

    function activate(): void {
        const app = results[currentIndex];
        if (!app)
            return;
        GlobalStates.close();
        AppSearch.launch(app);
    }

    function remove(): void {
    }

    implicitHeight: count === 0 ? empty.implicitHeight : Math.min(count, Theme.launcher.visibleRows) * (Theme.launcher.rowHeight + spacing)
    clip: true
    spacing: Theme.spacing.xxs
    boundsBehavior: Flickable.StopAtBounds
    highlightMoveDuration: Motion.effectsDefaultDuration
    model: results
    // Ricerca cambiata: si riparte dal primo risultato.
    onResultsChanged: currentIndex = 0

    delegate: ResultRow {
        required property DesktopEntry modelData
        required property int index

        width: root.width
        iconName: modelData.icon
        title: modelData.name
        subtitle: modelData.genericName || modelData.comment
        current: index === root.currentIndex
        onHovered: root.currentIndex = index
        onClicked: {
            root.currentIndex = index;
            root.activate();
        }
    }

    StyledText {
        id: empty

        visible: root.count === 0
        width: root.width
        horizontalAlignment: Text.AlignHCenter
        topPadding: Theme.spacing.md
        bottomPadding: Theme.spacing.md
        text: "Nessuna app trovata"
        color: Theme.onSurfaceVariant
    }
}
