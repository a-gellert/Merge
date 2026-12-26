-- Automated checks of the v17 mechanics through the real modules.
-- usage: luajit tools/test_features.lua .      (exit code 1 when something fails)
local root = arg[1] or "."
package.path = root .. "/?.lua;" .. package.path

-- ---- Defold stubs ----
local V3 = {}
V3.__index = V3
local function v3(x, y, z)
	if type(x) == "table" then return setmetatable({ x = x.x, y = x.y, z = x.z or 0 }, V3) end
	return setmetatable({ x = x or 0, y = y or 0, z = z or 0 }, V3)
end
V3.__add = function(a, b) return v3(a.x + b.x, a.y + b.y, a.z + b.z) end
vmath = {
	vector3 = v3,
	vector4 = function(x, y, z, w) return { x = x or 0, y = y or 0, z = z or 0, w = w or 0 } end,
}
hash = function(s) return s end
local saved
local day_offset = 0
sys = {
	get_save_file = function() return "x" end,
	save = function(_, data) saved = data return true end,
	load = function() return saved or {} end,
	get_sys_info = function() return { language = "en" } end,
	get_config_int = function(key, d) return key == "merge.day_offset" and day_offset or d end,
	get_config_string = function(_, d) return d end,
}
math.randomseed(7)

local config = require("main.modules.config")
local levels = require("main.modules.levels")
local economy = require("main.modules.economy")
local grid = require("main.modules.grid")
local bs = require("main.modules.battle_state")
local cards = require("main.modules.cards")
local skins = require("main.modules.skins")
local daily = require("main.modules.daily")
local biomes = require("main.modules.biomes")
local talents = require("main.modules.talents")
local tutorial = require("main.modules.tutorial")
bs.set_revive_enabled(false)

local MELEE, ARCHER, GUARD = config.UNIT_MELEE, config.UNIT_ARCHER, config.UNIT_GUARD
local FLYER, SIEGE = config.UNIT_FLYER, config.UNIT_SIEGE
local passed, failed = 0, 0
local function check(name, ok, info)
	if ok then passed = passed + 1 else failed = failed + 1 end
	print((ok and "ok   " or "FAIL ") .. name .. (info and ("  [" .. tostring(info) .. "]") or ""))
end

-- Clean army on the given level: list of { type, tier, row, col }
local function field(level, list)
	for i = #bs.get_player_squads(), 1, -1 do bs.sell_squad(bs.get_player_squads()[i]) end
	for _, c in ipairs({ unpack(bs.get_crates()) }) do bs.open_crate(c) end
	for _, c in ipairs({ unpack(bs.get_cards()) }) do bs.sell_card(c) end
	saved.level, saved.max_level, saved.player_squads = level, math.max(level, saved.max_level or 1), {}
	saved.guard_gift, saved.pending_victory = true, false
	for _, s in ipairs(list) do
		table.insert(saved.player_squads, { unit_type = s[1], tier = s[2], row = s[3], col = s[4] })
	end
	bs.load_game()
	bs.start_level(level, false, true)
end

local function fight(limit, on_tick)
	local t = 0
	while bs.get_phase() == config.PHASE_BATTLE and t < (limit or 150) do
		bs.update_battle(1 / 30)
		if on_tick then on_tick(t) end
		t = t + 1 / 30
	end
	return bs.get_last_result(), t
end

-- ---- Campaign data ----
bs.start_level(1)
tutorial.set_completed(true)
local seen, bad = {}, 0
for l = 1, 600 do
	local d = levels.get_level(l)
	local cells, giants = {}, 0
	for _, e in ipairs(d.enemies) do
		local k = e.row * 10 + e.col
		if cells[k] or e.tier < 1 then bad = bad + 1 end
		cells[k] = true
		seen[e.unit_type] = seen[e.unit_type] or l
		if e.is_boss then giants = giants + 1 end
	end
	if giants ~= ((d.is_boss or d.is_mini_boss) and 1 or 0) then bad = bad + 1 end
end
check("600 levels: unique cells, one giant per boss level", bad == 0, bad)
check("special enemies arrive one at a time", seen[FLYER] == 9 and seen[SIEGE] == 12 and seen[GUARD] == 17,
	string.format("flyer L%d siege L%d wall L%d", seen[FLYER], seen[SIEGE], seen[GUARD]))
