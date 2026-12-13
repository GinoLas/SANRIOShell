// Selettore di immagini interno (alternativa al selettore di sistema): sfoglia la cartella
// Immagini dell'utente e le sue sottocartelle. In alto il percorso e "Su"; sotto una griglia con
// cartelle (icona) e miniature. Clic su un'immagine = `picked(path)`.
import QtQuick
import Qt.labs.folderlistmodel
import qs.common
import qs.components
import qs.services

Column {
    id: root

    property string folder: User.picturesRoot

    signal picked(string path)
    signal canceled

    spacing: Theme.spacing.md

    Row {
        width: parent.width
        spacing: Theme.spacing.sm

        IconButton {
            icon: "arrow_upward"
            enabled: root.folder !== User.picturesRoot
            opacity: enabled ? 1 : Theme.opacity.disabled
            onClicked: root.folder = root.folder.slice(0, root.folder.lastIndexOf("/"))
        }

        StyledText {
            anchors.verticalCenter: parent.verticalCenter
            width: parent.width - Theme.iconButtonSize - cancel.width - parent.spacing * 2
            elide: Text.ElideLeft
            text: root.folder.replace(User.picturesRoot, "Immagini")
            font.weight: Theme.weight.medium
        }

        TextButton {
            id: cancel

            tonal: true
            icon: "close"
            text: "Annulla"
            onClicked: root.canceled()
        }
    }

    GridView {
        id: grid

        width: parent.width
        height: Math.max(cellHeight, Math.min(Math.ceil(count / Theme.settings.pickerColumns), 3) * cellHeight)
        cellWidth: width / Theme.settings.pickerColumns
        cellHeight: cellWidth
        clip: true
        boundsBehavior: Flickable.StopAtBounds

        model: FolderListModel {
            folder: `file://${root.folder}`
            nameFilters: ["*.png", "*.jpg", "*.jpeg", "*.webp", "*.PNG", "*.JPG", "*.JPEG", "*.WEBP"]
            showDirsFirst: true
            showDotAndDotDot: false
            sortField: FolderListModel.Name
        }

        StyledText {
            anchors.centerIn: parent
            visible: grid.count === 0
            text: "Nessuna immagine in questa cartella"
            color: Theme.onSurfaceVariant
        }

        delegate: Item {
            id: cell

            required property string filePath
            required property string fileName
            required property bool fileIsDir

            width: grid.cellWidth
            height: grid.cellHeight

            Rectangle {
                id: tile

                anchors.fill: parent
                anchors.margins: Theme.spacing.xs
                radius: mouse.pressed ? Theme.shape.medium : Theme.shape.large
                color: Theme.surfaceContainerHigh
                clip: true

                Behavior on radius {
                    SpatialAnim {
                        speed: "fast"
                    }
                }

                Image {
                    anchors.fill: parent
                    visible: !cell.fileIsDir
                    source: cell.fileIsDir ? "" : `file://${cell.filePath}`
                    fillMode: Image.PreserveAspectCrop
                    asynchronous: true
                    sourceSize: Qt.size(width * 2, height * 2)
                }

                Column {
                    anchors.centerIn: parent
                    visible: cell.fileIsDir
                    spacing: Theme.spacing.xs

                    MaterialIcon {
                        anchors.horizontalCenter: parent.horizontalCenter
                        icon: "folder"
                        fill: 1
                        size: Theme.icon.large
                        color: Theme.primary
                    }

                    StyledText {
                        width: tile.width - Theme.spacing.md
                        horizontalAlignment: Text.AlignHCenter
                        elide: Text.ElideRight
                        text: cell.fileName
                        font.pixelSize: Theme.font.labelMedium
                    }
                }

                StateLayer {
                    hovered: mouse.containsMouse
                    pressed: mouse.pressed
                }
            }

            MouseArea {
                id: mouse

                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: cell.fileIsDir ? root.folder = cell.filePath : root.picked(cell.filePath)
            }
        }
    }
}
