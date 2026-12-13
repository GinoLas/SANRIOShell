// Pulsante icona M3 Expressive. Se `checkable`, a riposo è un cerchio tonale e da attivo
// diventa un quadrato arrotondato pieno di colore (morphing di forma tra gli stati);
// premendolo si "schiaccia" verso il quadrato. Emette `clicked`.
import QtQuick
import qs.common

Rectangle {
    id: root

    property string icon: ""
    property bool checkable: false
    property bool checked: false
    property int size: Theme.iconButtonSize
    // Variante "standard": senza sfondo a riposo (es. frecce del calendario).
    property bool flat: false
    property color iconColor: Theme.onSurfaceVariant

    signal clicked

    readonly property bool on: checkable && checked

    implicitWidth: size
    implicitHeight: size
    radius: mouse.pressed ? Theme.shape.small : on ? Theme.shape.medium : height / 2
    color: on ? Theme.primary : flat ? "transparent" : Theme.surfaceContainerHighest

    Behavior on radius {
        SpatialAnim {
            speed: "fast"
        }
    }
    Behavior on color {
        ColorAnim {}
    }

    StateLayer {
        hovered: mouse.containsMouse
        pressed: mouse.pressed
        color: root.on ? Theme.onPrimary : Theme.onSurface
    }

    MaterialIcon {
        anchors.centerIn: parent
        icon: root.icon
        fill: root.on ? 1 : 0
        size: Theme.icon.medium
        color: root.on ? Theme.onPrimary : root.iconColor
    }

    MouseArea {
        id: mouse

        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }
}
