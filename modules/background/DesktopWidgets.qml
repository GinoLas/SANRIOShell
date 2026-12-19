// Widget del desktop, uno strato per monitor sopra lo sfondo e sotto le finestre: orologio,
// meteo, musica e santino compaiono quando il workspace attivo è vuoto (le loro pill lasciano la barra,
// vedi Workspaces.onDesktop) e spariscono appena si apre un'app. Si spostano trascinandoli e si
// ridimensionano a scatti (DesktopWidget).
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
    // Nulla da disegnare né da cliccare finché nessun widget deve vedersi (o sta ancora sfumando).
    // Non usare "visible" dei widget: in una finestra nascosta sono sempre invisibili e la
    // finestra non si riaprirebbe più.
    visible: clock.present || weather.present || media.present || santino.present

    // Mentre si trascina o ridimensiona, tutto lo schermo: il puntatore esce dal widget (per
    // ingrandirlo bisogna andare oltre il suo bordo) e fuori dalla maschera Hyprland non manda più
    // i movimenti, quindi il widget non cresceva mai.
    readonly property bool interacting: clock.interacting || weather.interacting || media.interacting || santino.interacting

    mask: Region {
        Region {
            item: root.interacting ? fullArea : null
        }
        Region {
            item: clock.present ? clock : null
        }
        Region {
            item: weather.present ? weather : null
        }
        Region {
            item: media.present ? media : null
        }
        Region {
            item: santino.present ? santino : null
        }
    }

    DesktopWidget {
        id: clock

        key: "clock"
        fallback: Qt.point(0.5, 0.3)
        wanted: Workspaces.onDesktop("clock", root.screen)

        DesktopClock {
            renderScale: clock.factor
        }
    }

    DesktopWidget {
        id: weather

        key: "weather"
        fallback: Qt.point(0.36, 0.62)
        wanted: Workspaces.onDesktop("weather", root.screen)

        DesktopWeather {}
    }

    DesktopWidget {
        id: media

        key: "media"
        fallback: Qt.point(0.64, 0.62)
        wanted: Workspaces.onDesktop("media", root.screen)

        DesktopMedia {}
    }

    DesktopWidget {
        id: santino

        key: "santino"
        fallback: Qt.point(0.18, 0.3)
        wanted: Workspaces.onDesktop("santino", root.screen)

        DesktopSantino {
            renderScale: santino.factor
        }
    }

    Item {
        id: fullArea

        anchors.fill: parent
    }

    // Guide d'allineamento mentre si trascina un widget (linee sottili su tutto lo schermo).
    readonly property var dragged: [clock, weather, media, santino].find(w => w.guideX >= 0 || w.guideY >= 0) ?? null

    Rectangle {
        x: (root.dragged?.guideX ?? 0) - width / 2
        width: Theme.desktop.guideWidth
        height: parent.height
        visible: (root.dragged?.guideX ?? -1) >= 0
        color: Theme.primary
    }

    Rectangle {
        y: (root.dragged?.guideY ?? 0) - height / 2
        width: parent.width
        height: Theme.desktop.guideWidth
        visible: (root.dragged?.guideY ?? -1) >= 0
        color: Theme.primary
    }
}
