// Riga di un'impostazione: icona, titolo, descrizione facoltativa e il controllo a destra
// (interruttore, pulsanti segmentati…) passato come figlio. Se `clickable`, tutta la riga è
// cliccabile (`clicked`), ad esempio per un interruttore.
import QtQuick
import qs.common
import qs.components

Item {
    id: root

    property string icon: ""
    property string title: ""
    property string description: ""
    property bool clickable: false
    default property alias control: controlRow.data

    signal clicked

    width: parent?.width ?? 0
    implicitHeight: Math.max(Theme.settings.rowMinHeight, texts.implicitHeight + Theme.spacing.md * 2, controlRow.implicitHeight + Theme.spacing.md * 2)

    StateLayer {
        visible: root.clickable
        hovered: mouse.containsMouse
        pressed: mouse.pressed
    }

    MouseArea {
        id: mouse

        anchors.fill: parent
        enabled: root.clickable
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }

    MaterialIcon {
        id: glyph

        visible: root.icon !== ""
        anchors.left: parent.left
        anchors.leftMargin: Theme.spacing.xl
        anchors.verticalCenter: parent.verticalCenter
        icon: root.icon
        size: Theme.icon.medium
        color: Theme.onSurfaceVariant
    }

    Column {
        id: texts

        anchors.left: glyph.visible ? glyph.right : parent.left
        anchors.leftMargin: Theme.spacing.xl
        anchors.right: controlRow.left
        anchors.rightMargin: Theme.spacing.lg
        anchors.verticalCenter: parent.verticalCenter
        spacing: Theme.spacing.xxs

        StyledText {
            width: parent.width
            text: root.title
            elide: Text.ElideRight
            font.pixelSize: Theme.font.bodyLarge
        }

        StyledText {
            visible: root.description !== ""
            width: parent.width
            text: root.description
            wrapMode: Text.WordWrap
            color: Theme.onSurfaceVariant
            font.pixelSize: Theme.font.bodyMedium
        }
    }

    Row {
        id: controlRow

        anchors.right: parent.right
        anchors.rightMargin: Theme.spacing.xl
        anchors.verticalCenter: parent.verticalCenter
        spacing: Theme.spacing.sm
    }
}
