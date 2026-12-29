# Changelog

## 1.0.0

- First public release. Same as 0.1.1.
- Replaces Hunger and Thirst Damage Thresholds, Medical Hunger and Thirst Penalties and Sleep Tiredness Threshold.

## 0.1.1

- Fixed: sleeping hungry gave health on Easy (up to about 14% for 8 h) and took extra health on Hard (up to about 25%), where it
  could kill. Hunger now takes no health during sleep on any preset, as in G.A.M.M.A. The same for a Soulslike respawn and
  cutscenes that hide the interface.
- Readme: hunger during sleep, time skips.

## 0.1.0

- First version: combines Hunger and Thirst Damage Thresholds 1.0.0, Medical Hunger and Thirst Penalties 1.0.0 and
  Sleep Tiredness Threshold 0.1.2.
- One MCM page; the installer chooses the medical penalties (unchanged, -25%, -50%, -75%).
- Automatic in-game test passed (settings, sleep threshold, no MCM; run 20261225-131124).
