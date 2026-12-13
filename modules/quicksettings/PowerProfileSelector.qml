// Profilo energetico come gruppo di pulsanti connessi (M3 Expressive "connected button
// group"): quello scelto è pieno di primary e diventa una pillola; gli altri hanno angoli
// piccoli verso i vicini e grandi all'esterno del gruppo.
import QtQuick
import qs.common
import qs.components
import qs.services

Row {
    id: root

    readonly property var profiles: PowerProfile.hasPerformance ? ["power-saver", "balanced", "performance"] : ["power-saver", "balanced"]

    spacing: Theme.spacing.xxs

    Repeater {
        model: root.profiles

        Rectangle {
            id: segment

            required property string modelData
            required property int index
            readonly property bool selected: PowerProfile.profile === modelData
            readonly property bool first: index === 0
            readonly property bool last: index === root.profiles.length - 1
            readonly property real outer: height / 2
            readonly property real inner: mouse.pressed ? Theme.shape.extraSmall : Theme.shape.small

            width: (root.width - root.spacing * (root.profiles.length - 1)) / root.profiles.length
            height: Theme.iconButtonSize + Theme.spacing.xs
            topLeftRadius: selected || first ? outer : inner
            bottomLeftRadius: selected || first ? outer : inner
            topRightRadius: selected || last ? outer : inner
            bottomRightRadius: selected || last ? outer : inner
            color: selected ? Theme.primary : Theme.surfaceContainerHighest

            Behavior on topLeftRadius {
                SpatialAnim {
                    speed: "fast"
                }
            }
            Behavior on bottomLeftRadius {
                SpatialAnim {
                    speed: "fast"
                }
            }
            Behavior on topRightRadius {
                SpatialAnim {
                    speed: "fast"
                }
            }
            Behavior on bottomRightRadius {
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
                color: segment.selected ? Theme.onPrimary : Theme.onSurface
            }

            Row {
                anchors.centerIn: parent
                spacing: Theme.spacing.xs

                MaterialIcon {
                    anchors.verticalCenter: parent.verticalCenter
                    icon: PowerProfile.icons[segment.modelData]
                    fill: segment.selected ? 1 : 0
                    size: Theme.icon.small
                    color: segment.selected ? Theme.onPrimary : Theme.onSurfaceVariant
                }

                StyledText {
                    anchors.verticalCenter: parent.verticalCenter
                    text: PowerProfile.labels[segment.modelData]
                    color: segment.selected ? Theme.onPrimary : Theme.onSurface
                    font.pixelSize: Theme.font.labelLarge
                    font.weight: segment.selected ? Theme.weight.semibold : Theme.weight.regular
                }
            }

            MouseArea {
                id: mouse

                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: PowerProfile.set(segment.modelData)
            }
        }
    }
}
