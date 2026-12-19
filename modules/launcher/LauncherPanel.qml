// Launcher: campo di ricerca e risultati sotto. Il primo carattere sceglie la modalità:
// nessuno = app, "=" calcolatrice, ":" emoji, ";" cronologia appunti, "@" screenshot. Tutto da tastiera:
// ↑ ↓ (e ← → per le emoji) scelgono, Invio conferma, Esc chiude. Ogni vista di risultati
// espone `move(dx, dy)`, `activate()` e `remove()` (Maiusc+Canc), chiamate da qui.
import QtQuick
import qs.common
import qs.components

Item {
    id: root

    readonly property string text: field.text
    readonly property string mode: text.startsWith("=") ? "calc" : text.startsWith(":") ? "emoji" : text.startsWith(";") ? "clipboard" : text.startsWith("@") ? "shots" : "apps"
    readonly property string query: mode === "apps" ? text : text.slice(1)

    implicitWidth: Theme.launcher.width
    implicitHeight: column.implicitHeight

    Behavior on implicitHeight {
        SpatialAnim {
            speed: "fast"
        }
    }

    // Il pannello riceve il focus all'apertura: lo passiamo al campo.
    onActiveFocusChanged: if (activeFocus)
        field.focusInput()

    // Testo iniziale (es. ";" da SUPER+SHIFT+V), anche se il launcher è già aperto.
    Connections {
        target: GlobalStates
        function onLauncherTextChanged(): void {
            field.text = GlobalStates.launcherText;
        }
    }
    Component.onCompleted: field.text = GlobalStates.launcherText

    Column {
        id: column

        width: parent.width
        spacing: Theme.spacing.md

        StyledTextField {
            id: field

            width: parent.width
            implicitHeight: Theme.launcher.fieldHeight
            radius: height / 2
            icon: ({
                    apps: "search",
                    calc: "calculate",
                    emoji: "mood",
                    clipboard: "content_paste",
                    shots: "photo_library"
                })[root.mode]
            placeholder: "Cerca un'app…"
            fontSize: Theme.font.titleMedium
            navigation: true
            horizontalNavigation: root.mode === "emoji" || root.mode === "shots"
            onNavigate: (key, modifiers) => {
                const view = results.item;
                if (!view)
                    return;
                if (key === Qt.Key_Delete)
                    view.remove();
                else if (key === Qt.Key_Up || key === Qt.Key_Backtab)
                    view.move(key === Qt.Key_Backtab ? -1 : 0, key === Qt.Key_Up ? -1 : 0);
                else if (key === Qt.Key_Down || key === Qt.Key_Tab)
                    view.move(key === Qt.Key_Tab ? 1 : 0, key === Qt.Key_Down ? 1 : 0);
                else if (key === Qt.Key_PageUp || key === Qt.Key_PageDown)
                    view.move(0, (key === Qt.Key_PageUp ? -1 : 1) * Theme.launcher.visibleRows);
                else if (key === Qt.Key_Left || key === Qt.Key_Right)
                    view.move(key === Qt.Key_Left ? -1 : 1, 0);
            }
            // I modificatori servono agli screenshot (Ctrl+Invio = apri); le altre viste li ignorano.
            onAccepted: modifiers => results.item?.activate(modifiers)
        }

        // Promemoria dei prefissi, solo a campo vuoto.
        Row {
            visible: root.text === ""
            spacing: Theme.spacing.sm
            leftPadding: Theme.spacing.sm

            Repeater {
                model: [
                    {
                        prefix: "=",
                        label: "calcola",
                        icon: "calculate"
                    },
                    {
                        prefix: ":",
                        label: "emoji",
                        icon: "mood"
                    },
                    {
                        prefix: ";",
                        label: "appunti",
                        icon: "content_paste"
                    },
                    {
                        prefix: "@",
                        label: "screenshot",
                        icon: "photo_library"
                    }
                ]

                Rectangle {
                    required property var modelData

                    implicitWidth: chip.implicitWidth + Theme.spacing.md * 2
                    implicitHeight: Theme.iconButtonSize - Theme.spacing.sm
                    radius: Theme.shape.small
                    color: "transparent"
                    border.width: 1
                    border.color: Theme.outlineVariant

                    StateLayer {
                        hovered: chipMouse.containsMouse
                        pressed: chipMouse.pressed
                    }

                    Row {
                        id: chip

                        anchors.centerIn: parent
                        spacing: Theme.spacing.xs

                        StyledText {
                            anchors.verticalCenter: parent.verticalCenter
                            text: modelData.prefix
                            color: Theme.primary
                            font.family: "monospace"
                            font.weight: Theme.weight.bold
                        }

                        StyledText {
                            anchors.verticalCenter: parent.verticalCenter
                            text: modelData.label
                            color: Theme.onSurfaceVariant
                            font.pixelSize: Theme.font.labelLarge
                        }
                    }

                    MouseArea {
                        id: chipMouse

                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            field.text = modelData.prefix;
                            field.focusInput();
                        }
                    }
                }
            }
        }

        Loader {
            id: results

            width: parent.width
            sourceComponent: ({
                    apps: appResults,
                    calc: calcResult,
                    emoji: emojiResults,
                    clipboard: clipboardResults,
                    shots: screenshotResults
                })[root.mode]
        }
    }

    Component {
        id: appResults

        AppResults {
            query: root.query
        }
    }

    Component {
        id: calcResult

        CalcResult {
            query: root.query
        }
    }

    Component {
        id: emojiResults

        EmojiResults {
            query: root.query
        }
    }

    Component {
        id: clipboardResults

        ClipboardResults {
            query: root.query
        }
    }

    Component {
        id: screenshotResults

        ScreenshotResults {
            query: root.query
        }
    }
}
