// Contenitore a pillola usato dalla barra: sfondo surfaceContainer, angoli "full",
// larghezza che segue il contenuto con un'animazione a molla.
// I figli dichiarati dentro <Pill> finiscono in una Row centrata.
import QtQuick
import qs.common

Rectangle {
    id: root

    default property alias content: row.data
    property int padding: Theme.bar.pillPadding
    property alias spacing: row.spacing

    implicitWidth: row.implicitWidth + padding * 2
    implicitHeight: Theme.bar.pillHeight
    radius: Math.min(height / 2, Theme.shape.full)
    color: Theme.surfaceContainer

    Behavior on implicitWidth {
        SpatialAnim {}
    }

    Row {
        id: row

        anchors.centerIn: parent
        spacing: Theme.spacing.sm
    }
}
