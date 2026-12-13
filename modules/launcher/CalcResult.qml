// Risultato della calcolatrice (prefisso "="): espressione e risultato grande.
// Invio = copia il risultato negli appunti e chiude.
import QtQuick
import qs.common
import qs.components
import qs.services

Rectangle {
    id: root

    property string query: ""

    function move(dx: int, dy: int): void {
    }

    function activate(): void {
        if (Calculator.result === "")
            return;
        Calculator.copyResult();
        GlobalStates.close();
    }

    function remove(): void {
    }

    onQueryChanged: Calculator.evaluate(query)
    Component.onCompleted: Calculator.evaluate(query)

    implicitHeight: content.implicitHeight + Theme.spacing.lg * 2
    radius: Theme.shape.extraLarge
    color: Theme.primaryContainer

    Column {
        id: content

        anchors.left: parent.left
        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter
        anchors.margins: Theme.spacing.xl
        spacing: Theme.spacing.xs

        StyledText {
            width: parent.width
            elide: Text.ElideRight
            text: root.query.trim() === "" ? "Scrivi un'espressione, es. 2+2*3, 15% * 80, sqrt(2), 100 EUR to USD" : root.query
            color: Theme.onPrimaryContainer
            opacity: Theme.opacity.secondary
            font.pixelSize: Theme.font.bodyMedium
        }

        StyledText {
            visible: Calculator.result !== "" && root.query.trim() !== ""
            width: parent.width
            wrapMode: Text.Wrap
            text: Calculator.result
            color: Theme.onPrimaryContainer
            font.family: Theme.titleFontFamily
            font.pixelSize: Theme.font.headlineMedium
            font.weight: Theme.weight.bold
        }

        StyledText {
            visible: Calculator.result !== "" && root.query.trim() !== ""
            text: "Invio per copiare"
            color: Theme.onPrimaryContainer
            opacity: Theme.opacity.hint
            font.pixelSize: Theme.font.labelMedium
        }
    }
}
