// Intestazione del pannello musica: nome del lettore e stato (clic = chiudi), più il
// pulsantini dei testi della canzone e del layout (classico ↔ copertina a tutto pannello).
import QtQuick
import qs.common
import qs.components
import qs.services

Item {
    id: root

    property bool onImage: false

    implicitHeight: header.implicitHeight

    PanelHeader {
        id: header

        anchors.left: parent.left
        anchors.right: lyricsButton.left
        title: Media.playerName(Media.active)
        subtitle: Media.isPlaying ? "In riproduzione" : "In pausa"
        titleColor: root.onImage ? Theme.media.onImage : Theme.onSurface
        subtitleColor: root.onImage ? Theme.media.onImageVariant : Theme.onSurfaceVariant
        onClicked: GlobalStates.close()
    }

    // Testi della canzone (al posto della copertina nel classico, sopra di essa nell'altro).
    IconButton {
        id: lyricsButton

        anchors.right: layoutButton.left
        anchors.rightMargin: Theme.spacing.xs
        anchors.verticalCenter: parent.verticalCenter
        flat: !root.onImage && !Lyrics.shown
        // Colori gestiti qui (non checkable): sopra la copertina "acceso" è bianco pieno.
        color: root.onImage ? (Lyrics.shown ? Theme.media.onImage : Theme.media.imageButton) : (Lyrics.shown ? Theme.primary : "transparent")
        iconColor: root.onImage ? (Lyrics.shown ? Theme.scrim : Theme.media.onImage) : (Lyrics.shown ? Theme.onPrimary : Theme.onSurfaceVariant)
        icon: "format_quote"
        onClicked: Lyrics.toggle()
    }

    IconButton {
        id: layoutButton

        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter
        flat: !root.onImage
        color: root.onImage ? Theme.media.imageButton : "transparent"
        iconColor: root.onImage ? Theme.media.onImage : Theme.onSurfaceVariant
        // L'icona mostra il layout in cui si andrà.
        icon: root.onImage ? "splitscreen_top" : "fullscreen"
        onClicked: Settings.media.layout = root.onImage ? "classic" : "immersive"
    }
}
