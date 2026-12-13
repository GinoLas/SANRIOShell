// Pagina "Prestazioni" dei quick settings: CPU (con storico dell'ultimo minuto), memoria, swap,
// temperatura e i processi che consumano di più, ordinabili per CPU o memoria.
// I dati si leggono solo mentre i quick settings sono aperti (vedi services/Performance.qml).
import QtQuick
import Quickshell
import qs.common
import qs.components
import qs.services

Column {
    id: root

    spacing: Theme.spacing.md

    Component.onCompleted: Performance.users++
    Component.onDestruction: Performance.users--

    PanelHeader {
        width: parent.width
        title: "Prestazioni"
        subtitle: `${Performance.cores} thread · aggiornato ogni ${Motion.performanceInterval / 1000} s`
        showBack: true
        onBackClicked: GlobalStates.open("quicksettings", GlobalStates.panelScreen)
        onClicked: GlobalStates.close()
    }

    Grid {
        width: parent.width
        columns: 2
        spacing: Theme.spacing.sm

        readonly property real cellWidth: (width - spacing) / 2

        PerformanceStat {
            width: parent.cellWidth
            icon: "speed"
            label: "Processore"
            value: `${Math.round(Performance.cpu * 100)}%`
            detail: Performance.temperature >= 0 ? `${Math.round(Performance.temperature)} °C` : ""
            fraction: Performance.cpu
        }

        PerformanceStat {
            width: parent.cellWidth
            icon: "memory_alt"
            label: "Memoria"
            value: Performance.formatBytes(Performance.memUsed)
            detail: Performance.swapUsed > 0 ? `di ${Performance.formatBytes(Performance.memTotal)} · swap ${Performance.formatBytes(Performance.swapUsed)}` : `di ${Performance.formatBytes(Performance.memTotal)}`
            fraction: Performance.memTotal > 0 ? Performance.memUsed / Performance.memTotal : 0
        }
    }

    CpuHistory {
        width: parent.width
    }

    Item {
        width: parent.width
        implicitHeight: sortButtons.implicitHeight

        SectionLabel {
            anchors.left: parent.left
            anchors.verticalCenter: parent.verticalCenter
            text: "Processi"
        }

        SegmentedButtons {
            id: sortButtons

            anchors.right: parent.right
            current: Performance.sortBy
            options: [
                {
                    value: "cpu",
                    label: "CPU"
                },
                {
                    value: "mem",
                    label: "Memoria"
                }
            ]
            onSelected: value => Performance.sortBy = value
        }
    }

    Column {
        width: parent.width

        Repeater {
            // Un elemento per PID (numeri: confrontati per valore), i dati arrivano da processMap.
            model: ScriptModel {
                values: Performance.processes.map(p => p.pid)
            }

            ProcessRow {
                required property int modelData

                width: parent.width
                process: Performance.processMap[modelData] ?? {
                    pid: modelData,
                    name: "",
                    cpu: 0,
                    mem: 0,
                    closable: false
                }
            }
        }
    }
}
