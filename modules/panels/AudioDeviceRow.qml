// Riga di un dispositivo nella sezione "Uscita" del pannello volume: icona, nome, sottotitolo
// facoltativo. `current` = uscita attiva (primaryContainer, icona piena); `busy` = puntini
// che pulsano (es. mentre un dispositivo Bluetooth si ricollega).
import QtQuick
import qs.common
import qs.components

Rectangle {
    id: root

    property string icon: "speaker"
    property string title: ""
    property string subtitle: ""
    property bool current: false
    property bool busy: false

    signal clicked

    height: subtitle !== "" ? Theme.menu.itemHeight + Theme.spacing.md : Theme.menu.itemHeight
    radius: mouse.pressed ? Theme.shape.small : current ? Theme.shape.extraLarge : Theme.shape.medium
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
        hovered: mouse.containsMouse
        pressed: mouse.pressed
    }

    MaterialIcon {
        id: glyph

        anchors.left: parent.left
        anchors.leftMargin: Theme.spacing.md
        anchors.verticalCenter: parent.verticalCenter
        icon: root.icon
        fill: root.current ? 1 : 0
        size: Theme.icon.small
        color: root.current ? Theme.onPrimaryContainer : Theme.onSurfaceVariant

        SequentialAnimation on opacity {
            running: root.busy
            loops: Animation.Infinite
            alwaysRunToEnd: true

            EffectAnim {
                to: 0.3
                speed: "slow"
            }
            EffectAnim {
                to: 1
                speed: "slow"
            }
        }
    }

    Column {
        anchors.left: glyph.right
        anchors.leftMargin: Theme.spacing.md
        anchors.right: parent.right
        anchors.rightMargin: Theme.spacing.md
        anchors.verticalCenter: parent.verticalCenter

        StyledText {
            width: parent.width
            text: root.title
            elide: Text.ElideRight
            color: root.current ? Theme.onPrimaryContainer : Theme.onSurface
            font.weight: root.current ? Theme.weight.semibold : Theme.weight.regular
        }

        StyledText {
            visible: root.subtitle !== ""
            width: parent.width
            text: root.subtitle
            elide: Text.ElideRight
            color: Theme.onSurfaceVariant
            font.pixelSize: Theme.font.labelMedium
        }
    }

    MouseArea {
        id: mouse

        anchors.fill: parent
        enabled: !root.busy
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }
}
