# Tema, personaggi e movimento (`common/`)

## Cosa fa
Fornisce a tutta la shell i valori di design: colori Material 3 del personaggio attivo, forme, spaziature, font e animazioni.
Nessun componente scrive colori o numeri "a mano": li prende da qui.

## File
| File | Ruolo |
|---|---|
| `common/Theme.qml` | Singleton. Ruoli colore M3 (animati), token `shape`, `spacing`, `font`, `weight`, `icon`, `bar` |
| `common/PaletteData.qml` | Legge `generated/<id>.<light|dark>.json` (FileView + JsonAdapter); se manca chiede di generarlo |
| `common/Characters.qml` | Singleton. Legge `config/characters.json`; `current`, `next()`, `set(id)` |
| `common/Settings.qml` | Singleton. Legge/scrive `config/settings.json` |
| `common/Motion.qml` | Singleton. Durate e curve M3 Expressive, "Riduci animazioni" |
| `common/SpatialAnim.qml`, `EffectAnim.qml`, `ColorAnim.qml`, `ThemeColorAnim.qml` | Animazioni pronte, da usare nei `Behavior` |
| `common/GlobalStates.qml` | Singleton. Pannello aperto (usato dalla Fase 3) |
| `services/PaletteGenerator.qml` | Lancia `scripts/generate-palettes.sh` quando serve |
| `scripts/generate-palettes.sh` | `matugen` → `generated/*.json` |

## Il percorso di un colore
```
characters.json ──seedColor──▶ generate-palettes.sh (matugen) ──▶ generated/kuromi.dark.json
                                                                          │ FileView + JsonAdapter
Settings.character ─▶ Characters.currentId ─▶ PaletteData ───────────────┘
                                                   │  adapter.primary
                                                   ▼
                       Theme._primary  (Behavior: sfuma in 800 ms)  ─▶ Theme.primary ─▶ tutti i componenti
```

## Come personalizzarlo
- **Colori di un personaggio:** cambia `seedColor` o `scheme` in `characters.json`, poi `scripts/generate-palettes.sh <id>`.
  Schemi disponibili in matugen 4.2: `scheme-tonal-spot` (default, pastello), `scheme-vibrant`, `scheme-expressive`, `scheme-fidelity` (più fedele al seme), `scheme-content`, `scheme-fruit-salad`, `scheme-rainbow`, `scheme-neutral`, `scheme-monochrome`.
- **Chiaro/scuro forzato:** in `config/settings.json`, `"colorMode": "light"` o `"dark"` (default `"auto"`).
- **Animazioni ridotte:** `"reduceMotion": true`.
- **Raggi, spaziature, dimensioni del testo:** in `Theme.qml`, sezioni `shape`, `spacing`, `font`.

## Animazioni: quale usare
| Cosa animi | Componente | Perché |
|---|---|---|
| posizione, dimensione, raggio, scala | `SpatialAnim` (`speed: "fast" / "default" / "slow"`) | curva con overshoot = molla |
| opacità | `EffectAnim` | niente rimbalzo |
| colore | `ColorAnim` | niente rimbalzo |
