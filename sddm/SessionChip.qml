// Chip della sessione da avviare (Hyprland, Hyprland con uwsm…): clic, o F10, passa alla
// successiva. Il nome cambia con un piccolo "pop".
import QtQuick

Rectangle {
    id: root

    property string name: ""
    property int count: 0

    signal next

    implicitHeight: Theme.login.chipHeight
    implicitWidth: row.implicitWidth + Theme.spacing.lg * 2
    radius: height / 2
    color: mouse.containsMouse ? Theme.secondaryContainer : Qt.alpha(Theme.surfaceContainerHigh, Theme.login.glassOpacity)
    scale: mouse.pressed ? 0.95 : 1

    Behavior on implicitWidth {
        SpatialAnim {
            speed: "fast"
        }
    }
    Behavior on scale {
        SpatialAnim {
            speed: "fast"
        }
    }
    Behavior on color {
        ColorAnimation {
            duration: Theme.motion.effectsDefault
        }
    }

    Row {
        id: row

        anchors.centerIn: parent
        spacing: Theme.spacing.sm

        Icon {
            anchors.verticalCenter: parent.verticalCenter
            icon: "desktop_windows"
            size: Theme.icon.small
            color: mouse.containsMouse ? Theme.onSecondaryContainerColor : Theme.onSurfaceColor
        }

        Text {
            id: label

            anchors.verticalCenter: parent.verticalCenter
            text: root.name
            color: mouse.containsMouse ? Theme.onSecondaryContainerColor : Theme.onSurfaceColor
            font.family: Theme.fontFamily
            font.pixelSize: Theme.font.labelLarge
            font.weight: Font.Medium
            onTextChanged: pop.restart()

            NumberAnimation {
                id: pop

                target: label
                property: "scale"
                from: 0.85
                to: 1
                duration: Theme.motion.spatialFast
                easing.type: Easing.BezierSpline
                easing.bezierCurve: Theme.motion.spatialFastCurve
            }
        }

        Icon {
            anchors.verticalCenter: parent.verticalCenter
            visible: root.count > 1
            icon: "unfold_more"
            size: Theme.icon.small
            color: Theme.onSurfaceVariantColor
        }
    }

    MouseArea {
        id: mouse

        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.next()
    }
}
