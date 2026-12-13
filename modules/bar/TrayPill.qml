// System tray: le icone delle app in background (Discord, Steam, …) via StatusNotifierItem.
// Nascosta se non ci sono app. Un solo menu (TrayMenu) condiviso da tutte le icone.
import QtQuick
import Quickshell.Services.SystemTray
import qs.common
import qs.components

Pill {
    id: root

    visible: SystemTray.items.values.length > 0
    padding: Theme.spacing.xs
    spacing: 0

    Repeater {
        model: SystemTray.items

        TrayItem {
            anchors.verticalCenter: parent.verticalCenter
            onMenuRequested: (item, anchor) => menu.openFor(item, anchor)
        }
    }

    TrayMenu {
        id: menu
    }
}
