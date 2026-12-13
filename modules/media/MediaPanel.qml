// Pannello multimediale: si espande dalla pill della musica al centro della barra.
// Fonte (lettore) e selettore, copertina grande, titolo/artista/album, barra di
// avanzamento trascinabile con l'onda, controlli. Tastiera: Spazio = play/pausa, ← → = brani.
import QtQuick
import qs.common
import qs.components
import qs.services

Item {
    id: root

    implicitWidth: Theme.media.panelWidth
    implicitHeight: content.implicitHeight

    // La posizione MPRIS non si aggiorna da sola: la chiediamo una volta al secondo, ma
    // solo mentre il pannello è aperto e il brano suona.
    Timer {
        running: Media.isPlaying && root.visible
        interval: 1000
        repeat: true
        triggeredOnStart: true
        onTriggered: Media.active?.positionChanged()
    }

    focus: true
    Keys.onSpacePressed: Media.togglePlaying()
    Keys.onLeftPressed: Media.previous()
    Keys.onRightPressed: Media.next()

    Column {
        id: content

        width: parent.width
        spacing: Theme.panel.sectionGap

        PanelHeader {
            width: parent.width
            title: Media.playerName(Media.active)
            subtitle: Media.isPlaying ? "In riproduzione" : "In pausa"
            onClicked: GlobalStates.close()
        }

        PlayerSwitcher {
            width: parent.width
            visible: Media.players.length > 1
        }

        CoverArt {
            width: parent.width
            height: width
            radius: Theme.media.coverRadius
            source: Media.artUrl
        }

        Column {
            width: parent.width
            spacing: Theme.spacing.xxs

            MarqueeText {
                maxWidth: parent.width
                width: maxWidth
                text: Media.title
                font.family: Theme.titleFontFamily
                font.pixelSize: Theme.font.titleLarge
                font.weight: Theme.weight.bold
            }

            MarqueeText {
                visible: Media.artist !== ""
                maxWidth: parent.width
                width: maxWidth
                text: Media.artist
                color: Theme.onSurfaceVariant
                font.pixelSize: Theme.font.bodyLarge
            }

            MarqueeText {
                visible: Media.album !== ""
                maxWidth: parent.width
                width: maxWidth
                text: Media.album
                color: Theme.onSurfaceVariant
                font.pixelSize: Theme.font.bodyMedium
            }
        }

        // Avanzamento + tempi (nascosto se il lettore non dichiara la durata).
        Column {
            width: parent.width
            spacing: 0
            visible: Media.length > 0

            WavyProgress {
                id: progress

                width: parent.width
                value: Media.length > 0 ? (Media.active?.position ?? 0) / Media.length : 0
                playing: Media.isPlaying
                interactive: Media.canSeek
                onSeekRequested: v => Media.seek(v * Media.length)
            }

            Item {
                width: parent.width
                height: elapsed.implicitHeight

                StyledText {
                    id: elapsed

                    // Trascinando mostra il tempo del punto scelto.
                    text: Media.formatTime((progress.dragValue >= 0 ? progress.dragValue * Media.length : Media.active?.position ?? 0))
                    color: Theme.onSurfaceVariant
                    font.pixelSize: Theme.font.labelMedium
                }

                StyledText {
                    anchors.right: parent.right
                    text: Media.formatTime(Media.length)
                    color: Theme.onSurfaceVariant
                    font.pixelSize: Theme.font.labelMedium
                }
            }
        }

        MediaControls {
            anchors.horizontalCenter: parent.horizontalCenter
        }
    }
}
