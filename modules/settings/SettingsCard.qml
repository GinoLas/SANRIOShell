// Gruppo di impostazioni: titoletto sopra e una scheda arrotondata (surfaceContainer) con le
// righe dentro, separate da sottili divisori. I figli diventano le righe.
import QtQuick
import qs.common
import qs.components

Column {
    id: root

    property string title: ""
    default property alias rows: rowsColumn.data

    spacing: Theme.spacing.sm

    SectionLabel {
        visible: root.title !== ""
        text: root.title
    }

    Rectangle {
        width: parent.width
        height: rowsColumn.implicitHeight + Theme.spacing.sm * 2
        radius: Theme.shape.extraLarge
        color: Theme.surfaceContainer

        Column {
            id: rowsColumn

            anchors.left: parent.left
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
        }
    }
}
