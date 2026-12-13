// Intestazione del pannello musica: nome del lettore e stato (clic = chiudi), più il
// pulsantino che alterna i due layout (classico ↔ copertina a tutto pannello).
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
        anchors.right: layoutButton.left
        title: Media.playerName(Media.active)
        subtitle: Media.isPlaying ? "In riproduzione" : "In pausa"
        titleColor: root.onImage ? Theme.media.onImage : Theme.onSurface
        subtitleColor: root.onImage ? Theme.media.onImageVariant : Theme.onSurfaceVariant
        onClicked: GlobalStates.close()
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
