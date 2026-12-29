# Sleep, Hunger and Thirst Rebalance

Goal: one mod for survival needs (Expand, 2026-12-25). Merges `hunger-thirst-damage`, `medical-hunger-penalty` and
`sleep-tiredness-threshold`; `stim-stimulant-tolerance` and `smokes-alcohol-psy-relief` stay separate.

## Decisions

- **MCM** page `hunger_thirst_dmg` (old id kept so saved settings and save data carry over): switches, preset
  `balance` Easy / Normal / Hard (default Normal = GAMMA), custom sliders, debug log (off).
- **MCM** `hunger_thirst_dmg/sleep_required`: 0-100 %, default 50 (= stock). The hunger/thirst switches don't affect
  it. Stock limit 5000 is **fixed** in the script.
- **Installer (FOMOD)**: medical penalties unchanged / -25 / -50 % (recommended) / -75 %, DLTX, **fixed** values.
- **Fixed**: hunger takes no health during sleep on any preset, Hard included, as in GAMMA (Expand, 2026-12-29).
- File names are the old mods' on purpose: with an old mod still enabled only one copy of each file loads.

## Files

- `src/gamedata`: main part. `src/01..03 Medical */gamedata`: installer options. `src/fomod`.
- `hunger_thirst_dmg.script` (log tag `[HTD]`), `hunger_thirst_dmg_mcm.script`,
  `zzz_sleep_tiredness_threshold.script` (`[STT]`).
- `tests/unit`: balance and sleep check tests.
- `tests.md`: test plan; in-game suite `htd` (`tools\autotest\suites\htd.md`).
- `docs/rules.md`, `docs/game-facts.md`: rules and checked engine facts. Reviews: `docs/reviews/`.
- How thirst and hunger work: `../hunger-thirst-damage/CLAUDE.md`, "How it works" and its `docs/notes.md`; what they say about
  hunger damage in sleep is wrong (review 2026-12-29).
- Sleep check: `UISleep.TestAndShow` / `OnButtonSleep` wrapped; `actor_status_sleep.get_last_sleep` shimmed only
  until its first read.
- Medical list and baselines: `../medical-hunger-penalty/CLAUDE.md`.

## Dependencies and conflicts

- GAMMA (MCM, thirst and sleepiness). Disable the three merged mods.

## Related installed mods

- G.A.M.M.A. Sleep Balance: `ui_sleep_dialog`, `actor_status_sleep`, `actor_status_thirst`.
- SleepAnimationImSleep: replaces `ui_sleep_dialog`; its watch never checks sleepiness.
- 338- Soulslike Gamemode: wraps `TestAndShow` / `OnButtonSleep`.
- Z.H.O.P.A.ALIFE: wraps `OnButtonSleep`, compatible.
- GAMMA Medications Balance, Actor Damage Balancer: medical item values.

## Open items

- Hunger and Thirst Damage Thresholds 1.0.0 (public) still has the sleep bug fixed in 0.1.1; this mod is to replace it.
- Tested automatically only (`docs/history.md`). By Expand: MCM page by hand, a real sleep, installer options in MO2.
- Old mods' repositories: no "moved" note yet; new repository not created (public or private is Expand's call).
