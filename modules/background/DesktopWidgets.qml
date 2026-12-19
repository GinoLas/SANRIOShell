// Widget del desktop, uno strato per monitor sopra lo sfondo e sotto le finestre: orologio,
// meteo e musica compaiono quando il workspace attivo è vuoto (le loro pill lasciano la barra,
// vedi Workspaces.onDesktop) e spariscono appena si apre un'app. Si spostano trascinandoli.
// La maschera di input copre solo i widget: altrove i clic passano.
import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.common
import qs.services

PanelWindow {
    id: root

    required property ShellScreen modelData

    screen: modelData
    anchors {
        top: true
        bottom: true
        left: true
        right: true
    }
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Bottom
    WlrLayershell.namespace: "quickshell:desktop"
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
    color: "transparent"
    // Nulla da disegnare né da cliccare finché nessun widget è visibile.
    visible: clock.visible || weather.visible || media.visible

    mask: Region {
        Region {
            item: clock.visible ? clock : null
        }
        Region {
            item: weather.visible ? weather : null
        }
        Region {
            item: media.visible ? media : null
        }
    }

    DesktopWidget {
        id: clock

        key: "clock"
        fallback: Qt.point(0.5, 0.3)
        shown: Workspaces.onDesktop("clock", root.screen)

        DesktopClock {}
    }

    DesktopWidget {
        id: weather

        key: "weather"
        fallback: Qt.point(0.36, 0.62)
        shown: Workspaces.onDesktop("weather", root.screen)

        DesktopWeather {}
    }

    DesktopWidget {
        id: media

        key: "media"
        fallback: Qt.point(0.64, 0.62)
        shown: Workspaces.onDesktop("media", root.screen)

        DesktopMedia {}
    }
}
