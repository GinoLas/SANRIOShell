// Contenuto della barra: tre gruppi di pill (sinistra, centro, destra) allineati in alto.
// Le pill espandibili crescono verso il basso diventando pannelli; crescendo in larghezza
// spingono le vicine (le Row ricalcolano le posizioni a ogni fotogramma dell'animazione).
import QtQuick
import Quickshell
import Quickshell.Services.SystemTray
import qs.common
import qs.services
import qs.modules.launcher
import qs.modules.media
import qs.modules.notifications
import qs.modules.themes

Item {
    id: root

    required property ShellScreen screen
    // Esposti per la maschera di input di BarWindow.
    readonly property alias leftGroup: left
    readonly property alias centerGroup: center
    readonly property alias rightGroup: right
    // Un pannello non può superare questa altezza (resta un margine dal fondo dello schermo).
    // Dallo schermo, non dalla finestra: la finestra è bassa finché nessun pannello è aperto.
    readonly property real maxPanelHeight: screen.height - Theme.bar.margin - Theme.panel.screenMargin

    // Esc chiude il pannello aperto: arriva qui risalendo dal pannello che ha il focus.
    Keys.onEscapePressed: GlobalStates.close()

    Row {
        id: left

        anchors.left: parent.left
        anchors.leftMargin: Theme.bar.sideMargin
        anchors.top: parent.top
        anchors.topMargin: Theme.bar.margin
        spacing: Theme.bar.gap

        ThemePill {
            screen: root.screen
            maxPanelHeight: root.maxPanelHeight
        }

        WorkspacesPill {
            visible: Settings.bar.showWorkspaces
            screen: root.screen
        }

        SpecialWorkspacePill {
            screen: root.screen
        }

        // Meteo, musica e orologio lasciano la barra quando il loro widget è sul desktop
        // (workspace vuoto, vedi modules/background/DesktopWidgets.qml).
        WeatherPill {
            visible: presence > 0.01
            tucked: Workspaces.onDesktop("weather", root.screen)
            screen: root.screen
            maxPanelHeight: root.maxPanelHeight
        }
    }

    // Centro: la lente del launcher e la pill della musica (si espandono verso entrambi i lati).
    Row {
        id: center

        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.top
        anchors.topMargin: Theme.bar.margin
        spacing: Theme.bar.gap

        SearchPill {
            visible: Settings.bar.showSearch
            screen: root.screen
            maxPanelHeight: root.maxPanelHeight
        }

        MediaPill {
            visible: Settings.bar.showMedia && Media.hasPlayer && presence > 0.01
            tucked: Workspaces.onDesktop("media", root.screen)
            screen: root.screen
            maxPanelHeight: root.maxPanelHeight
        }
    }

    Row {
        id: right

        anchors.right: parent.right
        anchors.rightMargin: Theme.bar.sideMargin
        anchors.top: parent.top
        anchors.topMargin: Theme.bar.margin
        spacing: Theme.bar.gap

        RecordingPill {}

        PrivacyPill {
            screen: root.screen
        }

        TrayPill {
            visible: Settings.bar.showTray && SystemTray.items.values.length > 0
        }

        StatusPill {
            visible: Settings.bar.showStatus
            screen: root.screen
            maxPanelHeight: root.maxPanelHeight
        }

        ClockPill {
            visible: presence > 0.01
            tucked: Workspaces.onDesktop("clock", root.screen)
            screen: root.screen
            maxPanelHeight: root.maxPanelHeight
        }

        NotificationPill {
            visible: Settings.bar.showNotifications
            screen: root.screen
            maxPanelHeight: root.maxPanelHeight
        }
    }
}
