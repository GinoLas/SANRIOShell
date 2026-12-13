// Pulsante "Sfondo del personaggio": attivo quando lo sfondo segue il personaggio.
// Il sottotitolo dice se il personaggio attivo ha un wallpaper.* (se no, lo sfondo resta
// quello attuale e arriva una notifica).
import QtQuick
import qs.common
import qs.components
import qs.services

QuickTile {
    icon: "auto_awesome"
    title: "Sfondo del personaggio"
    subtitle: Wallpaper.characterWallpaper !== "" ? `Usa lo sfondo di ${Characters.name}` : `${Characters.name} non ha ancora uno sfondo`
    active: Wallpaper.mode === "character"
    onToggled: Wallpaper.useCharacter()
}
