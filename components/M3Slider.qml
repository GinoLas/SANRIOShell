// Slider Material 3 Expressive: traccia alta con icona dentro, maniglia verticale sottile
// separata da uno spazio, angoli grandi all'esterno e piccoli vicino alla maniglia.
// Valore 0–1. Si trascina, si clicca o si usa la rotellina; emette `moved(value)` e chi lo
// usa aggiorna il dato vero (es. Audio.setVolume). I cambi esterni sono animati.
import QtQuick
import qs.common

Item {
    id: root

    property real value: 0
    property string icon: ""
    property real step: 0.05
    property color activeColor: Theme.primary
    property color inactiveColor: Theme.secondaryContainer
    property color activeContentColor: Theme.onPrimary
    property color inactiveContentColor: Theme.onSecondaryContainer

    signal moved(real value)

    readonly property bool pressed: mouse.pressed
    // Valore disegnato: segue `value`, animato tranne mentre trascini (deve stare sotto il dito).
    property real visualValue: value
    readonly property real usable: width - Theme.slider.handleWidth - Theme.slider.handleGap * 2
    readonly property real handleX: Theme.slider.handleGap + usable * Math.max(0, Math.min(1, visualValue))

    implicitWidth: 240
    implicitHeight: Theme.slider.trackHeight + Theme.spacing.sm

    Behavior on visualValue {
        enabled: !mouse.pressed

        SpatialAnim {
            speed: "fast"
        }
    }

    function valueAt(x: real): real {
        return Math.max(0, Math.min(1, (x - Theme.slider.handleGap - Theme.slider.handleWidth / 2) / usable));
    }

    // Parte attiva (sinistra).
    Rectangle {
        id: activeTrack

        anchors.verticalCenter: parent.verticalCenter
        x: 0
        width: Math.max(0, root.handleX - Theme.slider.handleGap)
        height: Theme.slider.trackHeight
        color: root.activeColor
        topLeftRadius: Theme.slider.trackRadius
        bottomLeftRadius: Theme.slider.trackRadius
        topRightRadius: Theme.slider.innerRadius
        bottomRightRadius: Theme.slider.innerRadius
    }

    // Parte inattiva (destra).
    Rectangle {
        anchors.verticalCenter: parent.verticalCenter
        x: root.handleX + Theme.slider.handleWidth + Theme.slider.handleGap
        width: Math.max(0, root.width - x)
        height: Theme.slider.trackHeight
        color: root.inactiveColor
        topRightRadius: Theme.slider.trackRadius
        bottomRightRadius: Theme.slider.trackRadius
        topLeftRadius: Theme.slider.innerRadius
        bottomLeftRadius: Theme.slider.innerRadius
    }

    // Maniglia: si assottiglia quando la tieni premuta (feedback M3).
    Rectangle {
        x: root.handleX + (Theme.slider.handleWidth - width) / 2
        anchors.verticalCenter: parent.verticalCenter
        width: mouse.pressed ? Theme.slider.handlePressedWidth : Theme.slider.handleWidth
        height: root.height
        radius: width / 2
        color: root.activeColor

        Behavior on width {
            SpatialAnim {
                speed: "fast"
            }
        }
    }

    // Icona dentro la traccia: sulla parte attiva se c'è spazio, altrimenti su quella inattiva.
    MaterialIcon {
        readonly property bool onActive: activeTrack.width > width + Theme.spacing.md * 2

        anchors.verticalCenter: parent.verticalCenter
        x: onActive ? Theme.spacing.md : root.handleX + Theme.slider.handleWidth + Theme.slider.handleGap + Theme.spacing.sm
        visible: root.icon !== ""
        icon: root.icon
        fill: 1
        size: Theme.icon.medium
        color: onActive ? root.activeContentColor : root.inactiveContentColor
    }

    MouseArea {
        id: mouse

        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        preventStealing: true
        onPressed: event => {
            root.visualValue = root.valueAt(event.x);
            root.moved(root.visualValue);
        }
        onPositionChanged: event => {
            if (pressed) {
                root.visualValue = root.valueAt(event.x);
                root.moved(root.visualValue);
            }
        }
        // Rilasciando si torna a seguire il valore vero (che ora coincide).
        onReleased: root.visualValue = Qt.binding(() => root.value)
    }

    property real _acc: 0

    WheelHandler {
        acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
        onWheel: event => {
            root._acc += event.angleDelta.y;
            const steps = Math.trunc(root._acc / 120);
            if (steps !== 0) {
                root._acc -= steps * 120;
                root.moved(Math.max(0, Math.min(1, root.value + steps * root.step)));
            }
        }
    }
}
