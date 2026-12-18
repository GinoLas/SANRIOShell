// Sfondo come nel blocco schermo: lo sfondo del desktop sfocato e scurito.
// Senza immagine resta il colore di superficie del tema.
import QtQuick
import QtQuick.Effects

Rectangle {
    color: Theme.surface

    Image {
        id: wallpaper

        anchors.fill: parent
        source: Theme.colors.hasWallpaper ? "assets/background.jpg" : ""
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
        // Tanto verrà sfocata: basta un'immagine piccola.
        sourceSize: Qt.size(width / 2, height / 2)
        visible: false
    }

    MultiEffect {
        anchors.fill: parent
        source: wallpaper
        visible: wallpaper.status === Image.Ready
        opacity: visible ? 1 : 0
        blurEnabled: true
        blur: 1
        blurMax: Theme.login.blur
        autoPaddingEnabled: false

        Behavior on opacity {
            EffectAnim {
                speed: "slow"
            }
        }
    }

    Rectangle {
        anchors.fill: parent
        color: Theme.scrim
        opacity: Theme.login.scrimOpacity
    }
}
