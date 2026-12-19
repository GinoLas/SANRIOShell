// Pannello multimediale: si espande dalla pill della musica al centro della barra.
// Due layout, scelti col pulsantino nell'intestazione e ricordati in settings.json:
// "classic" (ClassicLayout) e "immersive" (ImmersiveLayout, copertina a tutto pannello).
// Al cambio l'altezza del pannello si adatta con la molla e il nuovo layout compare in dissolvenza.
// Tastiera: Spazio = play/pausa, ← → = brano precedente/successivo.
import QtQuick
import qs.common
import qs.components
import qs.services

Item {
    id: root

    readonly property bool immersive: Settings.media.layout === "immersive"
    // Usato come widget del desktop: barra di avanzamento leggera (vedi MediaProgress).
    property bool frugal: false

    implicitWidth: Theme.media.panelWidth
    implicitHeight: layout.item?.implicitHeight ?? 0

    Behavior on implicitHeight {
        SpatialAnim {
            speed: "panel"
        }
    }

    focus: true
    Keys.onSpacePressed: Media.togglePlaying()
    Keys.onLeftPressed: Media.previous()
    Keys.onRightPressed: Media.next()

    Loader {
        id: layout

        width: parent.width
        sourceComponent: root.immersive ? immersiveComponent : classicComponent
        onLoaded: fadeIn.restart()
    }

    EffectAnim {
        id: fadeIn

        target: layout
        property: "opacity"
        from: 0
        to: 1
        speed: "slow"
    }

    Component {
        id: classicComponent

        ClassicLayout {
            frugal: root.frugal
        }
    }

    Component {
        id: immersiveComponent

        ImmersiveLayout {
            frugal: root.frugal
        }
    }
}
