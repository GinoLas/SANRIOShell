# Pannelli Suono e Calendario (`modules/panels/`)

## Suono (`AudioPanel.qml`) — dalla pill degli indicatori
| Riga | Cosa fa |
|---|---|
| Intestazione | "Suono" + volume attuale; clic = chiudi |
| Volume | pulsante muto (cerchio ↔ quadrato pieno) + slider del volume |
| Microfono | pulsante muto + slider del volume del microfono (colori terziari) |
| Luminosità | slider (colori secondari), solo se lo schermo è regolabile |

Ogni sezione ha la sua etichetta (`SectionLabel`), così il pannello è uniforme.
| Uscita (elenco) | dispositivi audio; clic = sposta l'audio lì. Visibile solo con più di un dispositivo |
| App | uno slider per ogni app che sta suonando; la sezione è nascosta se nessuna app suona |

Dati: `services/Audio.qml` (`sinks`, `appStreams`, `setDefaultSink`, `setStreamVolume`, `setMicVolume`) e `services/Brightness.qml`.

## Calendario (`CalendarPanel.qml`, `CalendarGrid.qml`) — dalla pill dell'orologio
- Intestazione con data completa e ora; clic = chiudi.
- Mese e anno, frecce ‹ ›, pulsante "oggi" (compare solo se stai guardando un altro mese).
- Griglia da lunedì; oggi in un cerchio `primary`, weekend in colore terziario, giorni di altri mesi attenuati.
- Cambio mese: la griglia scivola nella direzione giusta e sfuma.
- **Rotellina** sulla griglia: su = mese precedente, giù = successivo. **Tastiera**: ← → cambiano mese, `Home` torna a oggi.

## Componenti nuovi (riutilizzabili)
| File | Cosa |
|---|---|
| `components/M3Slider.qml` | Slider Expressive: traccia alta con icona, maniglia sottile separata, angoli grandi fuori e piccoli vicino alla maniglia; trascina, clic, rotellina |
| `components/IconButton.qml` | Pulsante icona; se `checkable`, a riposo è un cerchio e da attivo un quadrato arrotondato pieno (morphing di forma) |

## Personalizzare
- Larghezza del pannello Suono: `implicitWidth: 360` in `AudioPanel.qml`.
- Misure degli slider: `Theme.slider`; dimensione delle celle del calendario: `Theme.iconButtonSize`.
