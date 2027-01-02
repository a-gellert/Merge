local root = arg and arg[1] or "."
package.path = root .. "/?.lua;" .. root .. "/?/init.lua;" .. package.path

local passed, failed = 0, 0
local function check(name, cond, extra)
	if cond then
		passed = passed + 1
		print("ok   " .. name)
	else
		failed = failed + 1
		print("FAIL " .. name .. (extra and ("  [" .. tostring(extra) .. "]") or ""))
	end
end

local function fresh()
	package.loaded["main.modules.poki"] = nil
	package.loaded["main.modules.sound"] = nil
	local log = {}
	local sdk = {
		COMMERCIAL_BREAK_SUCCESS = 1, COMMERCIAL_BREAK_START = 2,
		REWARDED_BREAK_ERROR = 0, REWARDED_BREAK_SUCCESS = 1, REWARDED_BREAK_START = 2,
		log = log,
		gameplay_start = function() log[#log + 1] = "start" end,
		gameplay_stop = function() log[#log + 1] = "stop" end,
		measure = function(c, w, a) log[#log + 1] = "measure:" .. tostring(c) .. "/" .. tostring(w) .. "/" .. tostring(a) end,
		get_url_param = function() return nil end,
	}
	function sdk.commercial_break(cb)
		log[#log + 1] = "commercial_request"
		sdk.commercial_cb = cb
	end
	function sdk.rewarded_break(size, cb)
		log[#log + 1] = "rewarded_request:" .. tostring(size)
		sdk.rewarded_cb = cb
	end
	_G.poki_sdk = sdk
	local poki = require("main.modules.poki")
	return poki, sdk, log
end

local function count(log, item)
	local n = 0
	for _, v in ipairs(log) do if v == item then n = n + 1 end end
	return n
end

-- 1. gameplay_start / gameplay_stop transitions
do
	local poki, sdk, log = fresh()
	poki.on_player_input()
	poki.on_player_input()
	check("first input starts gameplay once", count(log, "start") == 1)
	poki.gameplay_stop()
	poki.gameplay_stop()
	check("gameplay stop is sent once", count(log, "stop") == 1)
	poki.on_player_input()
	check("input after stop starts gameplay again", count(log, "start") == 2)
end

-- 2. focus loss / gain
do
	local poki, sdk, log = fresh()
	poki.on_focus_gained()
	check("focus gained at startup does not start gameplay", count(log, "start") == 0)
	poki.on_player_input()
	poki.on_focus_lost()
	check("focus loss stops active gameplay", count(log, "stop") == 1)
	poki.on_focus_gained()
	check("focus gain resumes active gameplay", count(log, "start") == 2)
	poki.gameplay_stop()
	poki.on_focus_lost()
	poki.on_focus_gained()
	check("focus loss while inactive does nothing", count(log, "stop") == 2 and count(log, "start") == 2)

	-- finishing a level while unfocused must not resurrect gameplay on focus gain
	poki.on_player_input()
	poki.on_focus_lost()
	poki.gameplay_stop() -- finish_battle while blur still pending
	poki.on_focus_gained()
	check("focus gain after battle finish does not resume", count(log, "start") == 3)
end

-- 3. interstitial cadence and callback flow
do
	local poki, sdk, log = fresh()
	check("interstitial enabled by default", poki.is_interstitial_enabled() == true)
	local completed = 0
	for i = 1, 4 do
		poki.level_break(function() completed = completed + 1 end)
	end
	check("no commercial before round 5", count(log, "commercial_request") == 0 and completed == 4)
	poki.on_player_input()
	poki.level_break(function() completed = completed + 1 end)
	check("commercial requested on round 5", count(log, "commercial_request") == 1 and completed == 4)
	check("ad active blocks input state right after request", poki.is_ad_active() == true)
	poki.measure("level", "1", "start")
	check("measure suppressed while ad pending", count(log, "measure:level/1/start") == 0)
	sdk.commercial_cb(nil, sdk.COMMERCIAL_BREAK_START)
	check("ad stays active on START", poki.is_ad_active() == true)
	sdk.commercial_cb(nil, sdk.COMMERCIAL_BREAK_SUCCESS)
	check("ad ends on SUCCESS", poki.is_ad_active() == false)
	check("game continues once on final status", completed == 5)
	sdk.commercial_cb(nil, sdk.COMMERCIAL_BREAK_SUCCESS)
	check("duplicate final callback ignored", completed == 5)
	poki.gameplay_stop()
	for i = 1, 4 do poki.level_break(function() completed = completed + 1 end) end
	check("no commercial on rounds 6-9", count(log, "commercial_request") == 1)
	poki.level_break(function() completed = completed + 1 end)
	check("second commercial on round 10", count(log, "commercial_request") == 2)
	sdk.commercial_cb(nil, sdk.COMMERCIAL_BREAK_SUCCESS)
end

-- 4. interstitial disabled
do
	local poki, sdk, log = fresh()
	poki.set_interstitial_enabled(false)
	local completed = 0
	for i = 1, 12 do
		poki.level_break(function() completed = completed + 1 end)
	end
	check("disabled interstitial never requests an ad", count(log, "commercial_request") == 0 and completed == 12)
	poki.set_interstitial_enabled(true)
end

-- 5. rewarded success / error / duplicate final statuses
do
	local poki, sdk, log = fresh()
	local results = {}
	poki.on_player_input()
	poki.rewarded_break("small", function(ok) results[#results + 1] = ok end)
	check("rewarded requested with size", log[#log] == "rewarded_request:small")
	check("rewarded stops gameplay and marks ad active", count(log, "stop") == 1 and poki.is_ad_active())
	sdk.rewarded_cb(nil, sdk.REWARDED_BREAK_START)
	check("rewarded START keeps ad active", poki.is_ad_active())
	sdk.rewarded_cb(nil, sdk.REWARDED_BREAK_SUCCESS)
	sdk.rewarded_cb(nil, sdk.REWARDED_BREAK_SUCCESS)
	sdk.rewarded_cb(nil, sdk.REWARDED_BREAK_ERROR)
	check("reward granted once on SUCCESS", #results == 1 and results[1] == true)
	check("ad inactive after reward", not poki.is_ad_active())

	results = {}
	poki.rewarded_break("medium", function(ok) results[#results + 1] = ok end)
	sdk.rewarded_cb(nil, sdk.REWARDED_BREAK_ERROR)
	check("no reward on ERROR", #results == 1 and results[1] == false)
	check("ad inactive after ERROR", not poki.is_ad_active())
end

-- 6. shared pending state prevents overlapping ad requests
do
	local poki, sdk, log = fresh()
	local first, second, commercial = {}, {}, {}
	poki.rewarded_break("small", function(ok) first[#first + 1] = ok end)
	poki.rewarded_break("small", function(ok) second[#second + 1] = ok end)
	check("second rewarded request rejected while ad pending", count(log, "rewarded_request:small") == 1 and #second == 1 and second[1] == false)
	poki.commercial_break(function() commercial[#commercial + 1] = true end)
	check("commercial request ignored while ad pending", count(log, "commercial_request") == 0 and #commercial == 0)
	-- input during ad does not start gameplay
	poki.on_player_input()
	check("input during ad does not start gameplay", count(log, "start") == 0)
	sdk.rewarded_cb(nil, sdk.REWARDED_BREAK_SUCCESS)
	check("first rewarded still resolves normally", #first == 1 and first[1] == true and not poki.is_ad_active())
end

-- 7. rewarded success resets the interstitial counter
do
	local poki, sdk, log = fresh()
	local completed = 0
	for i = 1, 4 do poki.level_break(function() completed = completed + 1 end) end
	poki.rewarded_break("small", function() end)
	sdk.rewarded_cb(nil, sdk.REWARDED_BREAK_SUCCESS)
	poki.level_break(function() completed = completed + 1 end)
	check("no commercial immediately after rewarded break", count(log, "commercial_request") == 0 and completed == 5)
	for i = 1, 4 do poki.level_break(function() completed = completed + 1 end) end
	poki.level_break(function() completed = completed + 1 end)
	check("commercial returns 5 rounds after rewarded", count(log, "commercial_request") == 1)
	sdk.commercial_cb(nil, sdk.COMMERCIAL_BREAK_SUCCESS)
end

-- 8. no SDK (native): no-ops and immediate continuations
do
	package.loaded["main.modules.poki"] = nil
	package.loaded["main.modules.sound"] = nil
	_G.poki_sdk = nil
	local poki = require("main.modules.poki")
	local completed, reward = 0, nil
	for i = 1, 6 do poki.level_break(function() completed = completed + 1 end) end
	check("no-sdk level_break continues immediately", completed == 6)
	poki.rewarded_break("small", function(ok) reward = ok end)
	check("no-sdk rewarded grants immediately", reward == true)
	poki.on_player_input()
	poki.gameplay_stop()
	check("no-sdk calls do not fail", poki.is_ad_active() == false)
end

print(string.format("%d passed, %d failed", passed, failed))
if failed > 0 then os.exit(1) end
