// Pulsante con testo (M3): "filled" (primary) o "tonal" (secondaryContainer).
// Premuto, gli angoli si stringono (morphing). Emette `clicked`.
import QtQuick
import qs.common

Rectangle {
    id: root

    property string text: ""
    property string icon: ""
    property bool tonal: false
    property bool enabledButton: true

    signal clicked

    readonly property color fg: tonal ? Theme.onSecondaryContainer : Theme.onPrimary

    implicitWidth: row.implicitWidth + Theme.spacing.xl * 2
    implicitHeight: Theme.iconButtonSize
    radius: mouse.pressed ? Theme.shape.small : height / 2
    color: tonal ? Theme.secondaryContainer : Theme.primary
    opacity: enabledButton ? 1 : Theme.opacity.disabled

    Behavior on radius {
        SpatialAnim {
            speed: "fast"
        }
    }

    StateLayer {
        hovered: mouse.containsMouse && root.enabledButton
        pressed: mouse.pressed && root.enabledButton
        color: root.fg
    }

    Row {
        id: row

        anchors.centerIn: parent
        spacing: Theme.spacing.sm

        MaterialIcon {
            anchors.verticalCenter: parent.verticalCenter
            visible: root.icon !== ""
            icon: root.icon
            size: Theme.icon.small
            color: root.fg
        }

        StyledText {
            anchors.verticalCenter: parent.verticalCenter
            text: root.text
            color: root.fg
            font.pixelSize: Theme.font.labelLarge
            font.weight: Theme.weight.semibold
        }
    }

    MouseArea {
        id: mouse

        anchors.fill: parent
        enabled: root.enabledButton
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }
}
