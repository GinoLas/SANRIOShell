// Nome dell'utente sotto la foto. Con più utenti compaiono due frecce per cambiare.
import QtQuick

Row {
    id: root

    property string text: ""
    property bool switchable: false

    signal previous
    signal next

    spacing: Theme.spacing.sm

    component Arrow: Icon {
        id: arrow

        signal clicked

        anchors.verticalCenter: parent.verticalCenter
        visible: root.switchable
        size: Theme.icon.large
        color: area.containsMouse ? Theme.onImageColor : Theme.onImageVariantColor

        MouseArea {
            id: area

            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: arrow.clicked()
        }
    }

    Arrow {
        icon: "chevron_left"
        onClicked: root.previous()
    }

    Text {
        anchors.verticalCenter: parent.verticalCenter
        text: root.text
        color: Theme.onImageColor
        font.family: Theme.fontFamily
        font.pixelSize: Theme.font.headlineSmall
        font.weight: Font.Bold
    }

    Arrow {
        icon: "chevron_right"
        onClicked: root.next()
    }
}
