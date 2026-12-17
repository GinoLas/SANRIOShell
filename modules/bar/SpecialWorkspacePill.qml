// Pill del workspace speciale (scratchpad, SUPER+S), a destra dei workspace. Esiste solo se
// il workspace speciale ha finestre o è aperto: una stellina e le icone delle sue app.
// Colorata (primaryContainer) mentre è aperto su questo schermo. Clic = mostra/nasconde.
import QtQuick
import Quickshell
import qs.common
import qs.components
import qs.services

Pill {
    id: root

    required property ShellScreen screen

    readonly property var apps: Workspaces.specialApps(Theme.bar.appIcons)
    readonly property string shown: Workspaces.specialShownOn(screen)
    readonly property bool open: shown !== ""

    // Anche vuoto, se è aperto su questo schermo: si vede dove si è.
    visible: Workspaces.specialOccupied.length > 0 || open
    padding: Theme.spacing.md
    color: open ? Theme.primaryContainer : Theme.surfaceContainer

    Behavior on color {
        ColorAnim {}
    }

    MaterialIcon {
        anchors.verticalCenter: parent.verticalCenter
        icon: "auto_awesome"
        fill: root.open ? 1 : 0
        color: root.open ? Theme.onPrimaryContainer : Theme.onSurfaceVariant
    }

    Repeater {
        model: root.apps

        Item {
            id: app

            required property string modelData
            readonly property string source: Workspaces.appIcon(modelData)

            anchors.verticalCenter: parent.verticalCenter
            width: Theme.bar.appIconSize
            height: width

            Image {
                id: icon

                anchors.fill: parent
                visible: app.source !== "" && status === Image.Ready
                source: app.source
                sourceSize: Qt.size(width * 2, height * 2)
                asynchronous: true
            }

            // App senza .desktop o senza icona: una finestra generica (come nei workspace).
            MaterialIcon {
                anchors.centerIn: parent
                visible: !icon.visible
                icon: "web_asset"
                size: Theme.bar.appIconSize
                color: root.open ? Theme.onPrimaryContainer : Theme.onSurfaceVariant
            }
        }
    }

    // Handler e non MouseArea: il contenuto della Pill sta in una Row, che non accetta ancore.
    TapHandler {
        onTapped: Workspaces.toggleSpecial(root.shown || Workspaces.specialOccupied[0]?.name || "special:magic")
    }
    HoverHandler {
        cursorShape: Qt.PointingHandCursor
    }
}
