// Contenitore di un widget del desktop: lo posiziona (centro in frazioni dello schermo, da
// settings.json o predefinito), lo fa comparire/sparire con molla e dissolvenza e lo rende
// trascinabile ovunque; al rilascio la posizione viene salvata. I clic sul contenuto
// (es. i pulsanti della musica) funzionano: il trascinamento parte solo muovendo il mouse.
import QtQuick
import qs.common

Item {
    id: root

    required property string key
    // Posizione predefinita del centro, in frazioni dello schermo.
    property point fallback: Qt.point(0.5, 0.5)
    // Deve stare sul desktop (binding dall'esterno). "shown" lo segue un istante dopo: calcolarlo
    // direttamente, quando compare una finestra, rilegge le finestre di Hyprland mentre si stanno
    // aggiornando ("binding loop").
    property bool wanted: false
    property bool shown: false
    default property alias content: holder.data

    readonly property var saved: Settings.desktop.positions?.[key] ?? null
    readonly property point center: saved ? Qt.point(saved.x, saved.y) : fallback

    function place(): void {
        if (drag.active || !parent)
            return;
        x = Math.max(0, Math.min(parent.width - width, center.x * parent.width - width / 2));
        y = Math.max(0, Math.min(parent.height - height, center.y * parent.height - height / 2));
    }

    // Deve vedersi o sta ancora sfumando (indipendente dalla visibilità della finestra).
    readonly property bool present: shown || opacity > 0

    width: holder.childrenRect.width
    height: holder.childrenRect.height
    visible: opacity > 0
    opacity: shown ? 1 : 0
    scale: shown ? 1 : 0.92
    onCenterChanged: place()
    onWidthChanged: place()
    onHeightChanged: place()
    onWantedChanged: settle.restart()
    onShownChanged: place()
    Component.onCompleted: {
        shown = wanted;
        place();
    }

    Timer {
        id: settle

        interval: 0
        onTriggered: root.shown = root.wanted
    }

    // La finestra ha la sua misura solo dopo essere comparsa: si riposiziona allora.
    Connections {
        target: root.parent
        function onWidthChanged(): void {
            root.place();
        }
        function onHeightChanged(): void {
            root.place();
        }
    }

    Behavior on opacity {
        EffectAnim {
            speed: "slow"
        }
    }
    Behavior on scale {
        SpatialAnim {
            speed: "panel"
        }
    }

    Item {
        id: holder

        anchors.fill: parent
    }

    DragHandler {
        id: drag

        cursorShape: active ? Qt.ClosedHandCursor : Qt.ArrowCursor
        xAxis.minimum: 0
        xAxis.maximum: root.parent ? root.parent.width - root.width : 0
        yAxis.minimum: 0
        yAxis.maximum: root.parent ? root.parent.height - root.height : 0
        onActiveChanged: {
            if (active || !root.parent)
                return;
            const positions = Object.assign({}, Settings.desktop.positions);
            positions[root.key] = {
                x: (root.x + root.width / 2) / root.parent.width,
                y: (root.y + root.height / 2) / root.parent.height
            };
            Settings.desktop.positions = positions;
        }
    }
}
