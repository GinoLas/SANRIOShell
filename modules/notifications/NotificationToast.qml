// Un toast: entra scivolando da destra, resta per una durata che dipende dall'urgenza (in pausa
// mentre il mouse è sopra o stai rispondendo), poi esce. Si chiude anche trascinandolo di lato
// (swipe) o con ✕. Uscendo scivola via e poi "si richiude" in altezza, così gli altri risalgono.
import QtQuick
import QtQuick.Effects
import Quickshell.Services.Notifications
import qs.common
import qs.components
import qs.services

Item {
    id: root

    required property Notification modelData
    readonly property Notification notification: modelData
    readonly property bool critical: notification.urgency === NotificationUrgency.Critical
    property bool leaving: false
    // Risposta in linea aperta: la finestra dei toast chiede la tastiera solo in questo caso.
    readonly property bool replying: card.content.replying
    // 1 = altezza piena; scende a 0 dopo l'uscita per far risalire i toast sotto.
    property real collapse: 1

    // "expire" = sparisce dallo schermo ma resta nel centro; "dismiss" = chiusa davvero.
    function leave(kind: string, direction: int): void {
        if (leaving)
            return;
        leaving = true;
        exit.kind = kind;
        exitX.to = direction * (width + Theme.spacing.xl);
        exit.start();
    }

    width: Theme.notifications.width
    height: (card.implicitHeight + Theme.spacing.sm) * collapse
    clip: leaving

    Component.onCompleted: enter.start()

    Timer {
        interval: NotificationService.timeoutOf(root.notification)
        running: interval > 0 && !hover.hovered && !card.content.replying && !root.leaving && !drag.active
        onTriggered: root.leave("expire", 1)
    }

    HoverHandler {
        id: hover
    }

    ParallelAnimation {
        id: enter

        SpatialAnim {
            target: card
            property: "x"
            from: root.width
            to: 0
            speed: "default"
        }
        EffectAnim {
            target: card
            property: "opacity"
            from: 0
            to: 1
        }
    }

    SequentialAnimation {
        id: exit

        property string kind: "expire"

        ParallelAnimation {
            SpatialAnim {
                id: exitX

                target: card
                property: "x"
                speed: "fast"
            }
            EffectAnim {
                target: card
                property: "opacity"
                to: 0
            }
        }
        SpatialAnim {
            target: root
            property: "collapse"
            to: 0
            speed: "fast"
        }
        ScriptAction {
            script: exit.kind === "dismiss" ? NotificationService.dismiss(root.notification) : NotificationService.expire(root.notification)
        }
    }

    RectangularShadow {
        anchors.fill: card
        radius: card.radius
        blur: Theme.spacing.lg
        offset.y: Theme.spacing.xxs
        color: Qt.rgba(Theme.shadow.r, Theme.shadow.g, Theme.shadow.b, 0.25 * card.opacity)
    }

    Rectangle {
        id: card

        property alias content: content

        width: parent.width
        implicitHeight: content.implicitHeight + Theme.panel.padding * 2
        height: implicitHeight
        radius: Theme.shape.extraLarge
        color: Theme.surfaceContainer
        border.width: root.critical ? 2 : 0
        border.color: Theme.error
        // Trascinandolo si sbiadisce man mano.
        opacity: 1 - Math.min(0.6, Math.abs(x) / width)

        Behavior on x {
            enabled: !drag.active && !root.leaving && !enter.running

            SpatialAnim {
                speed: "fast"
            }
        }

        DragHandler {
            id: drag

            xAxis.enabled: true
            yAxis.enabled: false
            onActiveChanged: if (!active) {
                if (Math.abs(card.x) > card.width * Theme.notifications.swipeThreshold)
                    root.leave("dismiss", card.x > 0 ? 1 : -1);
                else
                    card.x = 0;
            }
        }

        NotificationCard {
            id: content

            anchors.fill: parent
            anchors.margins: Theme.panel.padding
            notification: root.notification
            onCloseRequested: root.leave("dismiss", 1)
        }
    }
}
