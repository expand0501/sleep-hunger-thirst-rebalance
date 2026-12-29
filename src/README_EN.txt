Sleep, Hunger and Thirst Rebalance 1.0.0 by Expand

For S.T.A.L.K.E.R. Anomaly G.A.M.M.A.

WHAT IT DOES
1. Hunger and thirst damage (MCM): Easy, Normal or Hard decides how early and how fast thirst and hunger take your
   health. Normal (default) = G.A.M.M.A. 0.9.5.1.
     Easy:   thirst below 20% water left (x0.5), hunger below 10% food left (x0.7).
     Normal: thirst below 40% water left, hunger below 20% food left.
     Hard:   thirst below 50% water left (x1.7), hunger below 30% food left (x1.85).
   "Custom balance" shows sliders for all four values.
   Thirst takes health and stamina equally fast at any FPS. Hunger takes no health while you sleep, on any preset
   (as in G.A.M.M.A.); you still wake up hungrier. Time skips without sleep that are longer than 10 minutes cost
   G.A.M.M.A.'s own hunger damage.
2. Sleep threshold (MCM): how tired you must be before you can sleep, 0-100%, default 50 (= G.A.M.M.A.). With a
   high value you get the stamina drain (above 62.5%) and the blur (above 75%) before you are allowed to sleep.
3. Medical penalties (installer): hunger and thirst penalties of medical items and drugs unchanged, or reduced by
   25%, 50% or 75%. Reinstall to change it (choose "Replace" in MO2) and restart the game.

INSTALL
MO2, any priority. It replaces these mods of mine, disable them: "Hunger and Thirst Damage Thresholds",
"Medical Hunger and Thirst Penalties", "Sleep Tiredness Threshold". Your hunger and thirst MCM settings are kept; set the sleep threshold again.
Safe to add or remove mid-playthrough.

SETTINGS
MCM > Sleep, Hunger, Thirst.

COMPATIBILITY
- Needs G.A.M.M.A. (MCM, thirst and sleepiness systems). Thirst must be on in the gameplay difficulty options.
- Mods that replace or wrap actor_status_thirst.actor_on_update conflict with the thirst part.
- SleepAnimationImSleep: the time picker of its watch ignores the sleep threshold.
- A DLTX patch loaded later for the same medical item keys overrides the installer choice.

VERSION HISTORY
1.0.0: first public release.
0.1.1: fixed: sleeping hungry gave health on Easy and took extra health on Hard; on Hard it could kill.
0.1.0: first version; combines the three mods above.
