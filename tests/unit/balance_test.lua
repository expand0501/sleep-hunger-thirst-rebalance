-- Presets of hunger_thirst_dmg.script played through without the game: start levels, time from full health to death,
-- the 10% health floor of time skips. GAMMA's thirst script and the engine's hunger are small models of the real code.
local T = require("harness")

local VH, SC, V_SAT = 0.00001, 0.2, 0.000019 -- GAMMA's actor_condition: satiety_health_v, satiety_critical, satiety_v
local V_SAT_SLEEP = 0.000006 -- satiety_v_sleep

local function engine(s) return s >= SC and VH * (s - SC) / (1 - SC) or VH * (s - SC) / SC end

local function world(o)
	local w = { tg = 0, time = 0, thirst = o.thirst or 0, sat = o.sat or 1, health = 1, cb = {}, orig = 0 }
	local cfg = o.cfg or {}
	local time_mt = { __index = { diffSec = function(a, b) return a.t - b.t end } }
	local cond = { V_SatietyHealth = function() return VH end, SatietyCritical = function() return SC end,
		V_Satiety = function() return V_SAT_SLEEP end,
		GetSatiety = function() return w.sat end }
	local cast = { conditions = function() return cond end }
	local actor = setmetatable({ power = 1, alive = function() return w.health > 0 end, cast_Actor = function() return cast end,
		change_health = function(_, v) w.health = math.min(1, w.health + v) end, change_power = function() end },
		{ __index = function(_, k) if k == "health" then return w.health end end })
	local ast = { get_last_drink = function() return w.thirst end, actor_on_update = function() w.orig = w.orig + 1 end,
		actor_on_item_use = function(i) T.eq(i:section(), "htd_thirst_tick") w.thirst = math.min(10000, w.thirst + 30) end }
	w.env = T.load_script("hunger_thirst_dmg", {
		db = { actor = actor }, actor_status_thirst = ast, printf = function() end, time_global = function() return w.tg end,
		get_console_cmd = function() return false end, game = { get_game_time = function() return setmetatable({ t = w.time }, time_mt) end },
		ui_mcm = { get = function(p) return cfg[p:match("/(.+)")] end }, ini_sys = { section_exist = function() return true end },
		game_difficulties = { get_game_factor = function() return true end },
		RegisterScriptCallback = function(n, f) w.cb[n] = f end, UnregisterScriptCallback = function() end,
	})
	w.env.on_game_start()
	w.hunger = w.cb.actor_on_update
	w.cb.load_state({ hunger_thirst_dmg = { v = 1, chk = 0 } })
	w.cb.actor_on_first_update()
	w.thirst_direct, w.actor = ast.actor_on_update, actor
	w.thirst_update = function() return w.thirst_direct(actor, 10) end -- the game's callback passes binder and delta
	return w
end

-- real minutes from the start of thirst damage to death
local function thirst_death(preset)
	local w = world({ cfg = { balance = preset } })
	w.thirst = 10000 - w.env.presets[preset].water_start * 100
	w.thirst_update()
	w.tg, w.time = w.tg + 250, w.time + 1.5
	w.thirst_update()
	T.eq(w.health, 1, preset .. ": damage at the start value itself")
	w.thirst = w.thirst + 1
	while w.health > 0 and w.tg < 3.6e6 do
		w.tg, w.time = w.tg + 250, w.time + 1.5
		w.thirst_update()
	end
	return w.tg / 60000
end

-- game hours from the start of hunger damage to death
local function hunger_death(preset)
	local w = world({ cfg = { balance = preset } })
	w.sat = w.env.presets[preset].food_start / 100
	w.hunger()
	while w.health > 0 and w.time < 1e6 do
		w.tg, w.time = w.tg + 5000, w.time + 30
		w.health = w.health + engine(w.sat) * 30
		w.sat = math.max(0, w.sat - V_SAT * 30)
		w.hunger()
	end
	return w.time / 3600
end

