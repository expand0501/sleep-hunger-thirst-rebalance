local T = require("harness")

-- A patched dialog whose TestAndShow is `body`; returns the dialog, the status table and the real getter.
local function setup(body, sleepiness, percent)
	local function real() return sleepiness end
	local status = { get_last_sleep = real }
	local dialog = { UISleep = { TestAndShow = body, OnButtonSleep = body } }
	local mod = T.load_script("zzz_sleep_tiredness_threshold", {
		actor_status_sleep = status,
		ui_sleep_dialog = dialog,
		ui_mcm = { get = function() return percent end },
		printf = function() end,
	})
	mod.on_game_start()
	return dialog.UISleep, status, real
end

local function read_in_dialog(status)
	return function() return status.get_last_sleep() end
end

T.test("threshold decides the side of 5000 and the getter is restored", function()
	for _, case in ipairs({
		-- sleepiness, percent, sleep allowed
		{ 0, 0, true }, { 2999, 30, false }, { 3000, 30, true },
		{ 4999, 50, false }, { 5000, 50, true }, { 9999, 100, false }, { 10000, 100, true },
	}) do
		local status, ui, real
		ui, status, real = setup(function() return status.get_last_sleep() end, case[1], case[2])
		T.eq(ui.TestAndShow({}) >= 5000, case[3], case[1] .. " at " .. case[2] .. " %")
		T.eq(status.get_last_sleep, real)
	end
end)

T.test("an error after the read leaves the real getter", function()
	local status, ui, real
	ui, status, real = setup(function() status.get_last_sleep() error("boom") end, 100, 0)
	T.errors(function() ui.OnButtonSleep({}) end)
	T.eq(status.get_last_sleep, real)
end)

T.test("a method that never reads still restores and passes all results through", function()
	local ui, status, real = setup(function(_, a) return a, nil, 3 end, 100, 0)
	local a, b, c = ui.TestAndShow({}, true)
	T.eq(a, true)
	T.eq(b, nil)
	T.eq(c, 3)
	T.eq(status.get_last_sleep, real)
end)

return T.run()
