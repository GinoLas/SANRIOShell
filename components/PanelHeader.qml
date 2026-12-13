// Intestazione di un pannello: titolo (e sottotitolo facoltativo). Occupa la fascia dove
// prima c'era la pill: cliccarla chiude il pannello ("nuovo clic sulla pill").
import QtQuick
import qs.common

Item {
    id: root

    property string title: ""
    property string subtitle: ""
    property color titleColor: Theme.onSurface
    property color subtitleColor: Theme.onSurfaceVariant

    signal clicked

    implicitWidth: column.implicitWidth
    implicitHeight: Math.max(column.implicitHeight, Theme.bar.pillHeight - Theme.panel.padding)

    Column {
        id: column

        anchors.left: parent.left
        anchors.verticalCenter: parent.verticalCenter
        spacing: 0

        StyledText {
            text: root.title
            color: root.titleColor
            font.family: Theme.titleFontFamily
            font.pixelSize: Theme.font.titleLarge
            font.weight: Theme.weight.bold
        }

        StyledText {
            visible: root.subtitle !== ""
            text: root.subtitle
            color: root.subtitleColor
            font.pixelSize: Theme.font.bodyMedium
        }
    }

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }
}
