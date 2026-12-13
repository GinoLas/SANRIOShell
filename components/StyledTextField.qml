// Campo di testo M3 (variante "filled" semplificata): sfondo tonale, bordo primary quando
// ha il focus, testo segnaposto, icona facoltativa a sinistra. `password` nasconde i caratteri.
// Invio emette `accepted(modifiers)`. Con `navigation` i tasti di spostamento (↑ ↓ Tab, e ← →
// se `horizontalNavigation`) non muovono il cursore ma escono come `navigate(key, modifiers)`:
// così un elenco sotto il campo si comanda da tastiera mentre si scrive (launcher).
import QtQuick
import qs.common

Rectangle {
    id: root

    property alias text: input.text
    property string placeholder: ""
    property string icon: ""
    property bool password: false
    property bool error: false
    property bool navigation: false
    property bool horizontalNavigation: false
    property int fontSize: Theme.font.bodyLarge

    signal accepted(int modifiers)
    signal navigate(int key, int modifiers)

    function focusInput(): void {
        input.forceActiveFocus();
    }

    function selectAll(): void {
        input.selectAll();
    }

    implicitHeight: Theme.quickSettings.fieldHeight
    radius: Theme.shape.medium
    color: Theme.surfaceContainerHighest
    border.width: input.activeFocus ? 2 : 0
    border.color: root.error ? Theme.error : Theme.primary

    MaterialIcon {
        id: leading

        visible: root.icon !== ""
        anchors.left: parent.left
        anchors.leftMargin: Theme.spacing.lg
        anchors.verticalCenter: parent.verticalCenter
        icon: root.icon
        size: Theme.icon.medium
        color: input.activeFocus ? Theme.primary : Theme.onSurfaceVariant
    }

    TextInput {
        id: input

        anchors.fill: parent
        anchors.leftMargin: leading.visible ? leading.width + Theme.spacing.lg * 2 : Theme.spacing.lg
        anchors.rightMargin: Theme.spacing.lg
        verticalAlignment: TextInput.AlignVCenter
        echoMode: root.password ? TextInput.Password : TextInput.Normal
        color: Theme.onSurface
        selectionColor: Theme.primary
        selectedTextColor: Theme.onPrimary
        font.family: Theme.fontFamily
        font.pixelSize: root.fontSize
        clip: true
        Keys.onReturnPressed: event => root.accepted(event.modifiers)
        Keys.onEnterPressed: event => root.accepted(event.modifiers)
        Keys.onPressed: event => {
            if (!root.navigation)
                return;
            const vertical = [Qt.Key_Up, Qt.Key_Down, Qt.Key_Tab, Qt.Key_Backtab, Qt.Key_PageUp, Qt.Key_PageDown];
            const horizontal = [Qt.Key_Left, Qt.Key_Right];
            const shiftDelete = event.key === Qt.Key_Delete && (event.modifiers & Qt.ShiftModifier);
            if (vertical.includes(event.key) || (root.horizontalNavigation && horizontal.includes(event.key)) || shiftDelete) {
                root.navigate(event.key, event.modifiers);
                event.accepted = true;
            }
        }
        // Esc non viene gestito qui: risale fino alla barra, che chiude il pannello.

        StyledText {
            anchors.verticalCenter: parent.verticalCenter
            visible: input.text === ""
            text: root.placeholder
            color: Theme.onSurfaceVariant
            font.pixelSize: root.fontSize
        }
    }
}
