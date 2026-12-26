-- Procedural campaign with a two-level "Sawtooth" difficulty curve.
-- Full design notes and the tuning table: docs/KNOWLEDGE_BASE.md
local config = require("main.modules.config")

local M = {}

local MELEE = config.UNIT_MELEE
local ARCHER = config.UNIT_ARCHER
local GUARD = config.UNIT_GUARD
local FLYER = config.UNIT_FLYER
local SIEGE = config.UNIT_SIEGE

-- Traits: some levels bring a squad type that asks for a different formation.
-- flyer: dives at the rear row  -> archers, or a shieldbearer in the back
-- siege: splashes neighbours    -> leave gaps between squads, swordsmen
-- wall:  shields halve arrows   -> swordsmen
-- Steps 1 and 6 stay plain (relief after a boss).
M.TRAIT_FLYER = "flyer"
M.TRAIT_SIEGE = "siege"
M.TRAIT_WALL = "wall"
M.TRAIT_START = { flyer = 9, siege = 12, wall = 17 } -- one new enemy at a time
M.TRAIT_BOSS_START = 20 -- from here bosses bring special squads too
local STEP_TRAITS = {
	[2] = M.TRAIT_SIEGE, [3] = M.TRAIT_WALL, [4] = M.TRAIT_FLYER,
	[7] = M.TRAIT_WALL, [8] = M.TRAIT_SIEGE, [9] = M.TRAIT_FLYER,
}
local BOSS_TRAITS = { M.TRAIT_FLYER, M.TRAIT_SIEGE, M.TRAIT_WALL }

M.CHAPTER_SIZE = 10
M.CAMPAIGN_LEVELS = 300 -- ~4 hours of content at human pace, endless after that

-- Expected top tier of a player who merges reasonably (smooth baseline).
-- Fast early climb (T1 -> T5 in ~10 levels), then a steady ~1 tier / 10 levels.
M.CURVE_A = 2.6
M.CURVE_B = 4.0
M.CURVE_C = 0.115

-- Sawtooth multipliers on enemy power, by step inside a 10-level chapter:
-- relief -> climb -> pre-boss breather (4) -> mini-boss (5) -> relief (6) ->
-- climb -> pre-boss breather (9) -> chapter boss (10).
--
-- Poki analytics showed that a climb immediately followed by a boss created a
-- "double spike" (L14 -> 64.9% defeats, L15 -> 56.9%, then players left).
-- Bosses themselves work (98-100% of players eventually beat them), so the
-- fix is a valley before every peak: steps 4 and 9 are now easier than step 3/8.
-- The teeth get sharper with every chapter (amplitude 50% in ch.1 -> 100% from ch.3).
M.SAWTOOTH = { 0.78, 0.86, 0.93, 1.00, 1.14, 0.90, 1.00, 1.07, 1.14, 1.32 }

-- Keep constant = 1.0 (8 Nov curve: tension builds into every boss without artificial valleys)
M.PRE_BOSS_INCOME_MULT = 1.0

-- Enemy power in "army units" (how many top-tier squads the player should field).
-- Early armies are small, so the factor ramps in over the first 50 levels.
M.ARMY_FACTOR = 3.6
M.ARMY_RAMP_LEVELS = 50
M.ARMY_RAMP_START = 0.42
M.ARMY_RAMP_POW = 1.6

-- Late-game ramp disabled to preserve exact 8 Nov curve
M.LATE_RAMP_START = 100
M.LATE_RAMP_LEVELS = 200
M.LATE_RAMP_MAX = 0.0
M.LATE_RAMP_POW = 1.15

-- Coins a level pays out, in "shop purchases" at the expected shop tier
M.INCOME_EARLY = 5.0
M.INCOME_LATE = 2.6

function M.target_tier(level)
	return 1 + M.CURVE_A * math.log(1 + level / M.CURVE_B) + M.CURVE_C * level
end

function M.get_chapter(level)
	return math.floor((level - 1) / M.CHAPTER_SIZE) + 1
end

function M.get_step(level)
	return (level - 1) % M.CHAPTER_SIZE + 1
end

function M.is_boss(level)
	return M.get_step(level) == M.CHAPTER_SIZE
end

function M.is_mini_boss(level)
	return M.get_step(level) == 5
end

-- Steps 4 and 9 are the calm before the storm: a valley in the sawtooth.
function M.is_pre_boss(level)
	local step = M.get_step(level)
	return step == 4 or step == 9
end

