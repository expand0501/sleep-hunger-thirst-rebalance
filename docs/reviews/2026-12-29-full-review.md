# Full review: Sleep, Hunger and Thirst Rebalance 0.1.0

Date: 2026-12-29. Source = the 0.1.0 ZIP (compared). Profile `Claude Test`; also the `gamma-main` (0.9.5.1) and `gamma-dev2`
mirrors, engine baseline MT-TEST_2026.11.27. One finder (lines and events, all three scripts), one disprover.

**Verdict: fix, then check.** Findings 1-4 share one cause and one fix. Nothing was run in the game; "reproduced" means
offline, with the real mod and GAMMA scripts and a model of the engine's condition update.

HTD = `hunger_thirst_dmg.script`, STT = `zzz_sleep_tiredness_threshold.script`.

## Findings

### 1. High: sleeping hungry changes health although the game deals no hunger damage in sleep (reproduced; fixed in 0.1.1)
- Cause: the sleep dialog hides the UI, which sets `AF_GODMODE_RT` (`level_script.cpp:667`). It is cleared only after the wake
  animation. Until then the engine lowers food but skips the hunger health change (`ActorCondition.cpp:200-219, 511`), and the
  skipped time is not charged later. HTD:317-347 and 360-383 still "correct" that damage; the queued correction lands at wake-up.
- 8 h of sleep, health change (Custom = hunger strength 0, start 20%):

| Food at bedtime -> waking | GAMMA, Normal | Easy | Custom | Hard |
|---|---|---|---|---|
| 0% -> 0% | 0 | +8.7% | +28.9% | -24.6% |
| 27% -> 10% | 0 | +14.4% | +14.5% | -21.2% |
| 42% -> 25% | 0 | 0 | 0 | -10.8% |

- Fix: delete `actor_on_sleep`, its registration, `hunger_sleep` and `SKIP_MIN_HEALTH`; in `hunger_update` (HTD:328) also
  return while `_HUD_STATE == false`. Sleep then falls under the existing long-skip return. Hard: see "Decision".
- Rule: hunger health is corrected only for game time in which the engine applied its own hunger health change.

### 2. Medium: Hard, hungry and thirsty: sleep can kill despite the 10% floor (reproduced; fixed in 0.1.1)
- 0% food and water, 8 h, 38% health: dead at wake-up; with the hunger part off 20% health is left. HTD:340 reads health while
  it is frozen, and thirst damage queued during the animation lands in the same sum. The queued thirst alone is GAMMA's behaviour.
- Fix: with 1.

### 3. Medium: Soulslike respawn while hungry (read, likely; fixed in 0.1.1)
- The respawn hides the UI, skips 6-14 h and sends `actor_on_sleep` (`soulslike_scenarios.script:976`, `soulslike.script:486-491`).
  Calculated for 14 h: Easy up to +25% health, Hard up to -43%, down to the floor. Fix: with 1.

### 4. Low: same fault awake while a cutscene hides the UI (reproduced; fixed in 0.1.1)
- HTD:144-146, 328. 60 s at 0% food: Easy +0.11%, Hard -0.31%. Fix: with 1.

### 5. Medium, tests only: the tests encode the wrong engine behaviour (source; fixed in 0.1.1)
- `balance_test.lua` (both "8 h sleep" tests) and the `sleep` scenario of suite `htd` never hide the UI, so they pass on 1 and 2.
- Fix: hide the UI before the time change and show it some seconds later.

### 6. Low: texts repeat the wrong assumption (source; fixed in 0.1.1)
- HTD comments (header, 317, 357-359, 371) and the readmes ("extra hunger damage during sleep can't take you below 10%").

### 7. Low: no log line when `actor_status_sleep.get_last_sleep` is missing (reproduced; known limit)
- Without GAMMA's sleep script the slider does nothing, silently. The readme requires GAMMA. One `printf` would do.

### 8. Low: switching the thirst part off can add one early thirst step, 0.3% water (reproduced; known limit)

### 9. Low: the sleepiness stand-in survives an error thrown before its read (reproduced; known limit)
- Needs a script error in another mod's wrapper; the next reader gets one wrong value, then it is gone.

## Also in Hunger and Thirst Damage Thresholds 1.0.0
Same code: findings 1-6 apply to that release too.

## Decision
Expand chose (a), 2026-12-29. Hard during sleep: (a) no hunger damage, as in GAMMA (recommended), or (b) Hard's own drain, about 53% for 8 h at 0% food, applied
after the UI is back and with a floor that counts queued damage.

## Open
- Finding 1 in the game: Easy, 0% food, 8 h in a bed, compare health.

## Not a fault
- A forced sleep refused at a threshold of 95-100%: no enabled script in `Claude Test` calls `sleep_forced`, neither does GAMMA.
- Skips of 10 game minutes or less use the preset's rate: decided in the old mod's notes (at most about 0.5% health). "Always" in the
  readme and hint could read "longer than 10 minutes".

## Checked, no problem
- 14 unit tests, `mod-check` (0 errors); eng / rus text ids equal; ZIP = source.
- Medical options equal the released 1.0.0 presets. The later GRIP item patch in `Claude Test` sets no hunger or thirst value; neither
  mirror has a `mod_system_z*` patch in its addons that does.
- MCM page code, callback registration, save / load, upvalue names in the installed, main and dev2 scripts.

## Not covered
Any game run; Soulslike's scripts were read, not run; real length of the sleep animations; Russian wording; a FOMOD install in MO2.
