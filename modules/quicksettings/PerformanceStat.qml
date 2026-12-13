// Riquadro della pagina Prestazioni: etichetta, valore grande, dettaglio e una barretta che si
// riempie (0..1). Sopra soglia (`warnAt`) la barretta passa al colore d'errore.
import QtQuick
import qs.common
import qs.components

Rectangle {
    id: root

    property string icon: ""
    property string label: ""
    property string value: ""
    property string detail: ""
    property real fraction: 0
    property real warnAt: 0.9
    readonly property bool warning: fraction >= warnAt

    implicitHeight: content.implicitHeight + Theme.spacing.md * 2
    radius: Theme.shape.large
    color: Theme.surfaceContainerHighest

    Column {
        id: content

        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.margins: Theme.spacing.md
        spacing: Theme.spacing.xxs

        Row {
            spacing: Theme.spacing.xs

            MaterialIcon {
                anchors.verticalCenter: parent.verticalCenter
                icon: root.icon
                size: Theme.icon.small
                color: Theme.onSurfaceVariant
            }

            StyledText {
                anchors.verticalCenter: parent.verticalCenter
                text: root.label
                color: Theme.onSurfaceVariant
                font.pixelSize: Theme.font.labelMedium
            }
        }

        StyledText {
            width: parent.width
            text: root.value
            elide: Text.ElideRight
            color: root.warning ? Theme.error : Theme.onSurface
            font.pixelSize: Theme.font.titleMedium
            font.weight: Theme.weight.bold
        }

        // Il dettaglio occupa sempre la sua riga, così i riquadri vicini restano alti uguali.
        StyledText {
            width: parent.width
            text: root.detail || " "
            elide: Text.ElideRight
            color: Theme.onSurfaceVariant
            font.pixelSize: Theme.font.labelSmall
            bottomPadding: Theme.spacing.xs
        }

        Rectangle {
            width: parent.width
            height: Theme.quickSettings.meterHeight
            radius: height / 2
            color: Theme.surfaceContainerLow

            // Niente animazione sulla larghezza: cambia ogni 2 s e a 144 Hz ogni movimento costa.
            Rectangle {
                width: Math.max(height, parent.width * Math.min(1, root.fraction))
                height: parent.height
                radius: height / 2
                color: root.warning ? Theme.error : Theme.primary

                Behavior on color {
                    ColorAnim {}
                }
            }
        }
    }
}
