// Titolo, artista e album del brano (scorrono se troppo lunghi).
import QtQuick
import qs.common
import qs.components
import qs.services

Column {
    id: root

    property bool onImage: false
    readonly property color secondary: onImage ? Theme.media.onImageVariant : Theme.onSurfaceVariant

    spacing: Theme.spacing.xxs

    MarqueeText {
        maxWidth: parent.width
        width: maxWidth
        text: Media.title
        color: root.onImage ? Theme.media.onImage : Theme.onSurface
        font.family: Theme.titleFontFamily
        font.pixelSize: Theme.font.titleLarge
        font.weight: Theme.weight.bold
    }

    MarqueeText {
        visible: Media.artist !== ""
        maxWidth: parent.width
        width: maxWidth
        text: Media.artist
        color: root.secondary
        font.pixelSize: Theme.font.bodyLarge
    }

    MarqueeText {
        visible: Media.album !== ""
        maxWidth: parent.width
        width: maxWidth
        text: Media.album
        color: root.secondary
        font.pixelSize: Theme.font.bodyMedium
    }
}
