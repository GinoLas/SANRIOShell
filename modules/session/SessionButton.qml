// Pulsante grande del menu sessione. A riposo è un cerchio tonale; selezionato (tastiera o
// mouse) si "apre" in un quadrato arrotondato primary, con icona piena; in attesa di conferma
// diventa rosso (error). La lettera in alto a destra è la scorciatoia da tastiera.
import QtQuick
import qs.common
import qs.components

Item {
    id: root

    property string icon: ""
    property string label: ""
    property string shortcut: ""
    property bool current: false
    property bool confirming: false

    signal hovered
    signal clicked

    readonly property color fg: confirming ? Theme.onError : current ? Theme.onPrimary : Theme.onSurface

    implicitWidth: Theme.session.buttonSize
    implicitHeight: Theme.session.buttonSize
    opacity: enabled ? 1 : Theme.opacity.disabled

    Rectangle {
        id: bg

        anchors.fill: parent
        radius: root.current || root.confirming ? Theme.shape.extraLarge : width / 2
        color: root.confirming ? Theme.error : root.current ? Theme.primary : Theme.surfaceContainerHighest
        scale: mouse.pressed ? Theme.pressedScale : 1

        Behavior on radius {
            SpatialAnim {
                speed: "fast"
            }
        }
        Behavior on color {
            ColorAnim {}
        }
        Behavior on scale {
            SpatialAnim {
                speed: "fast"
            }
        }

        StateLayer {
            hovered: mouse.containsMouse && !root.current
            pressed: mouse.pressed
            color: root.fg
        }
    }

    Column {
        anchors.centerIn: parent
        spacing: Theme.spacing.xs

        MaterialIcon {
            anchors.horizontalCenter: parent.horizontalCenter
            icon: root.icon
            fill: root.current || root.confirming ? 1 : 0
            size: Theme.session.iconSize
            color: root.fg
        }

        StyledText {
            anchors.horizontalCenter: parent.horizontalCenter
            text: root.label
            color: root.fg
            font.weight: Theme.weight.semibold
        }
    }

    StyledText {
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.margins: Theme.spacing.lg
        text: root.shortcut
        color: root.fg
        opacity: Theme.opacity.hint
        font.family: "monospace"
        font.pixelSize: Theme.font.labelMedium
    }

    MouseArea {
        id: mouse

        anchors.fill: parent
        enabled: root.enabled
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onPositionChanged: root.hovered()
        onClicked: root.clicked()
    }
}
