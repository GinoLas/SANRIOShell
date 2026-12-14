# Timer pomodoro (`services/Pomodoro.qml`, `modules/panels/PomodoroCard.qml`)
Sta in fondo al [pannello del calendario](pannelli.md).
In fondo al calendario: fase (Concentrazione / Pausa breve / Pausa lunga), tempo rimasto, barra di avanzamento e
un pallino per ogni sessione fatta nel giro. Pulsanti: ▶/⏸ avvia o mette in pausa, ↻ ricomincia la fase (solo se
avviata), ⏭ salta alla fase successiva. **Spazio** nel pannello = avvia/pausa.

- 25 min di concentrazione → 5 di pausa breve; dopo 4 sessioni, 15 di pausa lunga. Durate in `config/settings.json`
  → `pomodoro.{focusMinutes, shortBreakMinutes, longBreakMinutes, rounds}`.
- A fine fase arriva una **notifica** (critica: resta finché non la chiudi) con il pulsante "Avvia …" per la fase
  successiva, che non parte da sola.
- Il conto usa l'orario di fine, non somma secondi: è preciso e sopravvive ai ricaricamenti della shell
  (`PersistentProperties`). Il Timer gira solo mentre il pomodoro corre.
- IPC: `qs ipc call pomodoro toggle|start|pause|skip|reset|get`.

![Pomodoro](../screenshot/calendario-pomodoro.png)
