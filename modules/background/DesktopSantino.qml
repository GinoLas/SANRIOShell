// Santino del desktop: un'immagine scelta dall'utente (Impostazioni → Desktop), ritagliata in una
// delle forme della foto profilo, con un'ombra morbida. Se il file sparisce non si vede nulla.
import QtQuick
import QtQuick.Effects
import qs.common
import qs.components

Item {
    id: root

    // Ingrandimento del widget (DesktopWidget.factor): per disegnare nitida l'immagine.
    property real renderScale: 1

    implicitWidth: Theme.desktop.santinoSize
    implicitHeight: Theme.desktop.santinoSize

    ShapedImage {
        id: image

        anchors.fill: parent
        source: Settings.desktop.santinoPath !== "" ? `file://${Settings.desktop.santinoPath}` : ""
        shape: Settings.desktop.santinoShape
        renderScale: root.renderScale
        opacity: ready ? 1 : 0
        layer.enabled: true
        layer.textureSize: textureSize
        layer.effect: MultiEffect {
            shadowEnabled: true
            shadowColor: Theme.desktop.textShadow
            shadowBlur: 0.8
            shadowVerticalOffset: Theme.spacing.xxs
        }

        Behavior on opacity {
            EffectAnim {
                speed: "slow"
            }
        }
    }
}
