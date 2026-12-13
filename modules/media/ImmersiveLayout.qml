// Layout "copertina intera": solo i controlli, tutti in bianco. La copertina col velo scuro
// NON è qui ma in ImmersiveBackdrop, sfondo della superficie (vedi MediaPill): così copre
// anche l'overshoot del rimbalzo, che supera la misura di questo contenuto.
import QtQuick
import qs.common
import qs.components
import qs.services

Item {
    id: root

    implicitHeight: Theme.media.immersiveHeight

    Column {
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

    Column {
        anchors.bottom: parent.bottom
        width: parent.width
        spacing: Theme.panel.sectionGap

        TrackInfo {
            width: parent.width
            onImage: true
        }

        MediaProgress {
            width: parent.width
            onImage: true
        }

        MediaControls {
            anchors.horizontalCenter: parent.horizontalCenter
            onImage: true
        }
    }
}
