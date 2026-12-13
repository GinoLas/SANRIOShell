// Contenuto della barra: tre gruppi di pill (sinistra, centro, destra).
// È un semplice Item, separato dalla finestra (BarWindow), così in Fase 3 potrà essere
// spostato dentro la finestra più grande che ospita anche i pannelli espandibili.
import QtQuick
import Quickshell
import qs.common

Item {
    id: root

    required property ShellScreen screen

    Row {
        anchors.left: parent.left
        anchors.leftMargin: Theme.bar.sideMargin
        anchors.verticalCenter: parent.verticalCenter
        spacing: Theme.bar.gap

        CharacterButton {}

        WorkspacesPill {
            screen: root.screen
        }
    }

    // Centro: qui arriverà la pill della musica (Fase 4).
    Item {
        id: center

        anchors.centerIn: parent
    }

    Row {
        anchors.right: parent.right
        anchors.rightMargin: Theme.bar.sideMargin
        anchors.verticalCenter: parent.verticalCenter
        spacing: Theme.bar.gap

        TrayPill {
            anchors.verticalCenter: parent.verticalCenter
        }

        StatusPill {
            anchors.verticalCenter: parent.verticalCenter
        }

        ClockPill {
            anchors.verticalCenter: parent.verticalCenter
        }
    }
}
