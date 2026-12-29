# Game facts

Engine files: `xray-monolith-baseline/src/xrGame`. All read 2026-12-29.

| Fact | Source | Mirror |
|---|---|---|
| `AF_GODMODE_RT` blocks hunger's health change, not the food loss | `ActorCondition.cpp:200-219, 511` | baseline |
| `hide_indicators` / `hide_indicators_safe` set that flag, `show_indicators` clears it | `level_script.cpp:655, 667, 677` | baseline |
| Condition time is used up on every update, blocked or not | `EntityCondition.cpp:247-274` | baseline |
| `change_health` only queues; applied at the end of an unblocked update | `EntityCondition.cpp:181-185, 323-326` | baseline |
| `g_god` covers only `AF_GODMODE`, not `AF_GODMODE_RT` | `console_commands.cpp:2757` | baseline |
| `V_Satiety()` / `V_SatietyHealth()` return the sleep values while `actor_is_sleeping` is set | `ActorCondition.h:120-122` | baseline |
| Sleep order: hide UI, time change, `actor_on_sleep`, wake animation, show UI | `ui_sleep_dialog.script:174, 343, 347, 351` | gamma-main = dev2 |
| `_HUD_STATE` records `show_indicators(state)` only, not direct engine calls | `_g.script:135, 292-299` | anomaly-1.5.3, gamma-main |
