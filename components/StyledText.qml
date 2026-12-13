// Testo con font e colore del tema. Default: corpo medio su superficie.
// Cambiare dimensione con `font.pixelSize: Theme.font.<ruolo>`.
import QtQuick
import qs.common

Text {
    color: Theme.onSurface
    font.family: Theme.fontFamily
    font.pixelSize: Theme.font.bodyMedium
    font.weight: Theme.weight.regular
    verticalAlignment: Text.AlignVCenter
}
