// Pulsanti segmentati M3: una riga di opzioni a scelta singola (es. Automatico / Chiaro / Scuro).
// Il segmento scelto è pieno (secondaryContainer) con una spunta; gli estremi sono arrotondati.
// `options`: array di { value, label, icon? }. Clic = `selected(value)`.
import QtQuick
import qs.common

Row {
    id: root

    property var options: []
    property string current: ""

    signal selected(string value)

    Repeater {
        model: root.options

        Rectangle {
            id: segment

            required property var modelData
            required property int index
            readonly property bool active: modelData.value === root.current
            readonly property bool first: index === 0
            readonly property bool last: index === root.options.length - 1

            implicitWidth: content.implicitWidth + Theme.spacing.lg * 2
            implicitHeight: Theme.iconButtonSize
            color: active ? Theme.secondaryContainer : "transparent"
            border.width: 1
            border.color: Theme.outline
            topLeftRadius: first ? height / 2 : Theme.shape.extraSmall
            bottomLeftRadius: first ? height / 2 : Theme.shape.extraSmall
            topRightRadius: last ? height / 2 : Theme.shape.extraSmall
            bottomRightRadius: last ? height / 2 : Theme.shape.extraSmall

            Behavior on color {
                ColorAnim {}
            }

            StateLayer {
                hovered: mouse.containsMouse
                pressed: mouse.pressed
            }

            Row {
                id: content

                anchors.centerIn: parent
                spacing: Theme.spacing.xs

                MaterialIcon {
                    anchors.verticalCenter: parent.verticalCenter
                    visible: segment.active || (segment.modelData.icon ?? "") !== ""
                    icon: segment.active ? "check" : (segment.modelData.icon ?? "")
                    size: Theme.icon.small
                    color: segment.active ? Theme.onSecondaryContainer : Theme.onSurface
                }

                StyledText {
                    anchors.verticalCenter: parent.verticalCenter
                    text: segment.modelData.label
                    color: segment.active ? Theme.onSecondaryContainer : Theme.onSurface
                    font.pixelSize: Theme.font.labelLarge
                    font.weight: Theme.weight.medium
                }
            }

            MouseArea {
                id: mouse

                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: root.selected(segment.modelData.value)
            }
        }
    }
}
