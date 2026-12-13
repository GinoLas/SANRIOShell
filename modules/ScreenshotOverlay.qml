// Selezione dello screenshot (Stamp o SUPER+SHIFT+P): lo schermo col focus si scurisce e si
// sceglie cosa catturare. Regione: trascina un rettangolo. Finestra: passa sopra una finestra e
// clicca. Schermo: clic ovunque. La zona scelta resta chiara, con il bordo del colore del tema.
// Esc chiude. Lo scatto vero lo fa services/Screenshot dopo che questa finestra è sparita.
import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.common
import qs.components
import qs.services

PanelWindow {
    id: root

    readonly property bool open: GlobalStates.screenshotOpen
    property string mode: "region"
    property bool video: false
    // Selezione in corso (coordinate locali al monitor).
    property point start: Qt.point(0, 0)
    property rect selection: Qt.rect(0, 0, 0, 0)
    property bool dragging: false
    // Finestra sotto il mouse in modalità "finestra" (coordinate locali), o null.
    property var hovered: null
    // La zona chiara: selezione, finestra sotto il mouse o tutto lo schermo.
    readonly property rect hole: mode === "screen" ? Qt.rect(0, 0, width, height) : mode === "window" ? (hovered ? Qt.rect(hovered.x, hovered.y, hovered.width, hovered.height) : Qt.rect(0, 0, 0, 0)) : selection

    function close(): void {
        GlobalStates.screenshotOpen = false;
    }

    // Da coordinate locali a "x,y wxh" globali, come le vuole grim.
    function finish(r: rect): void {
        const g = `${Math.round(r.x + screen.x)},${Math.round(r.y + screen.y)} ${Math.round(r.width)}x${Math.round(r.height)}`;
        close();
        if (video)
            Screenshot.startRecording(g, "");
        else
            Screenshot.capture(g, "");
    }

    function finishScreen(): void {
        close();
        if (video)
            Screenshot.startRecording("", screen.name);
        else
            Screenshot.capture("", screen.name);
    }

    function windowAt(x: real, y: real): var {
        const gx = x + screen.x, gy = y + screen.y;
        const w = Screenshot.windows.find(w => gx >= w.x && gx < w.x + w.width && gy >= w.y && gy < w.y + w.height);
        return w ? {
            x: w.x - screen.x,
            y: w.y - screen.y,
            width: w.width,
            height: w.height
        } : null;
    }

    screen: GlobalStates.focusedScreen
    visible: open
    color: "transparent"
    anchors {
        top: true
        bottom: true
        left: true
        right: true
    }
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "quickshell:screenshot"
    WlrLayershell.keyboardFocus: open ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

    onOpenChanged: {
        if (!open)
            return;
        selection = Qt.rect(0, 0, 0, 0);
        dragging = false;
        hovered = null;
        Screenshot.loadWindows(screen.name);
        keys.forceActiveFocus();
    }

    Item {
        id: keys

        anchors.fill: parent
        focus: true
        Keys.onEscapePressed: root.close()
        Keys.onReturnPressed: if (root.mode === "screen")
            root.finishScreen()
    }

    // Velo scuro intorno alla zona chiara: quattro rettangoli (sopra, sotto, sinistra, destra).
    Repeater {
        model: [Qt.rect(0, 0, root.width, root.hole.y), Qt.rect(0, root.hole.y + root.hole.height, root.width, root.height - root.hole.y - root.hole.height), Qt.rect(0, root.hole.y, root.hole.x, root.hole.height), Qt.rect(root.hole.x + root.hole.width, root.hole.y, root.width - root.hole.x - root.hole.width, root.hole.height)]

        Rectangle {
            required property rect modelData

            x: modelData.x
            y: modelData.y
            width: Math.max(0, modelData.width)
            height: Math.max(0, modelData.height)
            color: Theme.scrim
            opacity: Theme.opacity.scrim
        }
    }

    // Bordo della zona scelta e misure.
    Rectangle {
        visible: root.hole.width > 0 && root.hole.height > 0
        x: root.hole.x
        y: root.hole.y
        width: root.hole.width
        height: root.hole.height
        color: "transparent"
        border.width: Theme.borderWidth
        border.color: Theme.primary
        radius: root.mode === "screen" ? 0 : Theme.shape.extraSmall

        Rectangle {
            visible: root.mode === "region"
            anchors.top: parent.bottom
            anchors.topMargin: Theme.spacing.xs
            anchors.horizontalCenter: parent.horizontalCenter
            width: sizeLabel.implicitWidth + Theme.spacing.md
            height: sizeLabel.implicitHeight + Theme.spacing.xs
            radius: height / 2
            color: Theme.primary

            StyledText {
                id: sizeLabel

                anchors.centerIn: parent
                text: `${Math.round(root.hole.width)} × ${Math.round(root.hole.height)}`
                color: Theme.onPrimary
                font.pixelSize: Theme.font.labelMedium
                font.weight: Theme.weight.bold
            }
        }
    }

    MouseArea {
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: root.mode === "region" ? Qt.CrossCursor : Qt.PointingHandCursor
        onPressed: event => {
            if (root.mode !== "region")
                return;
            root.start = Qt.point(event.x, event.y);
            root.selection = Qt.rect(event.x, event.y, 0, 0);
            root.dragging = true;
        }
        onPositionChanged: event => {
            if (root.mode === "window")
                root.hovered = root.windowAt(event.x, event.y);
            else if (root.dragging)
                root.selection = Qt.rect(Math.min(root.start.x, event.x), Math.min(root.start.y, event.y), Math.abs(event.x - root.start.x), Math.abs(event.y - root.start.y));
        }
        onReleased: {
            if (root.mode !== "region" || !root.dragging)
                return;
            root.dragging = false;
            // Un clic senza trascinare non è una selezione.
            if (root.selection.width > 4 && root.selection.height > 4)
                root.finish(root.selection);
            else
                root.selection = Qt.rect(0, 0, 0, 0);
        }
        onClicked: event => {
            if (root.mode === "screen")
                root.finishScreen();
            else if (root.mode === "window" && root.hovered)
                root.finish(Qt.rect(root.hovered.x, root.hovered.y, root.hovered.width, root.hovered.height));
        }
    }

    ScreenshotToolbar {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        anchors.bottomMargin: Theme.spacing.xxl
        // Mentre si trascina la barra sparisce, per non coprire la selezione.
        opacity: root.dragging ? 0 : 1
        mode: root.mode
        video: root.video
        onModeSelected: m => {
            root.mode = m;
            root.selection = Qt.rect(0, 0, 0, 0);
            root.hovered = null;
        }
        onVideoSelected: v => root.video = v
        onCloseRequested: root.close()

        Behavior on opacity {
            EffectAnim {}
        }
    }
}
