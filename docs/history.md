# History

## 2026-12-25: 0.1.0, automatic in-game test

Run 20261225-131124 (suite `htd`, one launch, 3 min): profile `Claude Test`, save `claude_test`, `AnomalyDX11AVX.exe`
(Quark 1.5.5), live link of `src\gamedata`; old hunger / thirst and sleep threshold mods disabled, the old medical
penalties 1.0.0 (-50 %) still enabled.

- `basics` 27, `sleep_threshold` 56, `no_mcm` 12 checks: all PASS, no FAIL, no UNCLEAR. No `[HTD]` or `[STT]` errors.
- Settings saved with the old mod kept (8 values); MCM added `water_start`, `food_start`, `sleep_required` with their
  defaults to `axr_options.ltx`, nothing else in it changed.
- Not run: damage, step, skip, save and sleep scenarios (`hunger_thirst_dmg.script` equals Hunger and Thirst Damage
  Thresholds 1.0.0 except a header comment, verified by diff). Not covered: MCM page by hand, a real sleep, installer
  options, profile `G.A.M.M.A`.

## 2026-12-29: 0.1.1, sleep fix in game

Run 20261229-125910 (suite `htd`, `-Isolated`, 2 min): profile `Claude Test`, save `claude_test`, `AnomalyDX11AVX.exe` (Quark), live link.
- `sleep` 17 checks PASS: 8 h at 0% food with the UI hidden as the sleep dialog does; Easy, Normal and Hard change health like GAMMA
  alone (no hunger damage). Confirms in the game that the engine holds hunger damage back in a sleep.
- `time_skip` 6 checks PASS: 4 h without sleep keeps the engine's -14.4% on Easy and Hard.
- Run 20261229-125607 before it doesn't count: health and food stood still, most likely god mode left on in the test settings
  (inference). The runner now switches it off and checks that a queued health change lands.
- Not played: the dialog itself, a Soulslike respawn, `basics` on this version.
