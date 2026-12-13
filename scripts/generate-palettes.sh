#!/usr/bin/env bash
# Genera le palette Material 3 di tutti i personaggi definiti in config/characters.json.
# Per ogni personaggio scrive generated/<id>.light.json e generated/<id>.dark.json:
# oggetti "piatti" { "primary": "#rrggbb", "on_primary": ..., ... } con le chiavi snake_case
# di matugen (vedi docs/DIARIO.md, Fase 1: perché non camelCase),
# pronti per essere letti dal JsonAdapter di common/PaletteData.qml.
# Uso: scripts/generate-palettes.sh [id]   (senza argomenti rigenera tutto)
set -euo pipefail

root="$(cd "$(dirname "$0")/.." && pwd)"
characters="$root/config/characters.json"
out="$root/generated"
mkdir -p "$out"

only="${1:-}"

# Una riga TSV per personaggio: id, colore seme, schema matugen (default tonal-spot).
jq -r '.characters[] | [.id, .seedColor, (.scheme // "scheme-tonal-spot")] | @tsv' "$characters" |
while IFS=$'\t' read -r id seed scheme; do
    [[ -n "$only" && "$only" != "$id" ]] && continue
    for mode in light dark; do
        # --dry-run: matugen non deve toccare template, sfondi o altre app.
        matugen color hex "$seed" -m "$mode" -t "$scheme" --dry-run -j hex |
            jq --arg mode "$mode" '
                .colors
                | map_values(.[$mode].color)' \
            > "$out/$id.$mode.json.tmp"
        # Scrittura atomica: la shell osserva i file e non deve mai leggerne uno a metà.
        mv "$out/$id.$mode.json.tmp" "$out/$id.$mode.json"
    done
    echo "palette generata: $id ($seed, $scheme)"
done
