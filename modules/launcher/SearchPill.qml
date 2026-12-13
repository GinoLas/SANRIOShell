// Lente al centro della barra (accanto alla musica): clic o SUPER+Spazio = si espande nel
// launcher. Rotellina: niente. È piccola a riposo: il launcher si usa soprattutto da tastiera.
// Come la pill della musica, svanisce mentre è aperto un pannello laterale (che arriva al centro).
import QtQuick
import Quickshell
import qs.common
import qs.components

ExpandingPill {
    id: root

    required property ShellScreen screen

    // Launcher e musica partono dal centro: con loro la lente resta (la musica la spinge solo di lato).
    readonly property bool yielding: GlobalStates.openPanel !== "" && GlobalStates.panelScreen === screen && !["launcher", "media"].includes(GlobalStates.openPanel)

    opacity: yielding ? 0 : 1
    enabled: !yielding

    Behavior on opacity {
        EffectAnim {}
    }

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
