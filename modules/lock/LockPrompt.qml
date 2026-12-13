// Foto profilo grande, nome e campo password del blocco schermo. Invio = verifica (PAM);
// durante la verifica il campo è disattivato; una password sbagliata fa "scuotere" il campo
// e compare il messaggio d'errore. Esc cancella quanto scritto.
import QtQuick
import qs.common
import qs.components
import qs.services

Column {
    id: root

    spacing: Theme.spacing.lg

    UserAvatar {
        anchors.horizontalCenter: parent.horizontalCenter
        size: Theme.lock.avatarSize
    }

    StyledText {
        anchors.horizontalCenter: parent.horizontalCenter
        text: User.displayName
        color: Theme.media.onImage
        font.family: Theme.titleFontFamily
        font.pixelSize: Theme.font.headlineSmall
        font.weight: Theme.weight.bold
    }

    Item {
        anchors.horizontalCenter: parent.horizontalCenter
        width: Theme.lock.fieldWidth
        height: Theme.lock.fieldHeight

        StyledTextField {
            id: field

            width: parent.width
            height: parent.height
            radius: height / 2
            icon: LockService.busy ? "hourglass_top" : "lock"
            placeholder: LockService.busy ? "Verifica…" : "Password"
            password: true
            error: LockService.errorText !== ""
            enabled: !LockService.busy && !LockService.unlocking
            opacity: enabled ? 1 : 0.7
            text: LockService.password
            onTextChanged: {
                if (text !== LockService.password)
                    LockService.password = text;
                if (text !== "")
                    LockService.errorText = "";
            }
            onAccepted: LockService.submit()
            Keys.onEscapePressed: LockService.password = ""
            Component.onCompleted: focusInput()
            // Riattivato dopo la verifica: il focus torna qui.
            onEnabledChanged: if (enabled)
                focusInput()

            transform: Translate {
                id: shakeOffset
            }
        }

        SequentialAnimation {
            id: shake

            NumberAnimation {
                target: shakeOffset
                property: "x"
                to: -Theme.lock.shake
                duration: Motion.effectsFastDuration / 2
            }
            NumberAnimation {
                target: shakeOffset
                property: "x"
                to: Theme.lock.shake
                duration: Motion.effectsFastDuration
            }
            NumberAnimation {
                target: shakeOffset
                property: "x"
                to: -Theme.lock.shake / 2
                duration: Motion.effectsFastDuration
            }
            SpatialAnim {
                target: shakeOffset
                property: "x"
                to: 0
                speed: "fast"
            }
        }

        Connections {
            target: LockService
            function onFailuresChanged(): void {
                if (LockService.failures > 0)
                    shake.restart();
            }
        }
    }

    // Messaggio d'errore: chip rosso che appare con un piccolo rimbalzo.
    Item {
        anchors.horizontalCenter: parent.horizontalCenter
        width: errorChip.width
        height: errorChip.height

        Rectangle {
            id: errorChip

            readonly property bool shown: LockService.errorText !== ""

            width: errorText.implicitWidth + Theme.spacing.lg * 2
            height: errorText.implicitHeight + Theme.spacing.sm * 2
            radius: height / 2
            color: Theme.errorContainer
            opacity: shown ? 1 : 0
            scale: shown ? 1 : 0.6

            Behavior on opacity {
                EffectAnim {}
            }
            Behavior on scale {
                SpatialAnim {
                    speed: "fast"
                }
            }

            StyledText {
                id: errorText

                anchors.centerIn: parent
                // Tiene l'ultimo testo durante la dissolvenza in uscita.
                property string last: ""
                text: LockService.errorText !== "" ? LockService.errorText : last
                onTextChanged: last = errorText.text
                color: Theme.onErrorContainer
                font.weight: Theme.weight.medium
            }
        }
    }
}
