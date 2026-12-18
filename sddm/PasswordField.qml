// Campo password a pillola, come nel blocco schermo: sfondo tonale, bordo primary col focus
// (rosso dopo un errore), icona lucchetto (clessidra durante la verifica). Invio = accepted;
// Esc cancella. shake() lo fa "scuotere" dopo una password sbagliata.
import QtQuick

Rectangle {
    id: root

    property alias text: input.text
    property bool busy: false
    property bool error: false

    signal accepted

    function focusInput(): void {
        input.forceActiveFocus();
    }

    function shake(): void {
        shakeAnim.restart();
    }

    implicitWidth: Theme.login.fieldWidth
    implicitHeight: Theme.login.fieldHeight
    radius: height / 2
    color: Theme.surfaceContainerHighest
    border.width: input.activeFocus ? 2 : 0
    border.color: root.error ? Theme.error : Theme.primary
    opacity: root.busy ? 0.7 : 1

    transform: Translate {
        id: offset
    }

    Icon {
        id: leading

        anchors.left: parent.left
        anchors.leftMargin: Theme.spacing.lg
        anchors.verticalCenter: parent.verticalCenter
        icon: root.busy ? "hourglass_top" : "lock"
        color: input.activeFocus ? Theme.primary : Theme.onSurfaceVariantColor
    }

    TextInput {
        id: input

        anchors.fill: parent
        anchors.leftMargin: leading.width + Theme.spacing.lg * 2
        anchors.rightMargin: Theme.spacing.lg
        verticalAlignment: TextInput.AlignVCenter
        echoMode: TextInput.Password
        passwordCharacter: "●"
        readOnly: root.busy
        color: Theme.onSurfaceColor
        selectionColor: Theme.primary
        selectedTextColor: Theme.onPrimaryColor
        font.family: Theme.fontFamily
        font.pixelSize: Theme.font.bodyLarge
        clip: true
        focus: true
        Keys.onReturnPressed: root.accepted()
        Keys.onEnterPressed: root.accepted()
        Keys.onEscapePressed: input.text = ""

        Text {
            anchors.verticalCenter: parent.verticalCenter
            visible: input.text === ""
            text: root.busy ? "Accesso…" : "Password"
            color: Theme.onSurfaceVariantColor
            font.family: Theme.fontFamily
            font.pixelSize: Theme.font.bodyLarge
        }
    }

    SequentialAnimation {
        id: shakeAnim

        NumberAnimation {
            target: offset
            property: "x"
            to: -Theme.login.shake
            duration: Theme.motion.effectsFast / 2
        }
        NumberAnimation {
            target: offset
            property: "x"
            to: Theme.login.shake
            duration: Theme.motion.effectsFast
        }
        NumberAnimation {
            target: offset
            property: "x"
            to: -Theme.login.shake / 2
            duration: Theme.motion.effectsFast
        }
        SpatialAnim {
            target: offset
            property: "x"
            to: 0
            speed: "fast"
        }
    }
}
