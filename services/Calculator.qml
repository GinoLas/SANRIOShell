pragma Singleton
// Calcolatrice del launcher (prefisso "="): passa l'espressione a `qalc` (libqalculate),
// che capisce anche unità e conversioni ("2 km in miglia", "15% di 80"). Aspetta una breve
// pausa nella scrittura prima di calcolare, per non lanciare un processo a ogni tasto.
import QtQuick
import Quickshell
import Quickshell.Io
import qs.common

Singleton {
    id: root

    property string expression: ""
    property string result: ""
    readonly property bool busy: process.running || debounce.running

    function evaluate(expr: string): void {
        expression = expr.trim();
        if (expression === "")
            result = "";
        else
            debounce.restart();
    }

    function copyResult(): void {
        if (result !== "")
            Quickshell.execDetached(["wl-copy", result]);
    }

    Timer {
        id: debounce

        interval: Motion.effectsDefaultDuration
        onTriggered: {
            process.running = false;
            process.command = ["qalc", "-t", root.expression];
            process.running = true;
        }
    }

    Process {
        id: process

        stdout: StdioCollector {
            onStreamFinished: root.result = text.trim()
        }
    }
}
