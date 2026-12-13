// Lente al centro della barra (accanto alla musica): clic o SUPER+Spazio = si espande nel
// launcher. Rotellina: niente. È piccola a riposo: il launcher si usa soprattutto da tastiera.
import QtQuick
import Quickshell
import qs.common
import qs.components

ExpandingPill {
    id: root

    required property ShellScreen screen

    expanded: GlobalStates.isOpen("launcher", screen)
    anchorSide: "center"
    hoverable: true
    padding: Theme.spacing.sm
    panel: Component {
        LauncherPanel {}
    }
    onPillClicked: {
        GlobalStates.launcherText = "";
        GlobalStates.toggle("launcher", screen);
    }

    MaterialIcon {
        anchors.verticalCenter: parent.verticalCenter
        icon: "search"
        size: Theme.icon.medium
        color: Theme.onSurface
    }
}
