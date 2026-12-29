# Tests

Offline: `tests/unit` (`tools\lua-test.ps1 -Mod sleep-hunger-thirst-rebalance`). In game: suite `htd`
(`tools\autotest\suites\htd.md`), one launch. Results: `docs/history.md`.

| Scenario | Proves |
|---|---|
| `basics` | merged build loaded, no errors, GAMMA's thirst update replaced, presets and defaults, MCM page with the sleep slider, eng / rus strings, settings saved with the old mod kept |
| `sleep_threshold` | sleep dialog and Sleep button refuse just below and accept at 0 / 30 / 50 / 80 / 100 %; not affected by the hunger / thirst switches; the real sleepiness getter is back afterwards |
| `no_mcm` | without MCM values: Normal preset, 50 % sleepiness |
| `thirst_presets`, `hunger_presets` | per preset: no damage above the start value, the formula's damage below it |
| `custom` | sliders ignored while "Custom balance" is off, used while it is on, strength 0 = no damage |
| `switches` | each part and the whole mod off = GAMMA's / the engine's own damage; applied by the MCM callback |
| `thirst_step` | +30 per 300 game s, a call without arguments steps at once, stamina drain |
| `god_mode` | no damage, no thirst |
| `time_skip` | a skip without the sleep callback keeps the engine's damage |
| `saveload` | thirst and the step timer survive a save and load (overwrites the save `claude_autotest`) |
| `sleep` | 8 h asleep with an empty stomach and the UI hidden, as the dialog does: every preset changes health like GAMMA alone (needs `-Isolated`) |

UNCLEAR: stamina at its limit, step timer never in range.

## For Expand
- MCM page by hand: preset click fills the sliders, "Custom balance" shows and hides them.
- A real night in a bed: the suite never falls asleep through the dialog.
- Installer: each medical option (unchanged / 25 / 50 / 75) installed from the ZIP, then an Akvatab. Not automated.
