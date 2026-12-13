// Titolo grande di una sezione del menu della shell, con sottotitolo facoltativo.
import QtQuick
import qs.common
import qs.components

Column {
    property string title: ""
    property string subtitle: ""

    width: parent?.width ?? 0
    spacing: Theme.spacing.xs

    StyledText {
        text: parent.title
        font.family: Theme.titleFontFamily
        font.pixelSize: Theme.font.headlineMedium
        font.weight: Theme.weight.bold
    }

    StyledText {
        visible: text !== ""
        width: parent.width
        wrapMode: Text.WordWrap
        text: parent.subtitle
        color: Theme.onSurfaceVariant
    }
}
