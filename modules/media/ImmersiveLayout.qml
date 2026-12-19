// Layout "copertina intera": solo i controlli, tutti in bianco. La copertina col velo scuro
// NON è qui ma in ImmersiveBackdrop, sfondo della superficie (vedi MediaPill): così copre
// anche l'overshoot del rimbalzo, che supera la misura di questo contenuto.
import QtQuick
import qs.common
import qs.components
import qs.services

Item {
    id: root

    // Versione leggera della barra di avanzamento (widget del desktop).
    property bool frugal: false

    implicitHeight: Theme.media.immersiveHeight

    Column {
        id: top

        anchors.top: parent.top
        width: parent.width
        spacing: Theme.spacing.sm

        MediaHeader {
            width: parent.width
            onImage: true
        }

        PlayerSwitcher {
            width: parent.width
            visible: Media.players.length > 1
            onImage: true
        }
    }

    // Testi sopra la copertina, fra intestazione e controlli (il titolo lascia loro il posto).
    LyricsView {
        anchors.top: top.bottom
        anchors.bottom: bottom.top
        anchors.topMargin: Theme.spacing.md
        anchors.bottomMargin: Theme.spacing.md
        width: parent.width
        visible: Lyrics.shown
        onImage: true
    }

    Column {
        id: bottom

        anchors.bottom: parent.bottom
        width: parent.width
        spacing: Theme.panel.sectionGap

        TrackInfo {
            width: parent.width
            visible: !Lyrics.shown
            onImage: true
        }

        MediaProgress {
            width: parent.width
            frugal: root.frugal
            onImage: true
        }

        MediaControls {
            anchors.horizontalCenter: parent.horizontalCenter
            onImage: true
        }
    }
}
