// Icona di stato cliccabile/scorribile per la barra (volume, luminosità, batteria…),
// con testo facoltativo accanto. Non sa nulla di audio o batteria: riceve icona e testo
// ed emette segnali, chi la usa decide cosa fare.
import QtQuick
import qs.common

Item {
    id: root

    property string icon: ""
    property string text: ""
    property color color: Theme.onSurfaceVariant
    property real fill: 0

    signal clicked
    // Clic centrale o destro.
    signal secondaryClicked
    // +1 = rotellina in su, -1 = in giù (una tacca alla volta).
    signal scrolled(int steps)

    implicitWidth: row.implicitWidth + Theme.spacing.sm * 2
    implicitHeight: Theme.bar.pillHeight - Theme.spacing.xs * 2

    Rectangle {
        id: bg

        anchors.fill: parent
        radius: mouse.pressed ? Theme.shape.small : height / 2
        color: "transparent"

        Behavior on radius {
            SpatialAnim {
                speed: "fast"
            }
        }

        StateLayer {
            hovered: mouse.containsMouse
            pressed: mouse.pressed
        }
    }

    Row {
        id: row

        anchors.centerIn: parent
        spacing: Theme.spacing.xs

        MaterialIcon {
            anchors.verticalCenter: parent.verticalCenter
            icon: root.icon
            fill: root.fill
            color: root.color
            size: Theme.icon.small
        }

        StyledText {
            anchors.verticalCenter: parent.verticalCenter
            visible: root.text !== ""
            text: root.text
            color: root.color
            font.pixelSize: Theme.font.labelLarge
            font.weight: Theme.weight.medium
        }
    }

    MouseArea {
        id: mouse

        anchors.fill: parent
        hoverEnabled: true
        acceptedButtons: Qt.LeftButton | Qt.MiddleButton | Qt.RightButton
        cursorShape: Qt.PointingHandCursor
        onClicked: event => event.button === Qt.LeftButton ? root.clicked() : root.secondaryClicked()
    }

    // Stessa logica dei workspace: si consumano tutte le tacche intere accumulate.
    property real _acc: 0

    WheelHandler {
        acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
        onWheel: event => {
            root._acc += event.angleDelta.y;
            const steps = Math.trunc(root._acc / 120);
            if (steps !== 0) {
                root._acc -= steps * 120;
                root.scrolled(steps);
            }
        }
    }
}
