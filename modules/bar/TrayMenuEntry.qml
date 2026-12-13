// Una voce del menu della tray: separatore, voce normale, casella/radio, sottomenu,
// oppure la voce speciale "Indietro" (backEntry) per tornare al menu precedente.
import QtQuick
import Quickshell
import Quickshell.Widgets
import qs.common
import qs.components

Item {
    id: root

    property QsMenuEntry entry: null
    property bool backEntry: false
    readonly property bool separator: entry?.isSeparator ?? false
    readonly property bool enabledEntry: backEntry || (entry?.enabled ?? false)

    signal activated

    implicitWidth: separator ? 0 : row.implicitWidth + Theme.spacing.md * 2
    implicitHeight: separator ? Theme.spacing.sm + 1 : Theme.menu.itemHeight

    // Separatore: una linea sottile.
    Rectangle {
        visible: root.separator
        anchors.centerIn: parent
        width: parent.width - Theme.spacing.md * 2
        height: 1
        color: Theme.outlineVariant
    }

    Rectangle {
        visible: !root.separator
        anchors.fill: parent
        radius: mouse.pressed ? Theme.shape.small : Theme.shape.medium
        color: "transparent"

        Behavior on radius {
            SpatialAnim {
                speed: "fast"
            }
        }

        StateLayer {
            hovered: mouse.containsMouse && root.enabledEntry
            pressed: mouse.pressed && root.enabledEntry
        }
    }

    Row {
        id: row

        visible: !root.separator
        anchors.left: parent.left
        anchors.leftMargin: Theme.spacing.md
        anchors.verticalCenter: parent.verticalCenter
        spacing: Theme.spacing.md
        opacity: root.enabledEntry ? 1 : Theme.opacity.disabled

        // Casella o radio: icona piena se selezionata.
        MaterialIcon {
            readonly property bool checkable: (root.entry?.buttonType ?? QsMenuButtonType.None) !== QsMenuButtonType.None
            readonly property bool radio: root.entry?.buttonType === QsMenuButtonType.RadioButton
            readonly property bool checked: root.entry?.checkState === Qt.Checked

            visible: checkable || root.backEntry
            anchors.verticalCenter: parent.verticalCenter
            icon: root.backEntry ? "arrow_back" : radio ? (checked ? "radio_button_checked" : "radio_button_unchecked") : (checked ? "check_box" : "check_box_outline_blank")
            color: checked ? Theme.primary : Theme.onSurfaceVariant
            fill: checked ? 1 : 0
            size: Theme.icon.small
        }

        IconImage {
            visible: !root.backEntry && (root.entry?.icon ?? "") !== ""
            anchors.verticalCenter: parent.verticalCenter
            implicitSize: Theme.icon.small
            source: root.entry?.icon ?? ""
        }

        StyledText {
            anchors.verticalCenter: parent.verticalCenter
            text: root.backEntry ? "Indietro" : (root.entry?.text ?? "").replace(/_(?!_)/g, "")
            font.pixelSize: Theme.font.labelLarge
            font.weight: Theme.weight.medium
        }

        // Spazio per la freccia del sottomenu.
        Item {
            visible: root.entry?.hasChildren ?? false
            width: Theme.icon.small
            height: 1
        }
    }

    MaterialIcon {
        visible: root.entry?.hasChildren ?? false
        anchors.right: parent.right
        anchors.rightMargin: Theme.spacing.sm
        anchors.verticalCenter: parent.verticalCenter
        icon: "chevron_right"
        size: Theme.icon.small
        color: Theme.onSurfaceVariant
    }

    MouseArea {
        id: mouse

        anchors.fill: parent
        enabled: !root.separator && root.enabledEntry
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.activated()
    }
}
