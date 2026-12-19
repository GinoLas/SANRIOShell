// Testi della canzone nel pannello musica. Sincronizzati: la riga corrente è piena e resta al
// centro (scorre da sola), le altre sono attenuate; clic su una riga = salta lì nel brano.
// Non sincronizzati: testo semplice da scorrere. La posizione si rilegge ogni
// Motion.lyricsPollInterval, solo mentre i testi sono visibili e il brano suona.
import QtQuick
import qs.common
import qs.components
import qs.services

Item {
    id: root

    property bool onImage: false
    readonly property color fg: onImage ? Theme.media.onImage : Theme.onSurface
    property int current: -1

    function update(): void {
        const p = Media.active;
        if (!p || !Lyrics.synced)
            return;
        p.positionChanged();
        current = Lyrics.indexAt(p.position);
    }

    Component.onCompleted: update()

    Connections {
        target: Lyrics
        function onLinesChanged(): void {
            root.current = -1;
            root.update();
        }
    }

    Timer {
        running: root.visible && Lyrics.synced && Media.isPlaying
        interval: Motion.lyricsPollInterval
        repeat: true
        triggeredOnStart: true
        onTriggered: root.update()
    }

    ListView {
        id: list

        anchors.fill: parent
        visible: Lyrics.lines.length > 0
        clip: true
        spacing: Theme.spacing.sm
        model: Lyrics.lines
        currentIndex: root.current
        // La riga corrente sta poco sopra il centro; si arriva con la molla dei pannelli.
        preferredHighlightBegin: height * 0.4
        preferredHighlightEnd: height * 0.4 + Theme.media.lyricsSize * 2
        highlightRangeMode: Lyrics.synced && root.current >= 0 ? ListView.ApplyRange : ListView.NoHighlightRange
        highlightMoveDuration: Motion.spatialDefaultDuration
        highlightFollowsCurrentItem: true
        boundsBehavior: Flickable.StopAtBounds

        delegate: StyledText {
            required property var modelData
            required property int index
            readonly property bool active: index === root.current

            width: list.width
            wrapMode: Text.WordWrap
            // Righe vuote (pause strumentali): un pallino al posto del vuoto.
            text: modelData.text !== "" ? modelData.text : "•"
            color: root.fg
            opacity: !Lyrics.synced || active ? 1 : Theme.media.lyricsDimmed
            font.family: Theme.titleFontFamily
            font.pixelSize: Theme.media.lyricsSize
            font.weight: active ? Theme.weight.bold : Theme.weight.medium

            Behavior on opacity {
                EffectAnim {}
            }

            MouseArea {
                anchors.fill: parent
                enabled: Lyrics.synced && Media.canSeek
                cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
                onClicked: {
                    Media.seek(parent.modelData.time);
                    root.current = parent.index;
                }
            }
        }
    }

    // Stati senza righe: testo neutro al centro.
    StyledText {
        anchors.centerIn: parent
        width: parent.width
        visible: Lyrics.lines.length === 0
        horizontalAlignment: Text.AlignHCenter
        wrapMode: Text.WordWrap
        text: ({
                loading: "Ricerca del testo…",
                instrumental: "Brano strumentale",
                missing: "Testo non disponibile",
                error: "Testo non raggiungibile (rete assente?)"
            })[Lyrics.status] ?? ""
        color: root.onImage ? Theme.media.onImageVariant : Theme.onSurfaceVariant
        font.pixelSize: Theme.font.bodyLarge
    }
}
