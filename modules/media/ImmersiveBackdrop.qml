// Sfondo del layout "copertina intera": la copertina a tutta superficie con sopra un velo
// nero sfumato (più scuro in alto e in basso, dove stanno testi e pulsanti).
// Usato come `backdrop` di ExpandingPill, così segue anche il rimbalzo della superficie.
import QtQuick
import qs.common
import qs.components
import qs.services

Item {
    id: root

    property real radius: 0

    // Compare in dissolvenza anche quando si cambia layout a pannello aperto.
    opacity: 0
    Component.onCompleted: opacity = 1

    Behavior on opacity {
        EffectAnim {
            speed: "slow"
        }
    }

    CoverArt {
        id: cover

        anchors.fill: parent
        radius: root.radius
        source: Media.artUrl
    }

    Rectangle {
        anchors.fill: parent
        radius: root.radius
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

    // Con i testi aperti la copertina si scurisce di più: le righe bianche restano leggibili
    // anche sopra un'immagine chiara.
    Rectangle {
        anchors.fill: parent
        radius: root.radius
        color: Theme.media.lyricsScrim
        opacity: Lyrics.shown ? 1 : 0

        Behavior on opacity {
            EffectAnim {}
        }
    }
}
