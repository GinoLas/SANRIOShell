// Il contenuto dell'OSD: lo stesso slider dei quick settings (M3Slider), ma in verticale e solo
// da guardare. Traccia spessa che si riempie dal basso, maniglia sottile staccata da uno spazio,
// angoli grandi all'esterno e piccoli vicino alla maniglia, icona dentro la traccia; la percentuale
// sta sopra, nella scheda che fa da sfondo.
import QtQuick
import qs.common
import qs.components
import qs.services

Rectangle {
    id: root

    property string kind: "volume"
    readonly property bool isVolume: kind === "volume"
    // Da muto lo slider va a zero, come nei quick settings.
    readonly property real value: isVolume ? (Audio.muted ? 0 : Audio.volume) : Brightness.brightness
    readonly property string icon: isVolume ? Audio.icon : Brightness.icon

    // Valore disegnato: segue `value` con la stessa molla dello slider dei quick settings.
    property real visualValue: value
    Behavior on visualValue {
        SpatialAnim {
            speed: "fast"
        }
    }

    width: Theme.osd.width
    height: Theme.osd.height
    radius: Theme.shape.extraLarge
    color: Theme.surfaceContainer

    StyledText {
        id: percent

        anchors.top: parent.top
        anchors.topMargin: Theme.spacing.md
        anchors.horizontalCenter: parent.horizontalCenter
        text: Math.round(root.value * 100)
        color: Theme.onSurface
        font.pixelSize: Theme.font.labelLarge
        font.weight: Theme.weight.bold
        font.features: ({
                "tnum": 1
            })
    }

    // Area della traccia: tra la percentuale e il fondo della scheda.
    Item {
        id: track

        // Distanza dal fondo del bordo inferiore della maniglia.
        readonly property real usable: height - Theme.slider.handleWidth - Theme.slider.handleGap * 2
        readonly property real handlePos: Theme.slider.handleGap + usable * Math.max(0, Math.min(1, root.visualValue))

        anchors.top: percent.bottom
        anchors.topMargin: Theme.spacing.sm
        anchors.bottom: parent.bottom
        anchors.bottomMargin: (parent.width - width) / 2
        anchors.horizontalCenter: parent.horizontalCenter
        width: Theme.slider.trackHeight

        // Parte attiva (in basso).
        Rectangle {
            id: activeTrack

            anchors.bottom: parent.bottom
            width: parent.width
            height: Math.max(0, track.handlePos - Theme.slider.handleGap)
            color: Theme.primary
            bottomLeftRadius: Theme.slider.trackRadius
            bottomRightRadius: Theme.slider.trackRadius
            topLeftRadius: Theme.slider.innerRadius
            topRightRadius: Theme.slider.innerRadius
        }

        // Parte inattiva (in alto).
        Rectangle {
            anchors.top: parent.top
            width: parent.width
            height: Math.max(0, parent.height - track.handlePos - Theme.slider.handleWidth - Theme.slider.handleGap)
            color: Theme.secondaryContainer
            topLeftRadius: Theme.slider.trackRadius
            topRightRadius: Theme.slider.trackRadius
            bottomLeftRadius: Theme.slider.innerRadius
            bottomRightRadius: Theme.slider.innerRadius
        }

        // Maniglia orizzontale, poco più larga della traccia (come nello slider orizzontale).
        Rectangle {
            anchors.horizontalCenter: parent.horizontalCenter
            y: parent.height - track.handlePos - height
            width: parent.width + Theme.spacing.sm
            height: Theme.slider.handleWidth
            radius: height / 2
            color: Theme.primary
        }

        // Icona dentro la traccia: in fondo sulla parte attiva se c'è spazio, altrimenti sopra la maniglia.
        MaterialIcon {
            readonly property bool onActive: activeTrack.height > height + Theme.spacing.md * 2

            anchors.horizontalCenter: parent.horizontalCenter
            y: onActive ? parent.height - height - Theme.spacing.md : parent.height - track.handlePos - Theme.slider.handleWidth - Theme.slider.handleGap - Theme.spacing.sm - height
            icon: root.icon
            fill: 1
            size: Theme.icon.medium
            color: onActive ? Theme.onPrimary : Theme.onSecondaryContainer
        }
    }
}
