// Cifre dell'orologio del desktop: Roboto Flex spinto al massimo (pesante e largo, come il
// Pixel) oppure il font del personaggio, secondo Impostazioni → Desktop.
import QtQuick
import qs.common
import qs.components

StyledText {
    property bool classic: false
    property int size: Theme.desktop.clockSizes.m
    readonly property bool characterFont: Settings.desktop.clockFont === "character"

    font.family: characterFont ? Theme.titleFontFamily : "Roboto Flex"
    font.pixelSize: classic ? Theme.desktop.clockSize : size
    font.weight: Theme.weight.bold
    font.variableAxes: characterFont ? ({}) : ({
            "wght": Theme.desktop.clockWeight,
            "wdth": Theme.desktop.clockWidth,
            "opsz": 144
        })
}
