// Musica del desktop: lo stesso pannello che si apre dalla pill (classico o copertina intera,
// testi compresi, layout condiviso con la pill), su una scheda tinta col colore della copertina.
// Versione "frugal" della barra di avanzamento: il widget resta visibile a lungo e su uno schermo
// a 144 Hz un'animazione continua costerebbe CPU.
import QtQuick
import qs.common
import qs.modules.media
import qs.services

Rectangle {
    id: root

    readonly property bool immersive: Settings.media.layout === "immersive"

    implicitWidth: panel.implicitWidth + Theme.panel.padding * 2
    implicitHeight: panel.implicitHeight + Theme.panel.padding * 2
    radius: Theme.panel.radius
    color: Media.albumColor.a > 0 ? Qt.tint(Theme.surfaceContainer, Qt.rgba(Media.albumColor.r, Media.albumColor.g, Media.albumColor.b, Theme.media.albumTint)) : Theme.surfaceContainer

    Behavior on color {
        ColorAnim {}
    }

    // Copertina a tutta scheda nel layout "copertina intera" (come il backdrop della pill).
    Loader {
        anchors.fill: parent
        active: root.immersive
        sourceComponent: ImmersiveBackdrop {
            radius: root.radius
        }
    }

    MediaPanel {
        id: panel

        x: Theme.panel.padding
        y: Theme.panel.padding
        width: implicitWidth
        frugal: true
    }
}
