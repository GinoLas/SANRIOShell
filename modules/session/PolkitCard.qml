// Scheda della richiesta di polkit: icona, cosa viene chiesto (testo di polkit), utente,
// campo password, errore e pulsanti. Invio = conferma, Esc = annulla. Una password sbagliata
// fa scuotere il campo, che si svuota per riprovare.
import QtQuick
import qs.common
import qs.components
import qs.services

Rectangle {
    id: root

    readonly property var flow: PolkitService.flow
    // polkit chiede "Password: ": nel campo basta "Password".
    readonly property string prompt: (flow?.inputPrompt ?? "").replace(/:\s*$/, "").trim() || "Password"
    readonly property string errorText: {
        if (flow?.supplementaryIsError && flow.supplementaryMessage)
            return flow.supplementaryMessage;
        return PolkitService.failures > 0 ? "Password errata, riprova" : "";
    }

    function focusField(): void {
        field.focusInput();
    }

    implicitWidth: Theme.polkit.width
    implicitHeight: content.implicitHeight + Theme.spacing.xl * 2
    radius: Theme.shape.extraLarge
    color: Theme.surfaceContainer

    // I clic sulla scheda non devono arrivare al velo dietro (che annulla).
    MouseArea {
        anchors.fill: parent
    }

    Column {
        id: content

        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.margins: Theme.spacing.xl
        spacing: Theme.spacing.lg

        MaterialShape {
            anchors.horizontalCenter: parent.horizontalCenter
            width: Theme.polkit.iconSize
            height: width
            shape: "cookie9"
            color: Theme.primaryContainer

            MaterialIcon {
                anchors.centerIn: parent
                icon: "admin_panel_settings"
                fill: 1
                size: Theme.icon.large
                color: Theme.onPrimaryContainer
            }
        }

        Column {
            width: parent.width
            spacing: Theme.spacing.xs

            StyledText {
                width: parent.width
                horizontalAlignment: Text.AlignHCenter
                text: "Autenticazione richiesta"
                font.family: Theme.titleFontFamily
                font.pixelSize: Theme.font.headlineSmall
                font.weight: Theme.weight.bold
            }

            StyledText {
                width: parent.width
                horizontalAlignment: Text.AlignHCenter
                wrapMode: Text.Wrap
                text: root.flow?.message ?? ""
                color: Theme.onSurfaceVariant
                font.pixelSize: Theme.font.bodyMedium
            }
        }

        // Chi deve autenticarsi: l'utente della sessione (amministratore tramite il gruppo wheel).
        Row {
            anchors.horizontalCenter: parent.horizontalCenter
            spacing: Theme.spacing.sm

            UserAvatar {
                anchors.verticalCenter: parent.verticalCenter
                size: Theme.quickSettings.tileIconSize
            }

            StyledText {
                anchors.verticalCenter: parent.verticalCenter
                text: User.displayName
                font.pixelSize: Theme.font.titleSmall
                font.weight: Theme.weight.bold
            }
        }

        Column {
            width: parent.width
            spacing: Theme.spacing.xs

            StyledTextField {
                id: field

                width: parent.width
                height: Theme.polkit.fieldHeight
                radius: height / 2
                icon: PolkitService.busy ? "hourglass_top" : "key"
                placeholder: PolkitService.busy ? "Verifica…" : root.prompt
                password: !(root.flow?.responseVisible ?? false)
                error: root.errorText !== ""
                enabled: !PolkitService.busy
                opacity: enabled ? 1 : Theme.opacity.secondary
                onAccepted: PolkitService.submit(text)
                Keys.onEscapePressed: PolkitService.cancel()
                onEnabledChanged: if (enabled)
                    focusInput()

                transform: Translate {
                    id: shakeOffset
                }
            }

            StyledText {
                width: parent.width
                visible: root.errorText !== ""
                horizontalAlignment: Text.AlignHCenter
                text: root.errorText
                color: Theme.error
                font.pixelSize: Theme.font.labelMedium
            }
        }

        Row {
            anchors.right: parent.right
            spacing: Theme.spacing.sm

            TextButton {
                text: "Annulla"
                tonal: true
                onClicked: PolkitService.cancel()
            }

            TextButton {
                text: "Autentica"
                icon: "lock_open"
                enabledButton: field.text !== "" && !PolkitService.busy
                onClicked: PolkitService.submit(field.text)
            }
        }
    }

    Shake {
        id: shake

        target: shakeOffset
    }

    Connections {
        target: PolkitService

        function onFailuresChanged(): void {
            if (PolkitService.failures > 0) {
                field.text = "";
                shake.restart();
            }
        }
    }
}
