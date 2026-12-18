#!/usr/bin/env bash
# Copia il tema SDDM (sddm/) nella cartella installata e ci scrive ciò che SDDM non può leggere
# dalla home (che è privata): colori della palette attiva (Colors.qml), sfondo, foto e personaggio.
# Uso: sync-sddm-theme.sh [cartella]   (default /usr/share/sddm/themes/sanrio-shell, che deve
# essere dell'utente: vedi docs/componenti/accesso.md). Lanciato anche dalla shell (SddmSync).
set -euo pipefail

shell_dir="$(cd "$(dirname "$0")/.." && pwd)"
dest="${1:-/usr/share/sddm/themes/sanrio-shell}"
settings="$shell_dir/config/settings.json"

if [[ ! -d "$dest" || ! -w "$dest" ]]; then
    echo "sync-sddm-theme: $dest non esiste o non è scrivibile" >&2
    exit 1
fi

get() { jq -r "$1 // empty" "$settings" 2>/dev/null || true; }

character="$(get '.character')"
character="${character:-my-melody}"
color_mode="$(get '.colorMode')"
wall_mode="$(get '.wallpaper.mode')"
wall_path="$(get '.wallpaper.path')"
avatar_shape="$(get '.user.avatarShape')"

# Dati del personaggio: dal JSON dei personaggi, o "Dallo sfondo" (wallpaper.meta.json).
if [[ "$character" == "wallpaper" ]]; then
    char_name="Dallo sfondo"
    char_shape="cookie12"
    char_dark="$(jq -r '.dark // true' "$shell_dir/generated/wallpaper.meta.json" 2>/dev/null || echo true)"
else
    char_json="$(jq -c --arg id "$character" '.characters[] | select(.id == $id)' "$shell_dir/config/characters.json")"
    char_name="$(jq -r '.name // ""' <<<"$char_json")"
    char_shape="$(jq -r '.shape // "cookie9"' <<<"$char_json")"
    char_dark="$(jq -r '.darkMode // false' <<<"$char_json")"
fi

# Chiaro/scuro come Theme.dark della shell.
case "$color_mode" in
    dark) dark=true ;;
    light) dark=false ;;
    *) dark="$char_dark" ;;
esac
variant=$([[ "$dark" == true ]] && echo dark || echo light)
palette="$shell_dir/generated/$character.$variant.json"
if [[ ! -f "$palette" ]]; then
    echo "sync-sddm-theme: palette $palette mancante" >&2
    exit 1
fi

# Sfondo come services/Wallpaper.qml: quello del personaggio in modalità "character", se c'è.
wallpaper="$wall_path"
if [[ "$wall_mode" == "character" ]]; then
    char_wall="$(find "$shell_dir/assets/characters/$character" -maxdepth 1 -name 'wallpaper.*' 2>/dev/null | head -1)"
    [[ -n "$char_wall" ]] && wallpaper="$char_wall"
fi

# Copia dei file QML del tema (senza l'anteprima di sviluppo).
find "$dest" -maxdepth 1 -type f -delete
cp "$shell_dir"/sddm/*.qml "$shell_dir"/sddm/qmldir "$shell_dir"/sddm/metadata.desktop "$shell_dir"/sddm/theme.conf "$dest/"
mkdir -p "$dest/assets"

# Immagini: ridotte e in PNG/JPEG, leggibili da tutti (il greeter gira come utente sddm).
has_wallpaper=false
if [[ -n "$wallpaper" && -f "$wallpaper" ]]; then
    magick "$wallpaper" -auto-orient -resize '1920x1920>' -quality 92 "$dest/assets/background.jpg"
    has_wallpaper=true
fi
has_face=false
if [[ -f "$HOME/.face" ]]; then
    magick "$HOME/.face" -resize '512x512>' "$dest/assets/face.png"
    has_face=true
fi
has_character=false
if [[ "$character" == "wallpaper" ]]; then
    char_img="$wallpaper"
else
    char_img="$(find "$shell_dir/assets/characters/$character" -maxdepth 1 -name 'icon.*' 2>/dev/null | head -1)"
fi
if [[ -n "$char_img" && -f "$char_img" ]]; then
    magick "$char_img" -auto-orient -resize '512x512^' -gravity center -extent 512x512 "$dest/assets/character.png"
    has_character=true
fi

# Colors.qml: un QtObject con i ruoli colore (snake_case del JSON → camelCase; "on…" con suffisso Color).
{
    echo "// File generato da scripts/sync-sddm-theme.sh: non modificare a mano."
    echo "// Palette: $(basename "$palette")"
    echo "import QtQuick"
    echo
    echo "QtObject {"
    jq -r 'to_entries[] | select(.value | type == "string" and startswith("#"))
        | (.key | split("_") | .[0] + (.[1:] | map((.[:1] | ascii_upcase) + .[1:]) | join(""))) as $k
        | "    readonly property color \(if ($k | startswith("on")) then $k + "Color" else $k end): \"\(.value)\""' "$palette"
    echo "    readonly property string avatarShape: \"${avatar_shape:-cookie9}\""
    echo "    readonly property string characterName: \"$char_name\""
    echo "    readonly property string characterShape: \"$char_shape\""
    echo "    readonly property bool hasWallpaper: $has_wallpaper"
    echo "    readonly property bool hasFace: $has_face"
    echo "    readonly property bool hasCharacter: $has_character"
    echo "}"
} >"$dest/Colors.qml.tmp"
mv "$dest/Colors.qml.tmp" "$dest/Colors.qml"
chmod -R a+rX "$dest"
echo "sync-sddm-theme: $dest aggiornato ($character, $variant)"
