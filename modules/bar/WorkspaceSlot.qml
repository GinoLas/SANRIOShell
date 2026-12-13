// Un singolo workspace nella WorkspacesPill: pallino o numero (se attivo).
import QtQuick
import qs.common
import qs.components

Item {
    id: root

    property int wsId: 1
    property bool active: false
    property bool occupied: false

    signal clicked

    Rectangle {
        id: hoverBg

        anchors.centerIn: parent
        width: parent.height
        height: parent.height
        // Morphing: il velo di hover diventa più "squadrato" quando premi.
        radius: mouse.pressed ? Theme.shape.small : height / 2
        color: "transparent"
        visible: !root.active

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

    // Pallino per i workspace non attivi: più grande e pieno se ci sono finestre.
    Rectangle {
        anchors.centerIn: parent
        width: root.occupied ? 8 : 6
        height: width
        radius: width / 2
        color: root.occupied ? Theme.onSurfaceVariant : Theme.outlineVariant
        opacity: root.active ? 0 : 1
        scale: root.active ? 0 : 1

        Behavior on opacity {
            EffectAnim {}
        }
        Behavior on scale {
            SpatialAnim {
                speed: "fast"
            }
        }
    }

    StyledText {
        anchors.centerIn: parent
        text: root.wsId
        color: Theme.onPrimary
        font.pixelSize: Theme.font.labelLarge
        font.weight: Theme.weight.bold
        opacity: root.active ? 1 : 0
        scale: root.active ? 1 : 0.5

        Behavior on opacity {
            EffectAnim {}
        }
        Behavior on scale {
            SpatialAnim {
                speed: "fast"
            }
        }
    }

    MouseArea {
        id: mouse

        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }
}