check("land changes every 5 levels", biomes.get(5).id == "meadow" and biomes.get(6).id == "desert"
	and biomes.get(30).id == "ash" and biomes.get(31).id == "meadow" and biomes.get_world(31) == 2)

-- ---- Unlocks ----
field(5, { { MELEE, 3, 4, 2 } })
saved.max_level = 5
bs.load_game()
check("shieldbearers are locked before L6", not bs.is_unit_unlocked(GUARD) and not bs.buy_unit(GUARD))
saved.guard_gift, saved.level, saved.max_level = false, 6, 6
bs.load_game()
bs.start_level(6)
local gift = 0
for _, sq in ipairs(bs.get_player_squads()) do if sq.unit_type == GUARD then gift = gift + 1 end end
check("L6 unlocks shieldbearers and gives one squad", bs.is_unit_unlocked(GUARD) and gift == 1)
check("the new unit is announced", bs.pop_tip() == "guard")
bs.start_level(6, true)
gift = 0
for _, sq in ipairs(bs.get_player_squads()) do if sq.unit_type == GUARD then gift = gift + 1 end end
check("the gift is given once", gift == 1)
economy.set_coins(1e9)
local ok, sq = bs.buy_unit(GUARD)
check("shieldbearers can be bought and stand in front", ok and sq.row == 4, sq and sq.row)
economy.set_coins(0)

-- ---- Power preview ----
field(20, { { MELEE, 5, 4, 2 }, { MELEE, 5, 4, 3 }, { ARCHER, 4, 1, 2 } })
local before, gain = bs.get_player_power(), bs.get_merge_power_gain()
bs.auto_merge()
local real = bs.get_player_power() - before
check("merge button shows the real gain", math.abs(real - gain * config.ROW_ROLE_POWER) < 0.5, string.format("%.1f vs %.1f", gain, real))
local now, after = bs.get_talent_power_preview("melee")
economy.set_coins(1e6)
talents.upgrade("melee", 1e6)
bs.refresh_player_stats()
check("talent preview shows the real gain", math.abs(bs.get_player_power() - after) < 0.5 and after > now,
	string.format("%.0f -> %.0f, real %.0f", now, after, bs.get_player_power()))
talents.reset()

-- ---- Row roles ----
field(20, { { ARCHER, 5, 1, 2 }, { ARCHER, 5, 2, 2 }, { MELEE, 5, 4, 1 }, { MELEE, 5, 3, 1 } })
bs.start_battle()
local by = {}
for _, s in ipairs(bs.get_player_squads()) do by[s.unit_type .. s.row] = s end
check("archers in the back row shoot 35% farther", math.abs(by.archer1.attack_range / by.archer2.attack_range - 1.35) < 0.001)
check("the front row takes 15% less damage", by.melee4.armor == 0.85 and by.melee3.armor == 1)
fight()

-- ---- Matchups: average over many battles, both armies fixed ----
-- Score of a battle: share of the player's HP left minus share of the enemy's HP left
local function win_rate(level, list, n, tune)
	local score = 0
	for _ = 1, n do
		field(level, list)
		if tune then tune() end
		bs.start_battle()
		local _, p0, e0 = bs.get_forces_ratio()
		local last = 0
		fight(150, function()
			if bs.get_phase() == config.PHASE_BATTLE then
				local _, p, e = bs.get_forces_ratio()
				last = p / p0 - e / e0
			end
		end)
		score = score + last
	end
	return score / n
end
-- Replaces the enemy army with n squads of one type, power scaled by k
local function enemies(unit_type, n, tier, k)
	return function()
		local list = bs.get_enemy_squads()
		for i = #list, n + 1, -1 do list[i] = nil end
		for i = 1, n do
			local e = list[i]
			e.row = (unit_type == SIEGE or unit_type == ARCHER) and 4 or 1
			e.home_pos = grid.get_cell_pos(config.TEAM_ENEMY, e.row, i)
			local st = config.get_squad_stats(unit_type, tier)
			e.unit_type, e.tier, e.is_boss, e.boss_variant = unit_type, tier, nil, nil
			e.max_hp, e.hp, e.damage = st.max_hp * k, st.max_hp * k, st.damage * k
			e.attack_interval, e.speed, e.miss_radius = st.attack_interval, st.speed, st.miss_radius
			e.unit_count, e.alive_units = #e.sub_units, #e.sub_units
			e.per_unit_damage = e.damage / #e.sub_units
		end
	end
