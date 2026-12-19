// Layout "classico" del pannello musica: copertina grande in alto, testi, barra e controlli sotto.
import QtQuick
import qs.common
import qs.components
import qs.services

Column {
    id: root

    // Versione leggera della barra di avanzamento (widget del desktop).
    property bool frugal: false

    spacing: Theme.panel.sectionGap

    MediaHeader {
        width: parent.width
    }

    PlayerSwitcher {
        width: parent.width
        visible: Media.players.length > 1
    }

    // Copertina, oppure i testi nello stesso riquadro quadrato.
    Item {
        width: parent.width
        height: width

        CoverArt {
            anchors.fill: parent
            visible: !Lyrics.shown
            radius: Theme.media.coverRadius
            source: Media.artUrl
        }

        Rectangle {
            anchors.fill: parent
            visible: Lyrics.shown
            radius: Theme.media.coverRadius
            color: Theme.surfaceContainerHigh

            LyricsView {
                anchors.fill: parent
                anchors.margins: Theme.spacing.lg
            }
        }
    }

    TrackInfo {
        width: parent.width
    }

    MediaProgress {
        width: parent.width
        frugal: root.frugal
    }

    MediaControls {
        anchors.horizontalCenter: parent.horizontalCenter
    }
}
