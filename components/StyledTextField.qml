// Campo di testo M3 (variante "filled" semplificata): sfondo tonale, bordo primary quando
// ha il focus, testo segnaposto. `password` nasconde i caratteri; Invio emette `accepted`.
import QtQuick
import qs.common

Rectangle {
    id: root

    property alias text: input.text
    property string placeholder: ""
    property bool password: false
    property bool error: false

    signal accepted

    function focusInput(): void {
        input.forceActiveFocus();
    }

    implicitHeight: Theme.quickSettings.fieldHeight
    radius: Theme.shape.medium
    color: Theme.surfaceContainerHighest
    border.width: input.activeFocus ? 2 : 0
    border.color: root.error ? Theme.error : Theme.primary

    TextInput {
        id: input

        anchors.fill: parent
        anchors.leftMargin: Theme.spacing.lg
        anchors.rightMargin: Theme.spacing.lg
        verticalAlignment: TextInput.AlignVCenter
        echoMode: root.password ? TextInput.Password : TextInput.Normal
        color: Theme.onSurface
        selectionColor: Theme.primary
        selectedTextColor: Theme.onPrimary
        font.family: Theme.fontFamily
        font.pixelSize: Theme.font.bodyLarge
        clip: true
        onAccepted: root.accepted()
        Keys.onEscapePressed: event => {
            // Esc chiude il campo, non il pannello: lo gestisce chi contiene il campo.
            event.accepted = false;
        }

        StyledText {
            anchors.verticalCenter: parent.verticalCenter
            visible: input.text === ""
            text: root.placeholder
            color: Theme.onSurfaceVariant
            font.pixelSize: Theme.font.bodyLarge
        }
    }
}
