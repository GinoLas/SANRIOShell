// La finestra della barra: una per monitor (creata da shell.qml con Variants).
// È una "layer surface" Wayland ancorata in alto; trasparente, così si vedono solo le pill.
// exclusiveZone riserva lo spazio: le finestre di Hyprland non finiscono sotto la barra
// (un po' meno dell'altezza: vedi Theme.bar.exclusiveZone).
import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.common

PanelWindow {
    id: root

    // Fornito da Variants: lo schermo su cui sta questa barra.
    required property ShellScreen modelData

    screen: modelData
    anchors {
        top: true
        left: true
        right: true
    }
    implicitHeight: Theme.bar.height
    exclusiveZone: Theme.bar.exclusiveZone
    color: "transparent"
    WlrLayershell.namespace: "quickshell:bar"

    Bar {
        anchors.fill: parent
        screen: root.modelData
    }
}
