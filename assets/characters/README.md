# Immagini dei personaggi

Le immagini **le metti tu**: non sono nel repository (diritti d'autore) e la shell non ne scarica né genera.
Ogni personaggio ha una cartella con lo stesso nome del suo `id` in `config/characters.json`:

```
assets/characters/
├── my-melody/
├── cinnamoroll/
└── kuromi/
```

## File riconosciuti

| File | Dove si vede | Consigli |
|---|---|---|
| `icon.png` (oppure `.webp`, `.jpg`, `.jpeg`, `.svg`) | Pulsante del personaggio nella barra, selettore (Fase 9), lockscreen | Almeno 256×256. Viene **ritagliata a cerchio** (riempiendolo, come una foto profilo) con un bordino nel colore del tema: centra il soggetto |
| `wallpaper.png` (oppure `.jpg`, `.webp`) | Sfondo del desktop (Fase 9) | Risoluzione dello schermo o superiore (1920×1080) |

Basta copiare il file: la shell lo nota **da sola, senza riavvio** (finché la cartella esisteva già all'avvio).
Se manca, al suo posto compare un **placeholder**: la forma Material 3 del personaggio (`shape` nel JSON) riempita col colore `primary` del tema, con l'iniziale del nome.

## Aggiungere un personaggio

1. Aggiungi una voce in `config/characters.json`, per esempio:
   ```json
   { "id": "pompompurin", "name": "Pompompurin", "seedColor": "#F2C14E", "darkMode": false, "shape": "cookie12" }
   ```
   Campi: `id` (cartella e nome interno), `name`, `seedColor` (colore da cui nasce tutta la palette),
   `darkMode`, `shape` (`circle`, `cookie9`, `cookie12`, `flower`, `clover`, `burst`), facoltativi `scheme`
   (schema matugen, default `scheme-tonal-spot`) e `font` (famiglia per i titoli).
2. Crea la cartella `assets/characters/pompompurin/` e mettici le immagini.
3. La palette viene generata **in automatico** la prima volta che scegli il personaggio
   (oppure a mano: `scripts/generate-palettes.sh pompompurin`).
