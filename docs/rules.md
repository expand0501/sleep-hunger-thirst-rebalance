# Rules

| Rule | Kept by | From |
|---|---|---|
| Hunger health is corrected only for game time in which the engine applied its own hunger health change (not in god mode, hidden UI, sleep) | `hunger_update` | review 2026-12-29, 1 |
| Normal changes health exactly as GAMMA does: awake, asleep, UI hidden, time skip | `hunger_update`, `thirst_update` | design |
| No preset or slider gives health beyond cancelling damage GAMMA really dealt | `hunger_update` | review 2026-12-29, 1 |
| A health floor counts queued health changes too | no floor since 0.1.1 | review 2026-12-29, 2 |
| Outside a wrapped dialog call `actor_status_sleep.get_last_sleep` is the real function | `wrap_check` | design |
| A test that plays a sleep hides the UI first and shows it after the time change | `tests/unit`, suite `htd` | review 2026-12-29, 5 |
