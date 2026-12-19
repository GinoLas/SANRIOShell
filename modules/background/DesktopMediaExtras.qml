// Parte bassa del widget musica del desktop, secondo Impostazioni → Desktop: la riga del testo
// che si sta cantando (se i testi sono sincronizzati) e una barra di avanzamento sottile.
// Posizione riletta ogni secondo (testo: ogni Motion.lyricsPollInterval) e solo mentre il brano
// suona e il widget è visibile: niente animazioni continue sul desktop.
import QtQuick
import qs.common
import qs.components
import qs.services

Column {
    id: root

    property bool active: false
    readonly property bool showLyrics: Settings.desktop.mediaLyrics && Lyrics.synced
    readonly property bool showProgress: Settings.desktop.mediaProgress && Media.length > 0
    property real position: 0
    property int line: -1

    function update(): void {
        const p = Media.active;
        if (!p)
            return;
        p.positionChanged();
        position = p.position;
        line = Lyrics.synced ? Lyrics.indexAt(position) : -1;
    }

    spacing: Theme.spacing.sm
    visible: showLyrics || showProgress

    // Il widget chiede i testi solo se li mostra.
    readonly property bool wantsLyrics: active && Settings.desktop.mediaLyrics
    onWantsLyricsChanged: Lyrics.users += wantsLyrics ? 1 : -1
    Component.onDestruction: if (wantsLyrics)
        Lyrics.users--
    Component.onCompleted: {
        if (wantsLyrics)
            Lyrics.users++;
        update();
    }

    Timer {
        running: root.active && Media.isPlaying && root.visible
        interval: root.showLyrics ? Motion.lyricsPollInterval : 1000
        repeat: true
        triggeredOnStart: true
        onTriggered: root.update()
    }
    Connections {
        target: Media
        function onTitleChanged(): void {
            root.update();
        }
        function onIsPlayingChanged(): void {
            root.update();
        }
    }

    StyledText {
        width: parent.width
        visible: root.showLyrics
        horizontalAlignment: Text.AlignHCenter
        wrapMode: Text.WordWrap
        maximumLineCount: 2
        elide: Text.ElideRight
        text: root.line >= 0 ? (Lyrics.lines[root.line]?.text || "•") : "•"
        font.family: Theme.titleFontFamily
        font.pixelSize: Theme.font.titleMedium
        font.weight: Theme.weight.bold
    }

    Rectangle {
        width: parent.width
        height: Theme.desktop.progressHeight
        visible: root.showProgress
        radius: height / 2
        color: Theme.surfaceContainerHighest

        Rectangle {
            width: parent.width * Math.max(0, Math.min(1, root.position / Media.length))
            height: parent.height
            radius: parent.radius
            color: Theme.primary
        }
    }
}
