# Meteo (`services/Weather.qml`, `modules/bar/WeatherPill.qml`, `modules/panels/Weather*.qml`)

## Cosa fa
Pill a destra dei workspace con icona e temperatura. **Pill e pannello prendono il colore della condizione**:
ambra col sole, blu indaco di notte, giallo tenue con qualche nuvola, grigio se coperto o con la nebbia, blu con la
pioggia, azzurro ghiaccio con la neve, viola col temporale. Il colore è mescolato alla superficie del tema
(`Qt.tint`, intensità `Theme.weather.tint`), così resta in armonia col personaggio e il testo resta leggibile.

Clic → pannello: località e condizione, temperatura grande con percepita/umidità/vento, prossime 24 ore (scorrevoli,
anche con la rotellina) con la probabilità di pioggia, prossimi 7 giorni con minima e massima.

## Località
Si sceglie **a mano**: matita nell'intestazione (o pannello appena aperto, se non ce n'è una) → scrivi la città →
Invio → clic sul risultato giusto. Viene salvata in `config/settings.json` → `weather.{name, region, latitude,
longitude}`. Senza località la pill mostra solo l'icona "aggiungi posizione".

## Dati
[Open-Meteo](https://open-meteo.com): gratuito, senza chiave né account. Si inviano solo il nome cercato (ricerca)
e le coordinate scelte (previsioni). Aggiornamento ogni 30 minuti (`Motion.weatherInterval`), controllato a ogni
minuto dell'orologio (`Clock`): dopo una sospensione si aggiorna subito, e non c'è un Timer che gira a vuoto.
Pulsante ↻ per aggiornare a mano. Senza rete resta l'ultimo dato e il sottotitolo lo segnala.

IPC: `qs ipc call weather get|refresh`, `qs ipc call panel toggle weather`.

![Meteo](../screenshot/meteo.png)
