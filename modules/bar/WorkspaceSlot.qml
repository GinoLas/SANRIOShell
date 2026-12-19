// Un singolo workspace nella WorkspacesPill. Vuoto: un pallino (il numero, se attivo).
// Con finestre: le icone delle app (dal loro .desktop), precedute dal numero se attivo.
import QtQuick
import qs.common
import qs.components
import qs.services

Item {
    id: root

    property int wsId: 1
    property bool active: false
    property bool occupied: false
    // appId delle app da mostrare (già limitate dalla pill).
    property var apps: []

    signal clicked

    Rectangle {
        id: hoverBg

        anchors.fill: parent
        // Morphing: il velo di hover diventa più "squadrato" quando premi.
        radius: mouse.pressed ? Theme.shape.small : height / 2
        color: "transparent"
        visible: !root.active

        Behavior on radius {
            SpatialAnim {
                speed: "fast"
            }
        }

        StateLayer {
            hovered: mouse.containsMouse
            pressed: mouse.pressed
        }
    }

    // Pallino per i workspace non attivi e senza icone: più grande e pieno se ci sono finestre.
    Rectangle {
        anchors.centerIn: parent
        width: root.occupied ? 8 : 6
        height: width
        radius: width / 2
        color: root.occupied ? Theme.onSurfaceVariant : Theme.outlineVariant
        readonly property bool shown: !root.active && root.apps.length === 0
        opacity: shown ? 1 : 0
        scale: shown ? 1 : 0

        Behavior on opacity {
            EffectAnim {}
        }
        Behavior on scale {
            SpatialAnim {
                speed: "fast"
            }
        }
    }

    // Numero (se attivo) e icone, centrati nello slot.
    Row {
        anchors.centerIn: parent
        spacing: Theme.spacing.xs

        // Larghezza fissa solo accanto alle icone (deve combaciare con WorkspacesPill.slotWidth).
        // Nel contenitore e non sul testo: dare al testo la sua stessa implicitWidth crea un ciclo.
        Item {
            anchors.verticalCenter: parent.verticalCenter
            visible: root.active
            width: root.apps.length > 0 ? Theme.bar.wsNumberWidth : number.implicitWidth
            height: number.implicitHeight

            StyledText {
                id: number

                anchors.centerIn: parent
                text: root.wsId
                color: Theme.onPrimary
                font.pixelSize: Theme.font.labelLarge
                font.weight: Theme.weight.bold
            }
        }

        Row {
            anchors.verticalCenter: parent.verticalCenter
            visible: root.apps.length > 0
            spacing: Theme.bar.appIconGap

            Repeater {
                model: root.apps

                Item {
                    id: app

                    required property string modelData
                    readonly property string source: Workspaces.appIcon(modelData)

                    width: Theme.bar.appIconSize
                    height: width

                    Image {
                        id: icon

                        anchors.fill: parent
                        visible: app.source !== "" && status === Image.Ready
                        source: app.source
                        sourceSize.width: width * 2
                        sourceSize.height: height * 2
                        asynchronous: true
                        smooth: true
                    }

                    // App senza .desktop o senza icona: una finestra generica.
                    MaterialIcon {
                        anchors.centerIn: parent
                        visible: !icon.visible
                        icon: "web_asset"
                        size: Theme.bar.appIconSize
                        color: root.active ? Theme.onPrimary : Theme.onSurfaceVariant
                    }
                }
            }
        }
    }

    MouseArea {
        id: mouse

        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }
}
