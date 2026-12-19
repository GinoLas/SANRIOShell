// Pill della barra che si trasforma nel proprio pannello (container transform, stile Android).
// Un'unica superficie: a riposo è una pill; con `expanded` cresce in larghezza e altezza
// fino alla misura del pannello, il raggio passa da "pillola" a extraLarge, il contenuto
// della pill sfuma via subito e quello del pannello compare a metà animazione.
// La larghezza fa parte del layout della barra: crescendo spinge via le pill vicine.
// Spiegazione completa: docs/componenti/espansione.md
import QtQuick
import QtQuick.Effects
import qs.common

Item {
    id: root

    property bool expanded: false
    // Il pannello da mostrare quando la pill è espansa.
    property Component panel: null
    // Sfondo facoltativo del pannello (es. una copertina): riempie la superficie VERA,
    // che durante il rimbalzo supera la misura del pannello. Messo nel pannello stesso
    // lascerebbe scoperto il colore della superficie nell'overshoot.
    property Component backdrop: null
    // Raggio attuale della superficie, per chi disegna lo sfondo.
    readonly property real surfaceRadius: bg.radius
    // Lato a cui resta "attaccato" il contenuto: "left" se la pill cresce verso destra,
    // "right" se cresce verso sinistra (gruppo di destra), "center" se cresce da entrambi i lati.
    property string anchorSide: "left"
    property real maxPanelHeight: 600
    property int padding: Theme.bar.pillPadding
    property alias spacing: collapsedRow.spacing
    // Il contenuto della pill a riposo (icone, testo…).
    default property alias content: collapsedRow.data
    // Colore della superficie (pill e pannello): di solito quello del tema, il meteo lo tinge.
    property color surfaceColor: Theme.surfaceContainer
    // Effetto hover/pressione sull'intera pill (es. l'orologio, cliccabile ovunque).
    property bool hoverable: false

    // La pill lascia la barra (es. il suo widget è sul desktop): si stringe e sfuma, poi sparisce.
    // Mai mentre il pannello è aperto.
    property bool tucked: false
    property real presence: tucked && !expanded ? 0 : 1

    Behavior on presence {
        SpatialAnim {
            speed: "fast"
        }
    }

    // Clic sulla pill a riposo, fuori dagli elementi che gestiscono il clic da soli.
    signal pillClicked

    // ── Misure ─────────────────────────────────────────────────────────
    readonly property real collapsedWidth: collapsedRow.implicitWidth + padding * 2
    readonly property real collapsedHeight: Theme.bar.pillHeight
    readonly property Item panelItem: panelLoader.item
    readonly property real expandedWidth: panelItem ? panelItem.implicitWidth + Theme.panel.padding * 2 : collapsedWidth
    readonly property real expandedHeight: panelItem ? Math.min(maxPanelHeight, panelItem.implicitHeight + Theme.panel.padding * 2) : collapsedHeight

    // 0 = pill, 1 = pannello. Animato con la molla: aprendo supera 1 e torna indietro,
    // chiudendo scende un po' sotto 0 e torna (la pill "rimbalza" restringendosi).
    property real progress: expanded ? 1 : 0
    readonly property real sizeProgress: Math.max(0, progress)
    // Sotto 0 il rimbalzo è proporzionale alla PILL, non al pannello: con −0.1 la pill
    // diventa il 10% più piccola (scalare sul pannello la schiaccerebbe del tutto).
    readonly property real undershoot: Math.min(0, progress)

    function lerp(a: real, b: real, t: real): real {
        return a + (b - a) * t;
    }

    Behavior on progress {
        SpatialAnim {
            // Preset dedicati e più elastici; chiudere è un po' più rapido.
            speed: root.expanded ? "panel" : "panelClose"
        }
    }

    implicitWidth: lerp(collapsedWidth, expandedWidth, sizeProgress) * (1 + undershoot) * Math.max(0, presence)
    implicitHeight: lerp(collapsedHeight, expandedHeight, sizeProgress) * (1 + undershoot)

    // Ombra leggera solo da aperto: separa il pannello dalle finestre sotto (M3: poca ombra).
    RectangularShadow {
        anchors.fill: bg
        radius: bg.radius
        blur: Theme.spacing.xl
        offset.y: Theme.spacing.xs
        color: Qt.rgba(Theme.shadow.r, Theme.shadow.g, Theme.shadow.b, 0.3 * Math.min(1, root.sizeProgress))
        visible: root.sizeProgress > 0.01
    }

    Rectangle {
        id: bg

        anchors.fill: parent
        opacity: Math.max(0, Math.min(1, root.presence))
        radius: root.lerp(root.collapsedHeight / 2, Theme.panel.radius, Math.min(1, root.sizeProgress))
        color: root.surfaceColor
        // Durante l'animazione il pannello è più grande della superficie: va ritagliato.
        clip: true

        Loader {
            anchors.fill: parent
            active: root.backdrop !== null && panelLoader.active
            sourceComponent: root.backdrop
            opacity: panelLoader.opacity
            visible: opacity > 0
        }

        StateLayer {
            hovered: root.hoverable && pillMouse.containsMouse && !root.expanded
            pressed: root.hoverable && pillMouse.pressed && !root.expanded
        }

        MouseArea {
            id: pillMouse

            anchors.fill: parent
            enabled: !root.expanded
            hoverEnabled: root.hoverable
            cursorShape: root.hoverable ? Qt.PointingHandCursor : Qt.ArrowCursor
            onClicked: root.pillClicked()
        }

        // Contenuto della pill: resta nella fascia alta, sul suo lato, e sfuma subito.
        Row {
            id: collapsedRow

            // Centrata nella fascia della pill (anche quando rimbalza più piccola).
            y: (Math.min(parent.height, root.collapsedHeight) - height) / 2
            x: root.anchorSide === "right" ? parent.width - width - root.padding : root.anchorSide === "center" ? (parent.width - width) / 2 : root.padding
            spacing: Theme.spacing.sm
            opacity: Math.max(0, 1 - root.progress * 3)
            visible: opacity > 0
        }

        // Contenuto del pannello: misura finale fissa (non si deforma), rivelato dal ritaglio
        // mentre la superficie cresce; compare in dissolvenza dalla metà dell'animazione.
        Loader {
            id: panelLoader

            active: root.expanded || root.progress > 0.001
            sourceComponent: root.panel
            y: Theme.panel.padding
            x: root.anchorSide === "right" ? parent.width - width - Theme.panel.padding : root.anchorSide === "center" ? (parent.width - width) / 2 : Theme.panel.padding
            width: root.expandedWidth - Theme.panel.padding * 2
            height: root.expandedHeight - Theme.panel.padding * 2
            opacity: Math.max(0, Math.min(1, (root.progress - 0.35) / 0.5))
            visible: opacity > 0
            // Il focus da tastiera va al pannello appena si apre (frecce, Esc…).
            onLoaded: if (root.expanded)
                item.forceActiveFocus()
        }
    }
}
