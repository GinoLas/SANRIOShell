// Schermata di accesso SDDM nello stile della shell: come il blocco schermo (sfondo sfocato,
// orologio grande, foto e campo password, personaggio in basso a destra), più la sessione da
// avviare (in basso a sinistra) e i pulsanti di alimentazione (in alto a destra).
// sddm, userModel, sessionModel e keyboard sono oggetti forniti dal greeter di SDDM.
import QtQuick

Rectangle {
    id: root

    // Utente e sessione scelti (all'avvio: gli ultimi usati).
    property int userIndex: Math.max(0, userModel.lastIndex)
    property int sessionIndex: Math.max(0, sessionModel.lastIndex)
    property bool busy: false
    property bool succeeded: false
    property string errorText: ""
    readonly property Item currentUser: users.count > 0 ? users.itemAt(Math.min(userIndex, users.count - 1)) : null
    readonly property Item currentSession: sessions.count > 0 ? sessions.itemAt(Math.min(sessionIndex, sessions.count - 1)) : null
    readonly property string displayName: currentUser ? (currentUser.realName !== "" ? currentUser.realName : currentUser.name.charAt(0).toUpperCase() + currentUser.name.slice(1)) : ""

    function login(): void {
        if (busy || !currentUser)
            return;
        busy = true;
        errorText = "";
        sddm.login(currentUser.name, field.text, sessionIndex);
    }

    function cycle(index: int, count: int, step: int): int {
        return count > 0 ? (index + step + count) % count : 0;
    }

    width: 1920
    height: 1080
    color: Theme.surface

    // Dati dei modelli di SDDM: Repeater invisibili, letti con itemAt().
    Repeater {
        id: users

        model: userModel
        delegate: Item {
            required property string name
            required property string realName
        }
    }

    Repeater {
        id: sessions

        model: sessionModel
        delegate: Item {
            required property string name
        }
    }

    Connections {
        target: sddm

        function onLoginFailed(): void {
            root.busy = false;
            root.errorText = "Password errata";
            field.text = "";
            field.shake();
            field.focusInput();
        }
        function onLoginSucceeded(): void {
            root.succeeded = true;
        }
    }

    Background {
        anchors.fill: parent
    }

    // Tutto è disegnato in px logici (come la shell a scala 1,2) e poi scalato allo schermo.
    Item {
        id: stage

        readonly property real factor: root.height / Theme.login.referenceHeight

        width: root.width / factor
        height: root.height / factor
        scale: factor
        transformOrigin: Item.TopLeft

        // Il contenuto entra salendo e svanisce dopo l'accesso.
        Item {
            id: content

            anchors.fill: parent
            opacity: 0
            scale: 0.96

            states: State {
                name: "shown"
                when: !root.succeeded

                PropertyChanges {
                    content.opacity: 1
                    content.scale: 1
                }
            }
            transitions: Transition {
                EffectAnim {
                    property: "opacity"
                    speed: "slow"
                }
                SpatialAnim {
                    property: "scale"
                    speed: "slow"
                }
            }

            LoginClock {
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.top: parent.top
                anchors.topMargin: parent.height * 0.12
            }

            Column {
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.bottom: parent.bottom
                anchors.bottomMargin: parent.height * 0.18
                spacing: Theme.spacing.lg

                Avatar {
                    anchors.horizontalCenter: parent.horizontalCenter
                    initial: root.displayName.charAt(0)
                }

                UserName {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: root.displayName
                    switchable: users.count > 1
                    onPrevious: root.userIndex = root.cycle(root.userIndex, users.count, -1)
                    onNext: root.userIndex = root.cycle(root.userIndex, users.count, 1)
                }

                PasswordField {
                    id: field

                    anchors.horizontalCenter: parent.horizontalCenter
                    busy: root.busy
                    error: root.errorText !== ""
                    onTextChanged: if (text !== "")
                        root.errorText = ""
                    onAccepted: root.login()
                    Component.onCompleted: focusInput()
                    KeyNavigation.tab: suspend.visible ? suspend : reboot
                }

                // Messaggi sotto il campo: errore oppure Bloc Maiusc.
                Item {
                    anchors.horizontalCenter: parent.horizontalCenter
                    width: Math.max(errorChip.implicitWidth, capsChip.implicitWidth)
                    height: Math.max(errorChip.implicitHeight, capsChip.implicitHeight)

                    Chip {
                        id: errorChip

                        anchors.centerIn: parent
                        shown: root.errorText !== ""
                        text: root.errorText
                    }

                    Chip {
                        id: capsChip

                        anchors.centerIn: parent
                        shown: keyboard.capsLock && !errorChip.shown
                        text: "Bloc Maiusc attivo"
                        icon: "keyboard_capslock"
                        color: Theme.tertiaryContainer
                        textColor: Theme.onTertiaryContainerColor
                    }
                }
            }

            // Pulsanti di alimentazione, in alto a destra.
            Row {
                anchors.top: parent.top
                anchors.right: parent.right
                anchors.margins: Theme.spacing.xxl
                spacing: Theme.spacing.sm
                layoutDirection: Qt.RightToLeft

                PowerButton {
                    id: poweroff

                    visible: sddm.canPowerOff
                    icon: "power_settings_new"
                    label: "Spegni"
                    confirm: true
                    onActivated: sddm.powerOff()
                    KeyNavigation.tab: field
                }
                PowerButton {
                    id: reboot

                    visible: sddm.canReboot
                    icon: "restart_alt"
                    label: "Riavvia"
                    confirm: true
                    onActivated: sddm.reboot()
                    KeyNavigation.tab: poweroff
                }
                PowerButton {
                    id: suspend

                    visible: sddm.canSuspend
                    icon: "bedtime"
                    label: "Sospendi"
                    onActivated: sddm.suspend()
                    KeyNavigation.tab: reboot
                }
            }

            SessionChip {
                anchors.left: parent.left
                anchors.bottom: parent.bottom
                anchors.margins: Theme.spacing.xxl
                name: root.currentSession ? root.currentSession.name : ""
                count: sessions.count
                onNext: root.sessionIndex = root.cycle(root.sessionIndex, sessions.count, 1)
            }

            CharacterBadge {
                anchors.right: parent.right
                anchors.bottom: parent.bottom
                anchors.margins: Theme.spacing.xxl
                width: Theme.login.characterSize
                height: width
            }
        }
    }

    // F10: sessione successiva (anche mentre si scrive la password).
    Shortcut {
        sequence: "F10"
        onActivated: root.sessionIndex = root.cycle(root.sessionIndex, sessions.count, 1)
    }
}