end

local clump = win_rate(20, { { MELEE, 6, 4, 2 }, { MELEE, 6, 4, 3 }, { MELEE, 6, 3, 2 }, { MELEE, 6, 3, 3 } }, 30, enemies(SIEGE, 4, 6, 1.3))
local spread = win_rate(20, { { MELEE, 6, 4, 1 }, { MELEE, 6, 3, 2 }, { MELEE, 6, 4, 3 }, { MELEE, 6, 3, 4 } }, 30, enemies(SIEGE, 4, 6, 1.3))
check("mortars: a checkerboard beats a clump", spread > clump + 0.03, string.format("forces left %.2f vs %.2f", spread, clump))

local swords = win_rate(20, { { MELEE, 6, 4, 2 }, { MELEE, 6, 4, 3 }, { MELEE, 6, 3, 2 } }, 30, enemies(FLYER, 3, 6, 1))
local bows = win_rate(20, { { MELEE, 6, 4, 2 }, { ARCHER, 6, 1, 2 }, { ARCHER, 6, 1, 3 }, { ARCHER, 6, 2, 2 } }, 30, enemies(FLYER, 3, 6, 1))
check("flyers: archers beat swordsmen of the same power", bows > swords, string.format("%.2f vs %.2f", bows, swords))
local bare = win_rate(20, { { GUARD, 6, 4, 2 }, { ARCHER, 6, 1, 2 }, { ARCHER, 6, 1, 3 } }, 30, enemies(FLYER, 3, 6, 1.3))
local cover = win_rate(20, { { GUARD, 6, 1, 1 }, { ARCHER, 6, 2, 2 }, { ARCHER, 6, 2, 3 } }, 30, enemies(FLYER, 3, 6, 1.3))
check("flyers: a shieldbearer in the back row covers the archers", cover > bare, string.format("%.2f vs %.2f", cover, bare))

local wall_bows = win_rate(20, { { ARCHER, 6, 1, 1 }, { ARCHER, 6, 1, 2 }, { ARCHER, 6, 1, 3 }, { ARCHER, 6, 1, 4 } }, 30, enemies(GUARD, 3, 5, 1))
local wall_swords = win_rate(20, { { MELEE, 6, 4, 1 }, { MELEE, 6, 4, 2 }, { ARCHER, 6, 1, 3 } }, 30, enemies(GUARD, 3, 5, 1))
check("shield wall: swordsmen beat archers", wall_swords > wall_bows, string.format("%.2f vs %.2f", wall_swords, wall_bows))

local shot = { { GUARD, 6, 4, 2 }, { ARCHER, 6, 1, 2 }, { ARCHER, 6, 1, 3 } }
local with_guard = win_rate(20, shot, 30, enemies(ARCHER, 4, 6, 1))
shot[1] = { MELEE, 6, 4, 2 }
local with_melee = win_rate(20, shot, 30, enemies(ARCHER, 4, 6, 1))
print(string.format("     info: vs archers, shieldbearer in front %.2f, swordsman in front %.2f", with_guard, with_melee))

