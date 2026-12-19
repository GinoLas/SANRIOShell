// Gruppo di pulsanti precedente / play-pausa / successivo in stile M3 Expressive:
// il pulsante premuto si allarga e i vicini si stringono (button group "connesso").
// Play/pausa cambia forma: cerchio in pausa, quadrato arrotondato mentre suona.
import QtQuick
import qs.common
import qs.components
import qs.services

Row {
    id: root

    // Sopra la copertina: pulsanti bianchi traslucidi e play bianco pieno.
    property bool onImage: false
    // Indice del pulsante premuto (-1 nessuno): serve a stringere i vicini.
    property int pressedIndex: -1
    readonly property int grow: Theme.spacing.md

    spacing: Theme.spacing.sm

    component ControlButton: Rectangle {
        id: button

        required property int index
        property string icon: ""
        property bool primary: false
        property bool enabledButton: true
        property real baseWidth: Theme.media.controlSize
        property real playRadius: height / 2

        signal clicked

        readonly property bool pressed: mouse.pressed

        implicitHeight: Theme.media.controlSize
        implicitWidth: baseWidth + (root.pressedIndex === index ? root.grow : root.pressedIndex >= 0 ? -root.grow / 2 : 0)
        radius: pressed ? Theme.shape.medium : playRadius
        readonly property color fg: root.onImage ? (primary ? Media.albumDark : Theme.media.onImage) : (primary ? Theme.onPrimary : Theme.onSecondaryContainer)

        color: root.onImage ? (primary ? Media.albumLight : Theme.media.imageButton) : (primary ? Theme.primary : Theme.secondaryContainer)
        opacity: enabledButton ? 1 : Theme.opacity.disabled

        Behavior on implicitWidth {
            SpatialAnim {
                speed: "fast"
            }
        }
        // Cambio di brano: il colore della copertina sfuma nel nuovo.
        Behavior on color {
            ColorAnim {}
        }
        Behavior on radius {
            SpatialAnim {
                speed: "fast"
            }
        }

        onPressedChanged: root.pressedIndex = pressed ? index : (root.pressedIndex === index ? -1 : root.pressedIndex)

        StateLayer {
            hovered: mouse.containsMouse && button.enabledButton
            pressed: mouse.pressed && button.enabledButton
            color: button.fg
        }

        MaterialIcon {
            anchors.centerIn: parent
            icon: button.icon
            fill: 1
            size: Theme.icon.large
            color: button.fg
        }

        MouseArea {
            id: mouse

            anchors.fill: parent
            enabled: button.enabledButton
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: button.clicked()
        }
    }

    ControlButton {
        index: 0
        icon: "skip_previous"
        enabledButton: Media.active?.canGoPrevious ?? false
        onClicked: Media.previous()
    }

    ControlButton {
        index: 1
        icon: Media.isPlaying ? "pause" : "play_arrow"
        primary: true
        baseWidth: Theme.media.playWidth
        // Cerchio (pillola) in pausa, quadrato arrotondato mentre suona.
        playRadius: Media.isPlaying ? Theme.shape.large : height / 2
        onClicked: Media.togglePlaying()
    }

    ControlButton {
        index: 2
        icon: "skip_next"
        enabledButton: Media.active?.canGoNext ?? false
        onClicked: Media.next()
    }
}
