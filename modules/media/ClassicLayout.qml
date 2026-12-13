// Layout "classico" del pannello musica: copertina grande in alto, testi, barra e controlli sotto.
import QtQuick
import qs.common
import qs.components
import qs.services

Column {
    id: root

    spacing: Theme.panel.sectionGap

    MediaHeader {
        width: parent.width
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

    TrackInfo {
        width: parent.width
    }

    MediaProgress {
        width: parent.width
    }

    MediaControls {
        anchors.horizontalCenter: parent.horizontalCenter
    }
}
