// Riga di un elenco nei pannelli (reti, dispositivi): icona, titolo, sottotitolo facoltativo,
// elementi a destra passati come figli. `highlighted` = elemento attivo (primaryContainer,
// angoli a pillola). Sotto la riga può comparire un'area extra (`expansion`), es. il campo password.
import QtQuick
import qs.common

Rectangle {
    id: root

    property string icon: ""
    property string title: ""
    property string subtitle: ""
    property color subtitleColor: highlighted ? Theme.onPrimaryContainer : Theme.onSurfaceVariant
    property bool highlighted: false
    property bool busy: false
    default property alias trailing: trailingRow.data
    // Contenuto mostrato sotto, quando `expanded`.
    property alias expansion: expansionItem.data
    property bool expanded: false

    signal clicked

    readonly property color fg: highlighted ? Theme.onPrimaryContainer : Theme.onSurface

    implicitHeight: Theme.quickSettings.rowHeight + (expanded ? expansionItem.childrenRect.height + Theme.spacing.md : 0)
    radius: mouse.pressed ? Theme.shape.small : highlighted ? Theme.shape.extraLarge : Theme.shape.large
    color: highlighted ? Theme.primaryContainer : expanded ? Theme.surfaceContainerHigh : "transparent"
    clip: true

    Behavior on implicitHeight {
        SpatialAnim {
            speed: "fast"
        }
    }
    Behavior on radius {
        SpatialAnim {
            speed: "fast"
        }
    }
    Behavior on color {
        ColorAnim {}
    }

    // Velo hover/pressione su tutta la riga (prende gli angoli arrotondati).
    StateLayer {
        hovered: mouse.containsMouse
        pressed: mouse.pressed
        color: root.fg
    }

    Item {
        id: head

        width: parent.width
        height: Theme.quickSettings.rowHeight

        MouseArea {
            id: mouse

            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: root.clicked()
        }

        MaterialIcon {
            id: iconItem

            anchors.left: parent.left
            anchors.leftMargin: Theme.spacing.lg
            anchors.verticalCenter: parent.verticalCenter
            icon: root.icon
            fill: root.highlighted ? 1 : 0
            size: Theme.icon.medium
            color: root.highlighted ? Theme.onPrimaryContainer : Theme.onSurfaceVariant
            // Durante un'operazione in corso l'icona "respira".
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
            anchors.left: iconItem.right
            anchors.leftMargin: Theme.spacing.lg
            anchors.right: trailingRow.left
            anchors.rightMargin: Theme.spacing.sm
            anchors.verticalCenter: parent.verticalCenter

            StyledText {
                width: parent.width
                text: root.title
                elide: Text.ElideRight
                color: root.fg
                font.weight: root.highlighted ? Theme.weight.semibold : Theme.weight.regular
            }

            StyledText {
                width: parent.width
                visible: text !== ""
                text: root.subtitle
                elide: Text.ElideRight
                color: root.subtitleColor
                font.pixelSize: Theme.font.labelMedium
            }
        }

        Row {
            id: trailingRow

            anchors.right: parent.right
            anchors.rightMargin: Theme.spacing.sm
            anchors.verticalCenter: parent.verticalCenter
            spacing: Theme.spacing.xs
        }
    }

    Item {
        id: expansionItem

        anchors.top: head.bottom
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.margins: Theme.spacing.md
        anchors.topMargin: 0
        visible: root.expanded
        height: childrenRect.height
    }
}