T.test("thirst: full health to death in about 7.9 / 5.8 / 4.7 real minutes", function()
	T.near(thirst_death("easy"), 7.9, 0.2)
	T.near(thirst_death("normal"), 5.8, 0.2)
	T.near(thirst_death("hard"), 4.7, 0.2)
end)
T.test("hunger: full health to death in about 40 / 29 / 17 game hours", function()
	T.near(hunger_death("easy"), 40, 1)
	T.near(hunger_death("normal"), 29, 1)
	T.near(hunger_death("hard"), 17, 1)
end)
T.test("Normal thirst drain = GAMMA 0.9.5.1's timer at 60 FPS, and the same at any FPS", function()
	local gate, hits = nil, 0
	for f = 0, 60 * 60 do
		local tg = math.floor(f * 1000 / 60)
		if gate == nil or tg > gate then hits, gate = hits + 1, tg + 100 end
	end
	local gamma = hits * 8e-8 * 6000
	for _, fps in ipairs({ 30, 60, 144 }) do
		local w = world({ thirst = 8000 })
		for f = 0, 60 * fps do w.tg = math.floor(f * 1000 / fps) w.thirst_update() end
		T.near(1 - w.health, gamma, gamma * 0.01, fps .. " FPS")
	end
end)
T.test("Normal hunger adds nothing to the engine's", function()
	for _, s in ipairs({ 0, 0.1, 0.2, 0.6 }) do
		local w = world({ sat = s })
		w.health = 0.5
		w.hunger()
		w.tg, w.time = 250, 30
		w.hunger()
		T.near(w.health, 0.5, 1e-12)
	end
end)
T.test("8 h sleep on Hard: full extra damage down to 10% health, whether the engine's part comes before or after our update", function()
	for _, engine_first in ipairs({ true, false }) do
		for _, start in ipairs({ 1, 0.5, 0.35, 0.2 }) do
			local w = world({ sat = 0.1, cfg = { balance = "hard" } })
			local gdt = 8 * 3600
			w.health = start
			w.hunger()
			w.time = gdt
			w.cb.actor_on_sleep(8)
			T.eq(w.health, start, "damage added at the sleep itself")
			local function engine_step() w.sat = 0 w.health = w.health + engine(0) * gdt end
			if engine_first then engine_step() end
			w.tg = 250
			w.hunger()
			if not engine_first then engine_step() end
			local alone = w.health
			T.near(alone, start + engine(0) * gdt, 1e-9, "we changed health before the engine did")
			w.tg = 500
			w.hunger()
			T.near(w.health, math.min(alone, math.max(0.1, start + 1.85 * engine(0) * gdt)), 1e-9, "from " .. start)
			local after = w.health
			for i = 3, 6 do w.tg = i * 250 w.hunger() end
			T.near(w.health, after, 1e-9, "skip applied twice")
		end
	end
end)
T.test("8 h sleep with milder settings than GAMMA: only our damage, even when the engine's alone would kill", function()
	local cases = {
		{ cfg = { balance = "easy" }, mult = 0.7 },
		{ cfg = { custom_balance = true, food_start = 20, hunger_damage = 0 }, mult = 0 },
		{ cfg = { custom_balance = true, food_start = 0, hunger_damage = 1 }, mult = 0 },
	}
	for _, c in ipairs(cases) do
		for _, start in ipairs({ 1, 0.5, 0.25 }) do
			local w = world({ sat = 0.1, cfg = c.cfg })
			local gdt, queued = 8 * 3600, 0
			w.actor.change_health = function(_, v) queued = queued + v end
			local function engine_step(dt) -- one sum, like CEntityCondition::UpdateCondition
				w.sat = math.max(0, w.sat - V_SAT_SLEEP * dt)
				w.health = math.min(1, w.health + queued + engine(w.sat) * dt)
				queued = 0
				T.ok(w.health > 0, "died in sleep from " .. start)
			end
			w.health = start
			w.hunger()
			w.time = gdt
			w.cb.actor_on_sleep(8)
			w.tg = 250
			w.hunger()
			engine_step(gdt)
			for i = 2, 6 do w.tg = i * 250 w.hunger() engine_step(0) end
			T.near(w.health, start + c.mult * engine(0) * gdt, 1e-9, "from " .. start)
		end
	end
end)
T.test("time skip without sleep: health stays as the engine or the Flash anomaly left it", function()
	local cfgs = { { balance = "easy" }, { balance = "normal" }, { balance = "hard" }, { custom_balance = true, hunger_damage = 0 } }
	for _, cfg in ipairs(cfgs) do
		for _, first in ipairs({ 10, 90, 150, 240 }) do -- ms from the skip to our next update
			for _, flash in ipairs({ false, true }) do
				local w = world({ sat = 0, cfg = cfg })
				w.health = 0.5
				w.hunger()
				w.time = 3 * 3600
				w.health = 0.5 + engine(0) * w.time
				local want = flash and 0.5 or w.health
				for t = 10, 1500, 10 do
					w.tg = 250 - first + t
					if flash and t == 100 then w.health = 0.5 end
					w.hunger()
				end
				T.near(w.health, want, 1e-9)
				w.tg, w.time = w.tg + 250, w.time + 30
				w.hunger()
				local mult = cfg.balance and w.env.presets[cfg.balance].hunger_damage or 0
				T.near(w.health, want + (mult - 1) * engine(0) * 30, 1e-9, "normal correction after the skip")
			end
		end
	end
end)
T.test("8 h sleep: Normal and Hard queue nothing at the sleep itself", function()
	for _, preset in ipairs({ "normal", "hard" }) do
		local w = world({ sat = 0.1, cfg = { balance = preset } })
		w.health = 0.5
		w.hunger()
		w.time = 8 * 3600
		w.cb.actor_on_sleep(8)
		T.near(w.health, 0.5, 1e-9, preset)
	end
end)
T.test("switches off: GAMMA's thirst function runs, hunger untouched", function()
	local w = world({ thirst = 9000, sat = 0, cfg = { balance = "hard", thirst_enabled = false, hunger_enabled = false } })
	for i = 1, 5 do w.tg, w.time = i * 250, i * 30 w.thirst_update() w.hunger() end
	T.eq(w.orig, 5)
	T.eq(w.health, 1)
end)
T.test("custom sliders at 80% water: drain starts from zero, never heals", function()
	local w = world({ thirst = 1900, cfg = { custom_balance = true, water_start = 80, thirst_damage = 5 } })
	for i = 1, 400 do w.tg, w.time = i * 250, i * 30 w.thirst_update() T.ok(w.health <= 1) end
	T.ok(w.health < 1, "no damage above 20% thirst")
end)
T.test("Soulslike respawn: a call without arguments steps at once, regular calls keep their timing", function()
	for _, wait in ipairs({ 0, 10, 250 }) do -- ms since our last regular update
		local w = world({ thirst = 9000 })
		w.thirst_update()
		w.tg = 250
		w.thirst_update()
		T.eq(w.thirst, 9000, "step before 300 game s")
		w.thirst, w.tg = 3500, 250 + wait
		local health = w.health
		w.thirst_direct()
		T.eq(w.thirst, 3530, "no step in the direct call")
		T.eq(w.health, health, "health changed at 3500 thirst")
		w.tg, w.time = w.tg + 250, 299
		w.thirst_update()
		T.eq(w.thirst, 3530, "step too early after the direct call")
		w.tg, w.time = w.tg + 250, 300
		w.thirst_update()
		T.eq(w.thirst, 3560, "no regular step after 300 game s")
	end
end)
return T.run()
