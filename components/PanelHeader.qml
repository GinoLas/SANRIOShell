// Intestazione di un pannello: titolo (e sottotitolo facoltativo). Occupa la fascia dove
// prima c'era la pill: cliccarla chiude il pannello ("nuovo clic sulla pill").
// Facoltativi: freccia "indietro" a sinistra (pagine di dettaglio) ed elementi a destra
// (es. un interruttore), passati come figli.
import QtQuick
import qs.common

Item {
    id: root

    property string title: ""
    property string subtitle: ""
    property color titleColor: Theme.onSurface
    property color subtitleColor: Theme.onSurfaceVariant
    property bool showBack: false
    // Elementi a destra del titolo.
    default property alias trailing: trailingRow.data

    signal clicked
    signal backClicked

    implicitWidth: (showBack ? Theme.iconButtonSize + Theme.spacing.xs : 0) + Math.max(titleText.implicitWidth, subtitleText.implicitWidth) + trailingRow.implicitWidth
    implicitHeight: Math.max(column.implicitHeight, trailingRow.implicitHeight, Theme.bar.pillHeight - Theme.panel.padding)

    // Sotto a tutto: il clic "a vuoto" sull'intestazione chiude.
    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }

    IconButton {
        id: back

        visible: root.showBack
        anchors.left: parent.left
        anchors.verticalCenter: parent.verticalCenter
        flat: true
        icon: "arrow_back"
        iconColor: root.titleColor
        onClicked: root.backClicked()
    }

    Column {
        id: column

        anchors.left: root.showBack ? back.right : parent.left
        anchors.leftMargin: root.showBack ? Theme.spacing.xs : 0
        anchors.right: trailingRow.left
        anchors.verticalCenter: parent.verticalCenter
        spacing: 0

        StyledText {
            id: titleText

            width: parent.width
            text: root.title
            color: root.titleColor
            elide: Text.ElideRight
            font.family: Theme.titleFontFamily
            font.pixelSize: Theme.font.titleLarge
            font.weight: Theme.weight.bold
        }

        StyledText {
            id: subtitleText

            width: parent.width
            visible: root.subtitle !== ""
            text: root.subtitle
            color: root.subtitleColor
            elide: Text.ElideRight
            font.pixelSize: Theme.font.bodyMedium
        }
    }

    Row {
        id: trailingRow

        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter
        spacing: Theme.spacing.sm
    }
}
