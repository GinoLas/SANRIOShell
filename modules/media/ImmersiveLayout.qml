// Layout "copertina intera": la copertina riempie tutto il pannello (anche sotto il padding,
// fino ai bordi arrotondati); sopra un velo nero sfumato (più scuro in alto e in basso,
// dove ci sono testi e pulsanti) e tutti i controlli in bianco.
import QtQuick
import qs.common
import qs.components
import qs.services

Item {
    id: root

    implicitHeight: Theme.media.immersiveHeight

    // Esce dal padding del pannello per arrivare ai bordi; stesso raggio della superficie.
    CoverArt {
        id: cover

        x: -Theme.panel.padding
        y: -Theme.panel.padding
        width: parent.width + Theme.panel.padding * 2
        height: parent.height + Theme.panel.padding * 2
        radius: Theme.panel.radius
        source: Media.artUrl
    }

    Rectangle {
        anchors.fill: cover
        radius: cover.radius
        gradient: Gradient {
            GradientStop {
                position: 0
                color: Theme.media.scrimTop
            }
            GradientStop {
                position: 0.4
                color: Theme.media.scrimMiddle
            }
            GradientStop {
                position: 1
                color: Theme.media.scrimBottom
            }
        }
    }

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
