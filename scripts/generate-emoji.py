#!/usr/bin/env python3
# Genera generated/emoji.json (elenco delle emoji per il launcher) senza scaricare nulla:
# prende i caratteri disegnati dal font Noto Color Emoji (fc-query) e i loro nomi ufficiali
# Unicode (modulo unicodedata di Python). Solo emoji a un carattere: niente bandiere,
# toni della pelle o sequenze composte (ZWJ). Uso: scripts/generate-emoji.py
import json
import os
import subprocess
import sys
import unicodedata

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT = os.path.join(ROOT, "generated", "emoji.json")

# Caratteri presenti nel font ma che non sono emoji "da scegliere".
SKIP = [
    (0x0000, 0x00A8),    # ASCII e Latin-1 (cifre, #, *, spazio…)
    (0x200D, 0x200D),    # zero-width joiner
    (0x20E3, 0x20E3),    # keycap combinante
    (0xFE0F, 0xFE0F),    # selettore di variante
    (0x1F1E6, 0x1F1FF),  # indicatori regionali (lettere delle bandiere)
    (0x1F3FB, 0x1F3FF),  # toni della pelle
    (0xE0020, 0xE007F),  # caratteri "tag"
]


def font_codepoints(font: str) -> list[int]:
    charset = subprocess.run(["fc-query", "-f", "%{charset}", font], capture_output=True, text=True, check=True).stdout
    points = []
    for part in charset.split():
        lo, _, hi = part.partition("-")
        points.extend(range(int(lo, 16), int(hi or lo, 16) + 1))
    return points


def main() -> int:
    font = subprocess.run(["fc-match", "-f", "%{file}", "Noto Color Emoji"], capture_output=True, text=True).stdout
    if not font or "NotoColorEmoji" not in font:
        print("Font Noto Color Emoji non trovato (pacchetto noto-fonts-emoji)", file=sys.stderr)
        return 1
    emoji = []
    for cp in font_codepoints(font):
        if any(lo <= cp <= hi for lo, hi in SKIP):
            continue
        name = unicodedata.name(chr(cp), "")
        if name:
            emoji.append({"e": chr(cp), "n": name.lower()})
    os.makedirs(os.path.dirname(OUT), exist_ok=True)
    tmp = OUT + ".tmp"
    with open(tmp, "w", encoding="utf-8") as f:
        json.dump(emoji, f, ensure_ascii=False, separators=(",", ":"))
    os.replace(tmp, OUT)
    print(f"{len(emoji)} emoji → {OUT}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
