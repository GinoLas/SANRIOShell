#!/usr/bin/env bash
# Palette del tema "Dallo sfondo": estrae i colori da un'immagine con matugen e scrive
# generated/wallpaper.{light,dark}.json (stesso formato delle palette dei personaggi) e
# generated/wallpaper.meta.json { source, seed, dark }: "dark" = immagine scura (luminosità
# media < 0,5), così in modalità automatica un'immagine scura dà il tema scuro.
# Uso: scripts/generate-wallpaper-palette.sh <immagine>
set -euo pipefail

root="$(cd "$(dirname "$0")/.." && pwd)"
out="$root/generated"
img="${1:?serve il percorso di una immagine}"
mkdir -p "$out"

# Già fatto per questa immagine: niente da rigenerare.
if [[ -f "$out/wallpaper.meta.json" && -f "$out/wallpaper.dark.json" ]] &&
    [[ "$(jq -r .source "$out/wallpaper.meta.json")" == "$img" ]]; then
    exit 0
fi

# Un solo passaggio: matugen dà già i colori chiari e scuri. --source-color-index 0 = colore
# dominante (senza, matugen chiederebbe quale usare); --dry-run = non toccare altre app.
json="$(matugen image "$img" -m dark --source-color-index 0 --dry-run -j hex)"
for mode in light dark; do
    jq --arg mode "$mode" '.colors | map_values(.[$mode].color)' <<<"$json" > "$out/wallpaper.$mode.json.tmp"
    mv "$out/wallpaper.$mode.json.tmp" "$out/wallpaper.$mode.json"
done

seed="$(jq -r '.colors.source_color.default.color' <<<"$json")"
mean="$(magick "$img" -resize 64x64 -colorspace Gray -format '%[fx:mean]' info: 2>/dev/null || echo 0.5)"
dark="$(awk -v m="$mean" 'BEGIN { print (m < 0.5) ? "true" : "false" }')"
jq -n --arg source "$img" --arg seed "$seed" --argjson dark "$dark" '{source: $source, seed: $seed, dark: $dark}' \
    > "$out/wallpaper.meta.json.tmp"
mv "$out/wallpaper.meta.json.tmp" "$out/wallpaper.meta.json"
echo "palette dallo sfondo: $seed (scuro: $dark)"
