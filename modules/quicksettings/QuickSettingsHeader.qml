// Intestazione dei quick settings: foto profilo e nome dell'utente, stato della batteria,
// pulsante del menu sessione. Clic sulla parte vuota = chiudi (come ogni intestazione).
import QtQuick
import Quickshell.Services.UPower
import qs.common
import qs.components
import qs.services

Item {
    id: root

    readonly property string batteryText: {
        if (!Battery.available)
            return "";
        let s = `Batteria ${Math.round(Battery.percentage * 100)}%`;
        if (Battery.full)
            return s + " · carica";
        // "In attesa" = collegato ma fermo (es. limite di carica all'80% raggiunto).
        if (Battery.device?.state === UPowerDeviceState.PendingCharge)
            return s + " · collegato, non in carica";
        if (Battery.charging)
            return s + (Battery.timeToFull > 0 ? ` · piena tra ${Battery.formatDuration(Battery.timeToFull)}` : " · in carica");
        if (Battery.timeToEmpty > 0)
            return s + ` · ${Battery.formatDuration(Battery.timeToEmpty)} rimanenti`;
        return s;
    }

    implicitHeight: avatar.height

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: GlobalStates.close()
    }

    // Clic sulla foto = pagina "Foto profilo". Al passaggio del mouse compare una matita.
    UserAvatar {
        id: avatar

        anchors.left: parent.left
        anchors.verticalCenter: parent.verticalCenter
        scale: avatarMouse.pressed ? Theme.pressedScale : 1

        Behavior on scale {
            SpatialAnim {
                speed: "fast"
            }
        }

        overlayOpacity: avatarMouse.containsMouse ? Theme.opacity.scrim : 0
        overlayIcon: "edit"

        Behavior on overlayOpacity {
            EffectAnim {}
        }

        MouseArea {
            id: avatarMouse

            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: GlobalStates.open("account", GlobalStates.panelScreen)
        }
    }

    Column {
        anchors.left: avatar.right
        anchors.leftMargin: Theme.spacing.md
        anchors.right: settings.left
        anchors.rightMargin: Theme.spacing.sm
        anchors.verticalCenter: parent.verticalCenter

        StyledText {
            width: parent.width
            text: User.displayName
            elide: Text.ElideRight
            font.family: Theme.titleFontFamily
            font.pixelSize: Theme.font.titleLarge
            font.weight: Theme.weight.bold
        }

        Row {
            visible: root.batteryText !== ""
            spacing: Theme.spacing.xs

            MaterialIcon {
                anchors.verticalCenter: parent.verticalCenter
                icon: Battery.icon
                fill: 1
                size: Theme.icon.small
                color: Battery.low ? Theme.error : Theme.onSurfaceVariant
            }

            StyledText {
                anchors.verticalCenter: parent.verticalCenter
                text: root.batteryText
                color: Battery.low ? Theme.error : Theme.onSurfaceVariant
                font.pixelSize: Theme.font.bodyMedium
            }
        }
    }

    // Menu della shell (impostazioni).
    IconButton {
        id: settings

        anchors.right: power.left
        anchors.verticalCenter: parent.verticalCenter
        icon: "settings"
        onClicked: GlobalStates.openSettings("")
    }

    // Menu sessione (blocca, sospendi, spegni…): chiude i quick settings e apre il menu.
    IconButton {
        id: power

        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter
        icon: "power_settings_new"
        onClicked: GlobalStates.toggleSessionMenu()
    }
}
