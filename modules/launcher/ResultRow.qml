// Riga di un risultato del launcher: icona (del tema o Material), titolo, sottotitolo.
// `current` = selezionata da tastiera (primaryContainer, angoli più arrotondati).
// Il passaggio del mouse la rende "corrente", il clic la attiva.
import QtQuick
import Quickshell
import Quickshell.Widgets
import qs.common
import qs.components

Rectangle {
    id: root

    property string iconName: ""
    property string materialIcon: "apps"
    property string title: ""
    property string subtitle: ""
    property bool current: false

    signal hovered
    signal clicked

    readonly property string iconSource: iconName === "" ? "" : iconName.startsWith("/") ? `file://${iconName}` : Quickshell.iconPath(iconName, true)

    height: Theme.launcher.rowHeight
    radius: current ? Theme.shape.extraLarge : Theme.shape.large
    color: current ? Theme.primaryContainer : "transparent"

    Behavior on radius {
        SpatialAnim {
            speed: "fast"
        }
    }
    Behavior on color {
        ColorAnim {}
    }

    StateLayer {
        hovered: mouse.containsMouse && !root.current
        pressed: mouse.pressed
    }

    Item {
        id: iconBox

        anchors.left: parent.left
        anchors.leftMargin: Theme.spacing.lg
        anchors.verticalCenter: parent.verticalCenter
        width: Theme.launcher.appIconSize
        height: width

        IconImage {
            anchors.fill: parent
            visible: root.iconSource !== ""
            source: root.iconSource
            asynchronous: true
        }

        MaterialIcon {
            anchors.centerIn: parent
            visible: root.iconSource === ""
            icon: root.materialIcon
            size: Theme.icon.medium
            color: root.current ? Theme.onPrimaryContainer : Theme.onSurfaceVariant
        }
    }

    Column {
        anchors.left: iconBox.right
        anchors.leftMargin: Theme.spacing.lg
        anchors.right: parent.right
        anchors.rightMargin: Theme.spacing.lg
        anchors.verticalCenter: parent.verticalCenter

        StyledText {
            width: parent.width
            text: root.title
            elide: Text.ElideRight
            color: root.current ? Theme.onPrimaryContainer : Theme.onSurface
            font.weight: root.current ? Theme.weight.semibold : Theme.weight.regular
        }

        StyledText {
            width: parent.width
            visible: text !== ""
            text: root.subtitle
            elide: Text.ElideRight
            color: root.current ? Theme.onPrimaryContainer : Theme.onSurfaceVariant
            opacity: Theme.opacity.secondary
            font.pixelSize: Theme.font.labelMedium
        }
    }

    MouseArea {
        id: mouse

        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        // Solo se il mouse si muove: se è già lì quando il launcher si apre, la selezione
        // deve restare sul primo risultato (quello che Invio avvierà).
        onPositionChanged: root.hovered()
        onClicked: root.clicked()
    }
}
