// Barra laterale del menu della shell: foto e nome in alto, poi una voce per sezione.
// La voce attiva è una pillola secondaryContainer con icona piena (stile navigation drawer M3).
import QtQuick
import qs.common
import qs.components
import qs.services

Rectangle {
    id: root

    property var sections: []

    color: Theme.surfaceContainerLow

    Column {
        anchors.fill: parent
        anchors.margins: Theme.spacing.md
        anchors.topMargin: Theme.spacing.xl
        spacing: Theme.spacing.xxs

        Row {
            leftPadding: Theme.spacing.md
            bottomPadding: Theme.spacing.xl
            spacing: Theme.spacing.md

            UserAvatar {
                size: Theme.iconButtonSize
            }

            Column {
                anchors.verticalCenter: parent.verticalCenter

                StyledText {
                    text: "Impostazioni"
                    font.family: Theme.titleFontFamily
                    font.pixelSize: Theme.font.titleLarge
                    font.weight: Theme.weight.bold
                }

                StyledText {
                    text: User.displayName
                    color: Theme.onSurfaceVariant
                    font.pixelSize: Theme.font.labelMedium
                }
            }
        }

        Repeater {
            model: root.sections

            Rectangle {
                id: item

                required property var modelData
                readonly property bool active: GlobalStates.settingsSection === modelData.id

                width: parent.width
                height: Theme.settings.navItemHeight
                radius: height / 2
                color: active ? Theme.secondaryContainer : "transparent"

                Behavior on color {
                    ColorAnim {}
                }

                StateLayer {
                    hovered: mouse.containsMouse
                    pressed: mouse.pressed
                }

                Row {
                    anchors.left: parent.left
                    anchors.leftMargin: Theme.spacing.lg
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: Theme.spacing.md

                    MaterialIcon {
                        anchors.verticalCenter: parent.verticalCenter
                        icon: item.modelData.icon
                        fill: item.active ? 1 : 0
                        size: Theme.icon.medium
                        color: item.active ? Theme.onSecondaryContainer : Theme.onSurfaceVariant
                    }

                    StyledText {
                        anchors.verticalCenter: parent.verticalCenter
                        text: item.modelData.label
                        color: item.active ? Theme.onSecondaryContainer : Theme.onSurfaceVariant
                        font.pixelSize: Theme.font.labelLarge
                        font.weight: item.active ? Theme.weight.bold : Theme.weight.medium
                    }
                }

                MouseArea {
                    id: mouse

                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: GlobalStates.settingsSection = item.modelData.id
                }
            }
        }
    }
}
