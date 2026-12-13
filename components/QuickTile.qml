// Riquadro dei quick settings (M3 Expressive): icona in un cerchio, titolo e stato.
// Spento = superficie tonale con angoli "a pillola"; acceso = primaryContainer con angoli
// più squadrati (morphing di forma). Se `hasDetails`, a destra una freccia apre la pagina
// di dettaglio (es. elenco reti) separata dal clic principale (accendi/spegni).
import QtQuick
import qs.common

Rectangle {
    id: root

    property string icon: ""
    property string title: ""
    property string subtitle: ""
    property bool active: false
    property bool hasDetails: false
    property bool available: true

    signal toggled
    signal detailsClicked

    readonly property color fg: active ? Theme.onPrimaryContainer : Theme.onSurface

    implicitHeight: Theme.quickSettings.tileHeight
    radius: mainMouse.pressed ? Theme.shape.medium : active ? Theme.shape.largeIncreased : height / 2
    color: active ? Theme.primaryContainer : Theme.surfaceContainerHighest
    opacity: available ? 1 : Theme.opacity.disabled

    Behavior on radius {
        SpatialAnim {
            speed: "fast"
        }
    }
    Behavior on color {
        ColorAnim {}
    }

    StateLayer {
        hovered: mainMouse.containsMouse || detailsMouse.containsMouse
        pressed: mainMouse.pressed || detailsMouse.pressed
        color: root.fg
    }

    // Cerchio dell'icona: da acceso diventa pieno di primary.
    Rectangle {
        id: iconCircle

        anchors.left: parent.left
        anchors.leftMargin: (root.height - height) / 2
        anchors.verticalCenter: parent.verticalCenter
        width: Theme.quickSettings.tileIconSize
        height: width
        radius: root.active ? Theme.shape.medium : width / 2
        color: root.active ? Theme.primary : Theme.surfaceContainerLow

        Behavior on radius {
            SpatialAnim {
                speed: "fast"
            }
        }
        Behavior on color {
            ColorAnim {}
        }

        MaterialIcon {
            anchors.centerIn: parent
            icon: root.icon
            fill: root.active ? 1 : 0
            size: Theme.icon.medium
            color: root.active ? Theme.onPrimary : Theme.onSurfaceVariant
        }
    }

    Column {
        anchors.left: iconCircle.right
        anchors.leftMargin: Theme.spacing.md
        anchors.right: chevron.visible ? chevron.left : parent.right
        anchors.rightMargin: Theme.spacing.sm
        anchors.verticalCenter: parent.verticalCenter

        StyledText {
            width: parent.width
            text: root.title
            color: root.fg
            elide: Text.ElideRight
            font.pixelSize: Theme.font.titleSmall
            font.weight: Theme.weight.bold
        }

        StyledText {
            width: parent.width
            visible: text !== ""
            text: root.subtitle
            color: root.fg
            opacity: Theme.opacity.secondary
            elide: Text.ElideRight
            font.pixelSize: Theme.font.labelMedium
        }
    }

    MouseArea {
        id: mainMouse

        anchors.fill: parent
        enabled: root.available
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.toggled()
    }

    // Zona della freccia: sopra la MouseArea principale, apre il dettaglio.
    Item {
        id: chevron

        visible: root.hasDetails
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.bottom: parent.bottom
        width: Theme.iconButtonSize

        MaterialIcon {
            anchors.centerIn: parent
            anchors.horizontalCenterOffset: -Theme.spacing.xs
            icon: "chevron_right"
            size: Theme.icon.medium
            color: root.fg
        }

        MouseArea {
            id: detailsMouse

            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: root.detailsClicked()
        }
    }
}
