// Contenitore di un widget del desktop: lo posiziona (centro in frazioni dello schermo, da
// settings.json o predefinito), lo fa comparire/sparire con molla e dissolvenza, lo rende
// trascinabile e ridimensionabile a scatti (Theme.desktop.sizeSteps, uguali per tutti: i widget
// restano proporzionati fra loro) con l'angolo in basso a destra o la rotellina (lo strato non ha
// il focus della tastiera, quindi non vede Ctrl: basta la rotellina sopra il widget).
// Posizione e dimensione vengono salvate. Il trascinamento non ruba i gesti ai controlli
// (pulsanti, barra di avanzamento, testi che scorrono).
import QtQuick
import qs.common
import qs.components
import "DesktopSnap.js" as DesktopSnap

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
    readonly property var steps: Theme.desktop.sizeSteps
    // Fattore d'ingrandimento: quello salvato, oppure (durante il ridimensionamento) quello scelto.
    readonly property real savedFactor: Settings.desktop.sizes?.[key] ?? 1
    property real liveFactor: -1
    readonly property real factor: liveFactor > 0 ? liveFactor : savedFactor
    // Deve vedersi o sta ancora sfumando (indipendente dalla visibilità della finestra).
    readonly property bool present: shown || opacity > 0
    // Guida a cui il widget è agganciato mentre lo si trascina (coordinata sullo schermo; -1 = nessuna).
    // Trascinamento o ridimensionamento in corso: la finestra deve ricevere il mouse ovunque.
    readonly property bool interacting: drag.active || resize.active
    property real guideX: -1
    property real guideY: -1

    function place(): void {
        if (drag.active || resize.active || !parent)
            return;
        x = Math.max(0, Math.min(parent.width - width, center.x * parent.width - width / 2));
        y = Math.max(0, Math.min(parent.height - height, center.y * parent.height - height / 2));
    }

    // Scatto più vicino a un fattore qualsiasi.
    function nearestStep(f: real): real {
        return steps.reduce((best, s) => Math.abs(s - f) < Math.abs(best - f) ? s : best, steps[0]);
    }

    function saveSize(f: real): void {
        const sizes = Object.assign({}, Settings.desktop.sizes);
        sizes[key] = f;
        Settings.desktop.sizes = sizes;
    }

    // Salva il centro (la posizione è già agganciata alle guide durante il trascinamento).
    function savePosition(): void {
        if (!parent)
            return;
        const positions = Object.assign({}, Settings.desktop.positions);
        positions[key] = {
            x: (x + width / 2) / parent.width,
            y: (y + height / 2) / parent.height
        };
        Settings.desktop.positions = positions;
    }

    width: holder.childrenRect.width * factor
    height: holder.childrenRect.height * factor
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

    // Contenuto alla misura di base, ingrandito dall'angolo in alto a sinistra.
    Item {
        id: holder

        width: childrenRect.width
        height: childrenRect.height
        transformOrigin: Item.TopLeft
        scale: root.factor

        Behavior on scale {
            SpatialAnim {
                speed: "fast"
            }
        }
    }

    HoverHandler {
        id: hover
    }

    // Spostamento: non porta via i gesti a chi li ha già presi (pulsanti, slider, liste).
    // Posizione calcolata a mano (coordinate dello schermo) per agganciarla alle guide.
    DragHandler {
        id: drag

        property point start

        target: null
        enabled: !resize.containsMouse
        grabPermissions: PointerHandler.CanTakeOverFromHandlersOfDifferentType | PointerHandler.ApprovesTakeOverByAnything
        cursorShape: active ? Qt.ClosedHandCursor : Qt.ArrowCursor
        onActiveChanged: {
            if (active) {
                start = Qt.point(root.x, root.y);
            } else {
                root.guideX = -1;
                root.guideY = -1;
                root.savePosition();
            }
        }
        onCentroidChanged: {
            if (!active)
                return;
            const p = DesktopSnap.place(root, start.x + centroid.scenePosition.x - centroid.scenePressPosition.x, start.y + centroid.scenePosition.y - centroid.scenePressPosition.y, Theme.desktop);
            root.x = p.x;
            root.y = p.y;
            root.guideX = p.guideX;
            root.guideY = p.guideY;
        }
    }

    // Rotellina: uno scatto ogni "tacca" (120); i piccoli movimenti del touchpad si sommano.
    WheelHandler {
        property real pending: 0

        onWheel: event => {
            pending += event.angleDelta.y;
            if (Math.abs(pending) < Theme.desktop.wheelNotch)
                return;
            const i = root.steps.indexOf(root.nearestStep(root.factor));
            const next = Math.max(0, Math.min(root.steps.length - 1, i + (pending > 0 ? 1 : -1)));
            pending = 0;
            root.saveSize(root.steps[next]);
        }
    }

    // Maniglia nell'angolo: compare al passaggio del mouse; trascinandola la misura scatta
    // allo scalino più vicino, con l'angolo in alto a sinistra fermo.
    Rectangle {
        id: grip

        anchors.right: parent.right
        anchors.bottom: parent.bottom
        width: Theme.desktop.gripSize
        height: width
        radius: width / 2
        color: Theme.surfaceContainerHighest
        opacity: hover.hovered || resize.containsMouse || resize.active ? 1 : 0

        Behavior on opacity {
            EffectAnim {}
        }

        MaterialIcon {
            anchors.centerIn: parent
            icon: "open_in_full"
            size: Theme.icon.small
            color: Theme.onSurface
        }

        // Una MouseArea (non un DragHandler) perché accetta la pressione e la tiene per sé: un clic
        // sulla maniglia non arriva al widget sotto (l'orologio aprirebbe il calendario, ecc.).
        // Misura dalla distanza del puntatore dall'angolo in alto a sinistra (fermo), in coordinate
        // della finestra: la maniglia si sposta mentre il widget cresce.
        MouseArea {
            id: resize

            readonly property bool active: pressed
            property real startFactor: 1
            property real startSpan: 1

            anchors.fill: parent
            hoverEnabled: true
            preventStealing: true
            cursorShape: Qt.SizeFDiagCursor
            onPressed: {
                startFactor = root.factor;
                startSpan = Math.max(1, root.width + root.height);
                root.liveFactor = root.factor;
            }
            onPositionChanged: mouse => {
                if (!pressed)
                    return;
                const p = mapToItem(null, mouse.x, mouse.y);
                const span = p.x - root.x + p.y - root.y;
                root.liveFactor = root.nearestStep(startFactor * span / startSpan);
            }
            onReleased: {
                root.saveSize(root.liveFactor);
                root.liveFactor = -1;
                root.savePosition();
            }
            onCanceled: root.liveFactor = -1
        }
    }
}
