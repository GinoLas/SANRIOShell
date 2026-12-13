// Interruttore Material 3: binario arrotondato con pallino che scorre e cresce da acceso
// (con un segno di spunta). Emette `toggled`; chi lo usa cambia il dato vero.
import QtQuick
import qs.common

Rectangle {
    id: root

    property bool checked: false

    signal toggled

    implicitWidth: Theme.quickSettings.switchWidth
    implicitHeight: Theme.quickSettings.switchHeight
    radius: height / 2
    color: checked ? Theme.primary : Theme.surfaceContainerHighest
    border.width: checked ? 0 : 2
    border.color: Theme.outline

    Behavior on color {
        ColorAnim {}
    }

    Rectangle {
        id: thumb

        // Spento: pallino piccolo; acceso: grande; premuto: ancora più grande.
        width: mouse.pressed ? root.height - 4 : root.checked ? root.height - 8 : root.height / 2
        height: width
        radius: width / 2
        anchors.verticalCenter: parent.verticalCenter
        x: root.checked ? root.width - width - (root.height - width) / 2 : (root.height - width) / 2
        color: root.checked ? Theme.onPrimary : Theme.outline

        Behavior on x {
            SpatialAnim {
                speed: "fast"
            }
        }
        Behavior on width {
            SpatialAnim {
                speed: "fast"
            }
        }
        Behavior on color {
            ColorAnim {}
        }

        MaterialIcon {
            anchors.centerIn: parent
            visible: root.checked
            icon: "check"
            size: Theme.icon.small - 2
            color: Theme.onPrimaryContainer
        }
    }

    MouseArea {
        id: mouse

        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: root.toggled()
    }
}
