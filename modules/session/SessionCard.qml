// Scheda del menu sessione: foto e saluto in alto, poi una griglia 3×2 di pulsanti grandi.
// Tastiera: frecce/Tab per spostarsi, Invio o Spazio per scegliere, la lettera indicata su
// ogni pulsante per sceglierlo subito, Esc per annullare/chiudere. Riavvia, spegni ed esci
// chiedono conferma: il pulsante diventa rosso e va premuto una seconda volta.
import QtQuick
import qs.common
import qs.components
import qs.services

Rectangle {
    id: root

    property bool active: false
    property int currentIndex: 0
    // Indice del pulsante che attende conferma (-1 = nessuno).
    property int confirming: -1

    readonly property var actions: [
        {
            icon: "lock",
            label: "Blocca",
            key: "L",
            enabled: true,
            confirm: false,
            run: () => Session.lock()
        },
        {
            icon: "bedtime",
            label: "Sospendi",
            key: "S",
            enabled: Session.canSuspend,
            confirm: false,
            run: () => Session.suspend()
        },
        {
            icon: "mode_standby",
            label: "Iberna",
            key: "I",
            enabled: Session.canHibernate,
            confirm: false,
            run: () => Session.hibernate()
        },
        {
            icon: "restart_alt",
            label: "Riavvia",
            key: "R",
            enabled: true,
            confirm: true,
            run: () => Session.reboot()
        },
        {
            icon: "power_settings_new",
            label: "Spegni",
            key: "P",
            enabled: true,
            confirm: true,
            run: () => Session.poweroff()
        },
        {
            icon: "logout",
            label: "Esci",
            key: "E",
            enabled: true,
            confirm: true,
            run: () => Session.logout()
        }
    ]

    function trigger(index: int): void {
        const action = actions[index];
        if (!action || !action.enabled)
            return;
        currentIndex = index;
        if (action.confirm && confirming !== index) {
            confirming = index;
            confirmTimer.restart();
            return;
        }
        confirming = -1;
        GlobalStates.sessionMenuOpen = false;
        action.run();
    }

    function move(delta: int): void {
        confirming = -1;
        currentIndex = (currentIndex + delta + actions.length) % actions.length;
    }

    onActiveChanged: {
        confirming = -1;
        if (active) {
            currentIndex = 0;
            forceActiveFocus();
        }
    }

    implicitWidth: content.implicitWidth + Theme.spacing.xxl * 2
    implicitHeight: content.implicitHeight + Theme.spacing.xxl * 2
    radius: Theme.shape.extraLarge * 1.5
    color: Theme.surfaceContainer

    // Assorbe i clic sulla scheda (altrimenti arriverebbero al velo, che chiude).
    MouseArea {
        anchors.fill: parent
    }

    Keys.onPressed: event => {
        const cols = Theme.session.columns;
        const letter = root.actions.findIndex(a => a.key === event.text.toUpperCase());
        if (event.key === Qt.Key_Escape) {
            if (root.confirming >= 0)
                root.confirming = -1;
            else
                GlobalStates.sessionMenuOpen = false;
        } else if (event.key === Qt.Key_Right || event.key === Qt.Key_Tab)
            root.move(1);
        else if (event.key === Qt.Key_Left || event.key === Qt.Key_Backtab)
            root.move(-1);
        else if (event.key === Qt.Key_Down)
            root.move(cols);
        else if (event.key === Qt.Key_Up)
            root.move(-cols);
        else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter || event.key === Qt.Key_Space)
            root.trigger(root.currentIndex);
        else if (letter >= 0)
            root.trigger(letter);
        else
            return;
        event.accepted = true;
    }

    Timer {
        id: confirmTimer

        interval: Motion.confirmTimeout
        onTriggered: root.confirming = -1
    }

    Column {
        id: content

        anchors.centerIn: parent
        spacing: Theme.spacing.xl

        Row {
            anchors.horizontalCenter: parent.horizontalCenter
            spacing: Theme.spacing.lg

            UserAvatar {
                size: Theme.session.avatarSize
            }

            Column {
                anchors.verticalCenter: parent.verticalCenter
                spacing: Theme.spacing.xs

                StyledText {
                    text: `Ciao, ${User.displayName}!`
                    font.family: Theme.titleFontFamily
                    font.pixelSize: Theme.font.headlineMedium
                    font.weight: Theme.weight.bold
                }

                StyledText {
                    text: Session.uptimeText
                    color: Theme.onSurfaceVariant
                }
            }
        }

        Grid {
            anchors.horizontalCenter: parent.horizontalCenter
            columns: Theme.session.columns
            spacing: Theme.spacing.md

            Repeater {
                model: root.actions

                SessionButton {
                    required property var modelData
                    required property int index

                    icon: modelData.icon
                    label: root.confirming === index ? "Conferma?" : modelData.label
                    shortcut: modelData.key
                    enabled: modelData.enabled
                    current: root.currentIndex === index
                    confirming: root.confirming === index
                    onHovered: if (root.confirming < 0)
                        root.currentIndex = index
                    onClicked: root.trigger(index)
                }
            }
        }

        StyledText {
            anchors.horizontalCenter: parent.horizontalCenter
            text: root.confirming >= 0 ? "Premi di nuovo per confermare · Esc per annullare" : "Frecce per scegliere · Invio per confermare · Esc per chiudere"
            color: root.confirming >= 0 ? Theme.error : Theme.onSurfaceVariant
            font.pixelSize: Theme.font.labelMedium
        }
    }
}
