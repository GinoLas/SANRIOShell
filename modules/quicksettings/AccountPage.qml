// Pagina "Foto profilo" dei quick settings (clic sulla foto nell'intestazione): foto attuale in
// grande, "Rimuovi foto" e la griglia delle immagini di ~/Pictures/Propics (4 per riga, scorre).
// Clic su un'immagine = ritagliata quadrata e salvata in ~/.face.
import QtQuick
import Quickshell.Widgets
import qs.common
import qs.components
import qs.services

Column {
    id: root

    spacing: Theme.spacing.md

    PanelHeader {
        width: parent.width
        title: "Foto profilo"
        subtitle: User.displayName
        showBack: true
        onBackClicked: GlobalStates.open("quicksettings", GlobalStates.panelScreen)
        onClicked: GlobalStates.close()
    }

    // Foto attuale e pulsante per toglierla.
    Row {
        anchors.horizontalCenter: parent.horizontalCenter
        spacing: Theme.spacing.xl

        UserAvatar {
            size: Theme.quickSettings.avatarLargeSize
            // Durante il ritaglio la foto "respira".
            SequentialAnimation on opacity {
                running: User.busy
                loops: Animation.Infinite
                alwaysRunToEnd: true

                EffectAnim {
                    to: 0.4
                    speed: "slow"
                }
                EffectAnim {
                    to: 1
                    speed: "slow"
                }
            }
        }

        Column {
            anchors.verticalCenter: parent.verticalCenter
            spacing: Theme.spacing.sm

            StyledText {
                text: User.displayName
                font.family: Theme.titleFontFamily
                font.pixelSize: Theme.font.titleLarge
                font.weight: Theme.weight.bold
            }

            StyledText {
                text: User.login
                color: Theme.onSurfaceVariant
                font.pixelSize: Theme.font.bodyMedium
            }

            TextButton {
                visible: User.hasAvatar
                tonal: true
                icon: "delete"
                text: "Rimuovi foto"
                onClicked: User.removeAvatar()
            }

            // Ritaglio a mano, altre cartelle e forma della foto: nel menu della shell.
            TextButton {
                tonal: true
                icon: "tune"
                text: "Altre opzioni"
                onClicked: GlobalStates.openSettings("account")
            }
        }
    }

    SectionLabel {
        text: "Immagini in ~/Pictures/Propics"
    }

    GridView {
        id: grid

        width: parent.width
        height: Math.min(Theme.quickSettings.avatarGridHeight, Math.max(1, Math.ceil(count / Theme.quickSettings.avatarColumns)) * cellHeight)
        cellWidth: width / Theme.quickSettings.avatarColumns
        cellHeight: cellWidth
        clip: true
        boundsBehavior: Flickable.StopAtBounds
        model: User.pictures

        StyledText {
            anchors.centerIn: parent
            visible: grid.count === 0
            width: parent.width
            wrapMode: Text.WordWrap
            horizontalAlignment: Text.AlignHCenter
            text: "Nessuna immagine nella cartella"
            color: Theme.onSurfaceVariant
        }

        delegate: Item {
            id: cell

            required property string filePath
            readonly property bool current: User.hasAvatar && Settings.user.avatarSource === filePath

            width: grid.cellWidth
            height: grid.cellHeight

            ClippingRectangle {
                id: thumb

                anchors.fill: parent
                anchors.margins: Theme.spacing.sm
                // Cerchio come la foto profilo; premuto si "schiaccia" verso il quadrato arrotondato.
                radius: mouse.pressed ? Theme.shape.large : width / 2
                color: Theme.surfaceContainerHighest
                scale: mouse.pressed ? Theme.pressedScale : 1

                Behavior on radius {
                    SpatialAnim {
                        speed: "fast"
                    }
                }
                Behavior on scale {
                    SpatialAnim {
                        speed: "fast"
                    }
                }

                Image {
                    anchors.fill: parent
                    source: `file://${cell.filePath}`
                    fillMode: Image.PreserveAspectCrop
                    asynchronous: true
                    sourceSize: Qt.size(thumb.width * 2, thumb.height * 2)
                }

                StateLayer {
                    hovered: mouse.containsMouse
                    pressed: mouse.pressed
                    color: Theme.media.onImage
                }
            }

            // Anello e spunta della foto in uso.
            Rectangle {
                visible: cell.current
                anchors.fill: thumb
                anchors.margins: -Theme.spacing.xxs
                radius: width / 2
                color: "transparent"
                border.width: Theme.themes.selectionWidth
                border.color: Theme.primary
            }

            Rectangle {
                visible: cell.current
                anchors.right: thumb.right
                anchors.bottom: thumb.bottom
                width: Theme.icon.medium + Theme.spacing.xs
                height: width
                radius: width / 2
                color: Theme.primary

                MaterialIcon {
                    anchors.centerIn: parent
                    icon: "check"
                    size: Theme.icon.small
                    color: Theme.onPrimary
                }
            }

            MouseArea {
                id: mouse

                anchors.fill: thumb
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: User.setAvatar(cell.filePath)
            }
        }
    }
}
