// Menu della shell (SUPER+,): finestra delle impostazioni, flottante e centrata (regola in
// ~/.config/hypr/shell.lua). A sinistra le sezioni, a destra la sezione scelta che scorre.
// Tutto è salvato in config/settings.json e applicato subito. Esc chiude; ↑ ↓ (o Ctrl+PagSu/PagGiù,
// Ctrl+Tab) cambiano sezione.
import QtQuick
import Quickshell
import qs.common
import qs.components

FloatingWindow {
    id: root

    readonly property var sections: [
        {
            id: "account",
            label: "Account",
            icon: "account_circle"
        },
        {
            id: "appearance",
            label: "Aspetto",
            icon: "palette"
        },
        {
            id: "character",
            label: "Personaggio",
            icon: "favorite"
        },
        {
            id: "bar",
            label: "Barra",
            icon: "toolbar"
        },
        {
            id: "desktop",
            label: "Desktop",
            icon: "widgets"
        },
        {
            id: "notifications",
            label: "Notifiche",
            icon: "notifications"
        },
        {
            id: "motion",
            label: "Animazioni",
            icon: "animation"
        },
        {
            id: "info",
            label: "Info",
            icon: "info"
        }
    ]
    readonly property int sectionIndex: Math.max(0, sections.findIndex(s => s.id === GlobalStates.settingsSection))

    function step(delta: int): void {
        const i = (sectionIndex + delta + sections.length) % sections.length;
        GlobalStates.settingsSection = sections[i].id;
    }

    visible: GlobalStates.settingsOpen
    title: "Impostazioni della shell"
    implicitWidth: Theme.settings.width
    implicitHeight: Theme.settings.height
    color: Theme.surface

    // Chiusa dal compositor (es. tasto per chiudere la finestra): aggiorna lo stato.
    onVisibleChanged: if (!visible)
        GlobalStates.settingsOpen = false

    Item {
        anchors.fill: parent
        focus: true
        Keys.onPressed: event => {
            const ctrl = event.modifiers & Qt.ControlModifier;
            if (event.key === Qt.Key_Escape)
                GlobalStates.settingsOpen = false;
            else if (event.key === Qt.Key_Down || (ctrl && (event.key === Qt.Key_PageDown || event.key === Qt.Key_Tab)))
                root.step(1);
            else if (event.key === Qt.Key_Up || (ctrl && (event.key === Qt.Key_PageUp || event.key === Qt.Key_Backtab)))
                root.step(-1);
            else
                return;
            event.accepted = true;
        }

        SettingsNav {
            id: nav

            anchors.left: parent.left
            anchors.top: parent.top
            anchors.bottom: parent.bottom
            width: Theme.settings.navWidth
            sections: root.sections
        }

        Flickable {
            id: page

            anchors.left: nav.right
            anchors.right: parent.right
            anchors.top: parent.top
            anchors.bottom: parent.bottom
            contentHeight: loader.height + Theme.spacing.xxl * 2
            clip: true
            boundsBehavior: Flickable.StopAtBounds

            Loader {
                id: loader

                // Contenuto centrato, largo al massimo contentMaxWidth.
                x: Math.max(Theme.spacing.xl, (page.width - width) / 2)
                y: Theme.spacing.xxl
                width: Math.min(Theme.settings.contentMaxWidth, page.width - Theme.spacing.xl * 2)
                source: `${GlobalStates.settingsSection.charAt(0).toUpperCase()}${GlobalStates.settingsSection.slice(1)}Section.qml`
                // Cambio sezione: si riparte dall'alto con una piccola entrata.
                onLoaded: {
                    page.contentY = 0;
                    entrance.restart();
                }
            }

            ParallelAnimation {
                id: entrance

                EffectAnim {
                    target: loader
                    property: "opacity"
                    from: 0
                    to: 1
                }
                SpatialAnim {
                    target: loader
                    property: "y"
                    from: Theme.spacing.xxl * 2
                    to: Theme.spacing.xxl
                }
            }
        }
    }
}
