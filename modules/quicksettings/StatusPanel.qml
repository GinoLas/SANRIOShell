// Pannello che si espande dalla pill di stato. Contiene più "pagine" con la stessa larghezza:
// quicksettings (principale), audio, wifi, bluetooth, account (foto profilo), performance. La pagina è il nome del pannello aperto
// in GlobalStates, quindi SUPER+A / SUPER+W / SUPER+B aprono direttamente quella giusta.
// Cambiando pagina l'altezza si adatta con la molla e il nuovo contenuto compare in dissolvenza.
import QtQuick
import qs.common
import qs.components
import qs.modules.panels

Item {
    id: root

    // Pagine gestite da questo pannello (usato anche da StatusPill per sapere se espandersi).
    readonly property string page: GlobalStates.openPanel
    // Durante la chiusura openPanel è già "": si tiene l'ultima pagina, per non far sparire il contenuto.
    property string _shown: "quicksettings"
    onPageChanged: if (["quicksettings", "audio", "wifi", "bluetooth", "account", "performance"].includes(page))
        _shown = page
    Component.onCompleted: pageChanged()

    implicitWidth: Theme.quickSettings.width
    implicitHeight: loader.item?.implicitHeight ?? 0

    Behavior on implicitHeight {
        SpatialAnim {
            speed: "panel"
        }
    }

    Loader {
        id: loader

        width: parent.width
        focus: true
        sourceComponent: ({
                "quicksettings": quickSettings,
                "audio": audio,
                "wifi": wifi,
                "bluetooth": bluetooth,
                "account": account,
                "performance": performance
            })[root._shown]
        onLoaded: fadeIn.restart()
    }

    EffectAnim {
        id: fadeIn

        target: loader
        property: "opacity"
        from: 0
        to: 1
        speed: "slow"
    }

    Component {
        id: quickSettings

        QuickSettingsPage {}
    }

    Component {
        id: audio

        AudioPanel {}
    }

    Component {
        id: wifi

        WifiPage {}
    }

    Component {
        id: bluetooth

        BluetoothPage {}
    }

    Component {
        id: account

        AccountPage {}
    }

    Component {
        id: performance

        PerformancePage {}
    }
}
