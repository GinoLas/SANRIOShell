// Pulsante di alimentazione "expressive": cerchio con l'icona che al passaggio si allarga in
// pillola col nome e diventa un quadrato arrotondato più pieno. Con `confirm` il primo clic lo
// fa diventare rosso ("Conferma?") per qualche secondo; il secondo esegue (come il menu sessione).
import QtQuick

Rectangle {
    id: root

    property string icon: ""
    property string label: ""
    property bool confirm: false
    property bool armed: false
    readonly property bool expanded: mouse.containsMouse || activeFocus || armed

    signal activated

    function press(): void {
        if (confirm && !armed) {
            armed = true;
            disarm.restart();
            return;
        }
        armed = false;
        activated();
    }

    implicitHeight: Theme.login.buttonSize
    implicitWidth: expanded ? content.implicitWidth + Theme.spacing.lg * 2 : implicitHeight
    radius: expanded ? Theme.spacing.lg : height / 2
    color: armed ? Theme.errorContainer : expanded ? Theme.primaryContainer : Qt.alpha(Theme.surfaceContainerHigh, Theme.login.glassOpacity)
    scale: mouse.pressed ? 0.92 : 1
    clip: true
    activeFocusOnTab: true

    Behavior on implicitWidth {
        SpatialAnim {
            speed: "fast"
        }
    }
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
    Behavior on color {
        ColorAnimation {
            duration: Theme.motion.effectsDefault
        }
    }

    Keys.onReturnPressed: press()
    Keys.onEnterPressed: press()
    Keys.onSpacePressed: press()
    Keys.onEscapePressed: event => {
        if (!armed) {
            event.accepted = false;
            return;
        }
        armed = false;
    }

    Timer {
        id: disarm

        interval: Theme.login.confirmMs
        onTriggered: root.armed = false
    }

    Row {
        id: content

        anchors.left: parent.left
        anchors.leftMargin: root.expanded ? Theme.spacing.lg : (root.height - glyph.width) / 2
        anchors.verticalCenter: parent.verticalCenter
        spacing: Theme.spacing.sm

        Icon {
            id: glyph

            anchors.verticalCenter: parent.verticalCenter
            icon: root.icon
            fill: root.expanded ? 1 : 0
            color: root.armed ? Theme.onErrorContainerColor : root.expanded ? Theme.onPrimaryContainerColor : Theme.onSurfaceColor
        }

        Text {
            anchors.verticalCenter: parent.verticalCenter
            text: root.armed ? "Conferma?" : root.label
            opacity: root.expanded ? 1 : 0
            color: glyph.color
            font.family: Theme.fontFamily
            font.pixelSize: Theme.font.labelLarge
            font.weight: Font.Medium

            Behavior on opacity {
                EffectAnim {}
            }
        }
    }

    MouseArea {
        id: mouse

        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.press()
    }
}