function M.get_trait(level)
	if M.is_boss(level) or M.is_mini_boss(level) then
		if level < M.TRAIT_BOSS_START then return nil end
		return BOSS_TRAITS[math.floor(level / 5) % #BOSS_TRAITS + 1]
	end
	local trait = STEP_TRAITS[M.get_step(level)]
	if trait and level >= M.TRAIT_START[trait] then return trait end
	return nil
end

function M.get_boss_variant(level)
	return math.floor((level - 1) / 5) % 5 + 1
end

-- Distance (in levels) to the next peak and whether that peak is the chapter
-- boss. Used by the HUD to show "next boss in N".
function M.get_next_peak(level)
	local step = M.get_step(level)
	if step >= 10 then return 0, true end
	if step >= 5 then return 10 - step, true end
	return 5 - step, false
end

function M.get_difficulty(level)
	local amp = math.min(1, 0.5 + 0.25 * (M.get_chapter(level) - 1))
	return 1 + (M.SAWTOOTH[M.get_step(level)] - 1) * amp
end

-- Price of one shop squad at the shop tier we expect on this level
function M.expected_unit_price(level)
	local shop_tier = math.max(1, math.floor(M.target_tier(level)) - config.SHOP_GAP)
	return config.PRICE_BASE * config.get_tier_value(shop_tier)
end

function M.get_income(level)
	local k = math.min(1, (level - 1) / 25)
	local units = M.INCOME_EARLY + (M.INCOME_LATE - M.INCOME_EARLY) * k
	local mult = M.get_difficulty(level) -- bosses pay more
	return math.floor(M.expected_unit_price(level) * units * mult + 0.5)
end

-- Formation templates: cell priority orders. Melee fill the front rows first,
-- archers the back rows. Each list contains all 16 cells and cells are picked
-- uniquely, so the generator never indexes past a short template when one role
-- fields more than 8 squads (the old 8-entry lists could go nil).
local SLOTS_FRONT = {
	{ 1, 2 }, { 1, 3 }, { 2, 2 }, { 2, 3 }, { 1, 1 }, { 1, 4 }, { 2, 1 }, { 2, 4 },
	{ 3, 2 }, { 3, 3 }, { 3, 1 }, { 3, 4 }, { 4, 2 }, { 4, 3 }, { 4, 1 }, { 4, 4 },
}
local SLOTS_BACK = {
	{ 4, 2 }, { 4, 3 }, { 3, 2 }, { 3, 3 }, { 4, 1 }, { 4, 4 }, { 3, 1 }, { 3, 4 },
	{ 2, 2 }, { 2, 3 }, { 2, 1 }, { 2, 4 }, { 1, 2 }, { 1, 3 }, { 1, 1 }, { 1, 4 },
}

-- Flyers start on the wings of the second and third rows
local SLOTS_WING = {
	{ 2, 1 }, { 2, 4 }, { 3, 1 }, { 3, 4 }, { 2, 2 }, { 2, 3 }, { 3, 2 }, { 3, 3 },
	{ 4, 1 }, { 4, 4 }, { 4, 2 }, { 4, 3 }, { 1, 1 }, { 1, 4 }, { 1, 2 }, { 1, 3 },
}

-- Small deterministic RNG so a level always looks the same
local function rng(seed)
	local s = seed % 2147483647
	if s <= 0 then s = s + 2147483646 end
	return function()
		s = (s * 16807) % 2147483647
		return (s - 1) / 2147483646
	end
end

local function tier_for_power(unit_type, power)
	local p1 = config.get_squad_power(unit_type, 1)
	local t = 1 + math.log(math.max(power, 1e-9) / p1) / math.log(config.TIER_GROWTH)
	return math.max(1, math.min(config.MAX_TIER, math.floor(t + 0.5)))
end

-- Total enemy power budget for a level (before pity reduction)
function M.get_enemy_budget(level)
	local t = M.target_tier(level)
	local top_power = config.get_squad_power(MELEE, 1) * config.TIER_GROWTH ^ (t - 1)
	local ramp = M.ARMY_RAMP_START + (1 - M.ARMY_RAMP_START) * math.min(1, (level - 1) / M.ARMY_RAMP_LEVELS) ^ M.ARMY_RAMP_POW
	return top_power * M.ARMY_FACTOR * ramp * M.get_difficulty(level)
end

local HANDMADE = {
	-- Tutorial: 2 tiny melee vs player's merged T2 + archer
	[1] = {
		enemies = {
			{ row = 1, col = 2, unit_type = MELEE, tier = 1 },
			{ row = 1, col = 3, unit_type = MELEE, tier = 1 },
		},
		initial_player = {
			{ row = 4, col = 2, unit_type = MELEE, tier = 1 },
			{ row = 1, col = 2, unit_type = ARCHER, tier = 1 },
		},
	},
	[2] = {
		enemies = {
			{ row = 1, col = 2, unit_type = MELEE, tier = 2 },
			{ row = 1, col = 3, unit_type = MELEE, tier = 1 },
			{ row = 3, col = 2, unit_type = ARCHER, tier = 1 },
		},
	},
}

local function build_enemies(level)
	local r = rng(level * 7919 + 13)
	local budget = M.get_enemy_budget(level)
	local boss = M.is_boss(level) or M.is_mini_boss(level)

	-- Crowd grows with progress: 3 squads early, up to 10 late
	local count = math.min(10, 3 + math.floor(level / 5))
	if M.get_step(level) == 1 then count = math.max(3, count - 1) end

	-- Archer share wobbles per level for variety (25%..45%)
	local archer_share = 0.25 + r() * 0.2
	local n_archers = math.max(1, math.floor(count * archer_share + 0.5))
	if level <= 3 then n_archers = 1 end
	local n_melee = count - n_archers

	-- The trait replaces part of the army, the total budget stays the same
	local trait = M.get_trait(level)
	local n_flyers, n_siege, n_guards = 0, 0, 0
	if trait == M.TRAIT_FLYER then
		n_flyers = math.max(1, math.min(4, math.floor(count * (boss and 0.2 or 0.4) + 0.5)))
		n_archers = math.max(1, n_archers - math.floor(n_flyers / 2))
		n_melee = count - n_archers - n_flyers
	elseif trait == M.TRAIT_SIEGE then
		n_siege = (boss or count < 7) and 1 or 2
		n_archers = math.max(1, n_archers - n_siege)
		n_melee = count - n_archers - n_siege
	elseif trait == M.TRAIT_WALL then
		n_guards = math.max(1, math.min(4, math.floor(n_melee * (boss and 0.15 or 0.5) + 0.5)))
		n_melee = n_melee - n_guards
	end

	-- Greedy unique cell allocation: front slots can spill into the back rows
	-- and vice versa when a role has more than 8 squads.
	local used_cells = {}
	local function take_cell(order)
		for i = 1, #order do
			local cell = order[i]
			local key = cell[1] * config.GRID_COLS + cell[2]
			if not used_cells[key] then
				used_cells[key] = true
				return cell
			end
		end
		return { 1, 1 }
	end

	local slots = {}
	local function add_slots(n, unit_type, order, weight)
		for _ = 1, n do
			table.insert(slots, { unit_type = unit_type, weight = weight, cell = take_cell(order) })
		end
	end
	if boss then -- always slot 1, in the middle of the front row
		add_slots(1, MELEE, SLOTS_FRONT, M.is_boss(level) and 4.0 or 2.6)
		n_melee = n_melee - 1
		slots[1].is_boss = true
		slots[1].boss_variant = M.get_boss_variant(level)
	end
	add_slots(n_guards, GUARD, SLOTS_FRONT, boss and 0.5 or 0.7)
	for i = 1, n_melee do
		add_slots(1, MELEE, SLOTS_FRONT, (i <= (boss and 1 or 2)) and 1.3 or 1.0)
	end
	add_slots(n_siege, SIEGE, SLOTS_BACK, 1.0)
	add_slots(n_archers, ARCHER, SLOTS_BACK, 0.9)
	add_slots(n_flyers, FLYER, SLOTS_WING, 0.9)

	local total_w = 0
	for _, s in ipairs(slots) do total_w = total_w + s.weight end

	-- Spread the budget; carry rounding error into the next slot
	local enemies = {}
	local carry = 0
	for _, s in ipairs(slots) do
		-- carry never starves a slot below 45% of its share (no stray T1 among T16s)
		local share = budget * s.weight / total_w
		local want = math.max(share * 0.45, share + carry)
		local tier = tier_for_power(s.unit_type, want)
		local got = config.get_squad_power(s.unit_type, tier)
		carry = want - got
		table.insert(enemies, {
			row = s.cell[1], col = s.cell[2],
			unit_type = s.unit_type, tier = tier, is_boss = s.is_boss, boss_variant = s.boss_variant,
		})
	end
	return enemies
end

function M.get_level(level_num)
	local data = HANDMADE[level_num]
	local enemies = data and data.enemies or build_enemies(level_num)
	return {
		enemies = enemies,
		initial_player = data and data.initial_player,
		income = M.get_income(level_num),
		is_boss = M.is_boss(level_num),
		is_mini_boss = M.is_mini_boss(level_num),
		is_pre_boss = M.is_pre_boss(level_num),
		trait = M.get_trait(level_num),
		chapter = M.get_chapter(level_num),
		step = M.get_step(level_num),
	}
end

return M
