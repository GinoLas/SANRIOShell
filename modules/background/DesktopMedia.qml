// Musica del desktop: scheda tinta col colore della copertina (come la pill), con copertina,
// titolo, artista e i comandi precedente / play-pausa / successivo. Clic sulla copertina o sul
// titolo = pannello musica.
import QtQuick
import qs.common
import qs.components
import qs.services

Rectangle {
    id: root

    implicitWidth: Theme.desktop.mediaWidth
    implicitHeight: Theme.desktop.coverSize + Theme.spacing.md * 2
    radius: Theme.shape.extraLarge
    color: Media.albumColor.a > 0 ? Qt.tint(Theme.surfaceContainer, Qt.rgba(Media.albumColor.r, Media.albumColor.g, Media.albumColor.b, Theme.media.albumTint)) : Theme.surfaceContainer
    opacity: Theme.desktop.cardOpacity

    Behavior on color {
        ColorAnim {}
    }

    CoverArt {
        id: cover

        anchors.left: parent.left
        anchors.verticalCenter: parent.verticalCenter
        anchors.leftMargin: Theme.spacing.md
        width: Theme.desktop.coverSize
        height: width
        radius: Theme.shape.large
        source: Media.artUrl

        TapHandler {
            onTapped: GlobalStates.toggle("media", null)
        }
    }

    Column {
        anchors.left: cover.right
        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter
        anchors.leftMargin: Theme.spacing.md
        anchors.rightMargin: Theme.spacing.md
        spacing: Theme.spacing.xxs

        MarqueeText {
            TapHandler {
                onTapped: GlobalStates.toggle("media", null)
            }

            maxWidth: parent.width
            width: maxWidth
            text: Media.title
            font.family: Theme.titleFontFamily
            font.pixelSize: Theme.font.titleMedium
            font.weight: Theme.weight.bold
        }
        StyledText {
            width: parent.width
            elide: Text.ElideRight
            text: Media.artist
            color: Theme.onSurfaceVariant
            font.pixelSize: Theme.font.bodyMedium
        }

        Row {
            spacing: Theme.spacing.xs
            topPadding: Theme.spacing.xs

            IconButton {
                icon: "skip_previous"
                flat: true
                onClicked: Media.previous()
            }
            IconButton {
                icon: Media.isPlaying ? "pause" : "play_arrow"
                checkable: true
                checked: true
                onClicked: Media.togglePlaying()
            }
            IconButton {
                icon: "skip_next"
                flat: true
                onClicked: Media.next()
            }
        }
    }
}
