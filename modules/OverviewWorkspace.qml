// Un workspace nella panoramica: miniatura dello schermo con lo sfondo e le sue finestre in
// scala. Bordo pieno sull'attivo, del colore terziario se ci stai lasciando una finestra.
import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Widgets
import qs.common
import qs.components
import qs.services

ClippingRectangle {
    id: root

    required property int wsId
    required property ShellScreen screen
    property bool active: false
    property bool selected: false
    property bool dropHover: false

    signal clicked
    signal windowActivated(var toplevel)
    signal windowDragMoved(var toplevel, point pos)
    signal windowDragEnded(var toplevel, point pos)

    width: screen.width * Theme.overview.thumbScale
    height: screen.height * Theme.overview.thumbScale
    radius: Theme.shape.large
    color: Theme.surfaceContainer
    border.width: active || selected || dropHover ? Theme.borderWidth * 2 : 0
    border.color: dropHover ? Theme.tertiary : active ? Theme.primary : Theme.outline

    Image {
        anchors.fill: parent
        source: Wallpaper.current !== "" ? `file://${Wallpaper.current}` : ""
        sourceSize: Qt.size(root.width * 2, root.height * 2)
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
    }

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }

    Repeater {
        model: Hyprland.toplevels.values.filter(t => t.workspace?.id === root.wsId)

        OverviewWindowItem {
            required property var modelData

            toplevel: modelData
            thumbScale: Theme.overview.thumbScale
            origin: Qt.point(root.screen.x, root.screen.y)
            onActivated: root.windowActivated(modelData)
            onDragMoved: pos => root.windowDragMoved(modelData, pos)
            onDragEnded: pos => root.windowDragEnded(modelData, pos)
        }
    }

    // Numero del workspace.
    Rectangle {
        anchors.left: parent.left
        anchors.top: parent.top
        anchors.margins: Theme.spacing.sm
        width: Math.max(height, number.implicitWidth + Theme.spacing.md)
        height: number.implicitHeight + Theme.spacing.xs
        radius: height / 2
        z: 2
        color: root.active ? Theme.primary : Theme.surfaceContainerHighest

        StyledText {
            id: number

            anchors.centerIn: parent
            text: root.wsId
            color: root.active ? Theme.onPrimary : Theme.onSurface
            font.pixelSize: Theme.font.labelLarge
            font.weight: Theme.weight.bold
        }
    }
}