-- ---- Boss slam ----
local army = { { MELEE, 7, 4, 1 }, { MELEE, 7, 4, 2 }, { MELEE, 7, 4, 3 }, { GUARD, 7, 3, 2 }, { ARCHER, 7, 1, 2 } }
local events = {}
bs.set_view_handlers({ play_effect = function(name) events[name] = (events[name] or 0) + 1 end })
field(20, army)
local boss = bs.get_enemy_squads()[1]
check("boss squad is one giant with escorts", boss.is_boss and boss.unit_count == 7 and #boss.sub_units == 7)
bs.start_battle()
fight()
check("boss winds up and slams", (events.slam_warn or 0) >= 1 and (events.slam or 0) >= 1, events.slam)
events = {}
field(20, army)
bs.start_battle()
fight(150, function(t)
	if bs.get_slam() and math.floor(t * 30) % 4 == 0 then bs.tap_battle_drum(v3(200, 400, 0)) end
end)
check("fast taps break the slam", (events.slam_break or 0) >= 1 and (events.slam or 0) == 0, events.slam_break)

-- ---- Skins ----
skins.reset()
check("ad skin unlocks after its number of views", not bs.add_skin_ad("viking") and bs.add_skin_ad("viking") and skins.get_equipped() == "viking")
check("locked skin can not be worn", not bs.equip_skin("royal") and skins.get_equipped() == "viking")
check("next offer skips owned skins", skins.get_next_offer() == "ninja")
field(20, army)
check("skins survive save and load", skins.is_owned("viking") and skins.get_equipped() == "viking")
events = {}
local pow = bs.get_player_power()
bs.equip_skin("base")
check("skins never change power", bs.get_player_power() == pow)
field(10, { { MELEE, 12, 4, 2 }, { ARCHER, 12, 1, 2 } })
bs.start_battle()
fight()
check("a chapter boss win offers a skin", bs.get_current_level() == 11 and bs.get_skin_offer() == "ninja", bs.get_skin_offer())
bs.unlock_skin("ninja")
check("accepted offer is gone and worn", bs.get_skin_offer() == nil and skins.get_equipped() == "ninja")

-- ---- Daily ----
daily.reset()
local got = {}
for d = 1, 7 do
	day_offset = d
	field(20, { { MELEE, 7, 4, 2 }, { ARCHER, 7, 1, 2 } })
	local kind, id = bs.claim_login()
	got[d] = id or kind
	if bs.claim_login() then got[d] = "twice" end
end
check("7-day streak gives skins on days 3 and 7", table.concat(got, ",") == "coins,crate,frost,coins,crate,coins,royal", table.concat(got, ","))
day_offset = 10
daily.refresh()
check("a missed day restarts the streak", daily.get_streak() == 1)
day_offset = 5
check("a clock moved back changes nothing", not daily.refresh() and daily.get_streak() == 1)
day_offset = 0
local t0 = daily.today()
local dt = os.date("*t")
check("calendar day is right", t0 == math.floor((os.time({ year = dt.year, month = dt.month, day = dt.day, hour = 12, isdst = false }) - os.time({ year = 1970, month = 1, day = 2, hour = 12, isdst = false })) / 86400 + 0.5) + 1, t0)

for d = 20, 21 do
	day_offset = d
	field(20, { { MELEE, 11, 4, 2 }, { ARCHER, 11, 1, 2 }, { GUARD, 11, 4, 3 } })
	local banned = daily.get_banned_unit()
	local e_before = bs.get_enemy_squads()[1].max_hp
	check("challenge starts without " .. banned, bs.start_challenge() and bs.get_enemy_squads()[1].max_hp < e_before)
	local fought = 0
	for _, s in ipairs(bs.get_player_squads()) do
		if s.unit_type == banned and s.is_alive then fought = fought + 1 end
	end
	check("the banned squads stay out", fought == 0)
	fight()
	check("a win completes the challenge", daily.is_challenge_done() and bs.get_current_level() == 21)
	local home = 0
	for _, s in ipairs(bs.get_player_squads()) do if s.is_alive then home = home + 1 end end
	check("the whole army is back afterwards", home == 3, home)
	local crates = #bs.get_crates()
	check("the reward is a golden crate, once", bs.claim_challenge() and #bs.get_crates() == crates + 1 and not bs.claim_challenge())
	check("no second challenge the same day", not bs.start_challenge())
end
day_offset = 0

-- ---- Old saves ----
saved = { version = 2, level = 42, coins = 500, best_tier = 14, tutorial_done = true, talents = { melee = 3 },
	player_squads = { { unit_type = MELEE, tier = 13, row = 4, col = 2 }, { unit_type = ARCHER, tier = 12, row = 1, col = 2 } } }
local loaded = bs.load_game()
bs.start_level(bs.get_current_level(), false, true)
check("a v16 save loads: progress kept, new fields default", loaded and bs.get_current_level() == 42
	and #bs.get_player_squads() == 3 and skins.get_equipped() == "base" and talents.get_level("melee") == 3, #bs.get_player_squads())

print(string.format("%d passed, %d failed", passed, failed))
os.exit(failed == 0 and 0 or 1)
