// Cronologia degli appunti (prefisso ";" o SUPER+SHIFT+V): voci dal più recente, filtrabili.
// Invio = rimette la voce negli appunti (poi Ctrl+V nell'app) e chiude; Maiusc+Canc = elimina.
import QtQuick
import qs.common
import qs.components
import qs.services

ListView {
    id: root

    property string query: ""
    readonly property var results: Clipboard.search(query)

    function move(dx: int, dy: int): void {
        if (count > 0)
            currentIndex = Math.max(0, Math.min(count - 1, currentIndex + dx + dy));
    }

    function activate(): void {
        const entry = results[currentIndex];
        if (!entry)
            return;
        Clipboard.copy(entry);
        GlobalStates.close();
    }

    function remove(): void {
        const entry = results[currentIndex];
        if (entry)
            Clipboard.remove(entry);
    }

    Component.onCompleted: Clipboard.refresh()
    onResultsChanged: currentIndex = Math.min(currentIndex, Math.max(0, count - 1))

    implicitHeight: count === 0 ? empty.implicitHeight : Math.min(count, Theme.launcher.visibleRows) * (Theme.launcher.rowHeight + spacing)
    clip: true
    spacing: Theme.spacing.xxs
    boundsBehavior: Flickable.StopAtBounds
    model: results

    delegate: ResultRow {
        required property var modelData
        required property int index

        width: root.width
        materialIcon: modelData.image ? "image" : "content_paste"
        // Le voci di testo su più righe: una riga sola, spazi compattati.
        title: modelData.image ? "Immagine" : modelData.text.replace(/\s+/g, " ")
        subtitle: modelData.image ? modelData.text.replace(/^\[\[ binary data |\]\]$/g, "") : ""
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
        text: Clipboard.entries.length === 0 ? "Cronologia degli appunti vuota" : "Nessuna voce trovata"
        color: Theme.onSurfaceVariant
    }
}
