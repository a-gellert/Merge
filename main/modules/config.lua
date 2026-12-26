local M = {}

M.DISPLAY_WIDTH = 300
M.DISPLAY_HEIGHT = 600

-- Grid dimensions (4x4 for player at bottom, 4x4 for enemy at top)
M.GRID_COLS = 4
M.GRID_ROWS = 4
M.CELL_SIZE = 50
M.CELL_STEP = 56

-- X coordinates for columns 1..4 (world is centered around x = 200)
M.COL_X = { 116, 172, 228, 284 }

-- Y coordinates for Player rows 1..4 (bottom field, row 4 is front)
M.PLAYER_ROW_Y = { 112, 168, 224, 280 }

-- Y coordinates for Enemy rows 1..4 (top field, row 1 is front)
M.ENEMY_ROW_Y = { 364, 420, 476, 532 }

-- Teams
M.TEAM_PLAYER = "player"
M.TEAM_ENEMY = "enemy"

-- Unit types
M.UNIT_MELEE = "melee"
M.UNIT_ARCHER = "archer"
M.UNIT_GUARD = "guard" -- shieldbearer: soaks damage, halves arrows and shells
-- Enemy-only squads, each one asks for a different answer (see MATCHUPS)
M.UNIT_FLYER = "flyer" -- flies over the front line and dives at the rear row
M.UNIT_SIEGE = "siege" -- long-range mortar, shells splash into neighbours

M.PLAYER_UNITS = { M.UNIT_MELEE, M.UNIT_ARCHER, M.UNIT_GUARD }
M.GUARD_UNLOCK_LEVEL = 6 -- right after the first mini-boss

-- Battle phases
M.PHASE_PREP = "PREPARATION"
M.PHASE_BATTLE = "BATTLE"
M.PHASE_VICTORY = "VICTORY"
M.PHASE_DEFEAT = "DEFEAT"

-- =============================================================================
-- TIERS
-- Every merge multiplies squad HP and DMG by TIER_GROWTH (2.2x each), so one
-- merged squad is ~1.2x stronger than the two squads it was made from
-- (Lanchester: strength ~ HP*DPS -> 4.84 vs 4.0). Merging ALWAYS feels good.
-- =============================================================================
M.TIER_GROWTH = 2.2
M.MAX_TIER = 60

-- Warriors per squad by tier. Each count has its own readable formation shape:
-- 3 triangle, 5 dice, 7 hex-flower, 9+ phalanx blocks: a crowd from the very first squad.
M.UNIT_COUNTS = { 3, 5, 7, 9, 12, 16, 20, 25, 30, 36, 42 }
-- Special squads are fewer but bigger, so their silhouette reads at a glance
M.SPECIAL_COUNTS = {
	[M.UNIT_FLYER] = { 3, 3, 5, 5, 7, 7, 9, 9, 12, 12, 16 },
	[M.UNIT_SIEGE] = { 1, 1, 1, 3, 3, 3, 3, 5, 5, 5, 7 },
}
M.BOSS_ESCORTS = 6 -- a boss squad is one giant plus a ring of small escorts

-- Base squad stats at Tier 1 (squad totals, split between warriors)
M.UNIT_STATS = {
	[M.UNIT_MELEE] = {
		hp = 100,
		damage = 7.5,
		attack_interval = 0.65,
		attack_range = 30,
		speed = 80,
	},
	[M.UNIT_ARCHER] = {
		hp = 58,
		damage = 6.5,
		attack_interval = 0.9,
		attack_range = 175,
		speed = 62,
		miss_radius = 10,
	},
	[M.UNIT_GUARD] = {
		hp = 185,
		damage = 4.8,
		attack_interval = 0.8,
		attack_range = 30,
		speed = 74,
	},
	[M.UNIT_FLYER] = {
		hp = 72,
		damage = 7.2,
		attack_interval = 0.7,
		attack_range = 30,
		speed = 105,
	},
	[M.UNIT_SIEGE] = {
		hp = 62,
		damage = 14,
		attack_interval = 2.6,
		attack_range = 330,
		speed = 26,
	},
}

-- Damage multipliers attacker -> defender. Everything not listed is 1.
M.MATCHUPS = {
	[M.UNIT_ARCHER] = { [M.UNIT_FLYER] = 2.0, [M.UNIT_GUARD] = 0.65 },
	[M.UNIT_MELEE] = { [M.UNIT_FLYER] = 0.5, [M.UNIT_SIEGE] = 1.5 },
	[M.UNIT_GUARD] = { [M.UNIT_FLYER] = 0.8 },
	[M.UNIT_SIEGE] = { [M.UNIT_GUARD] = 0.5 },
}

function M.get_matchup(attacker, defender)
	local row = M.MATCHUPS[attacker]
	return row and row[defender] or 1
end

function M.is_frontline(unit_type)
	return unit_type == M.UNIT_MELEE or unit_type == M.UNIT_GUARD
end

-- Roles of the player's rows: archers shoot farther from the back row, melee
-- and shieldbearers take less damage when they start in the front row.
M.ROW_BACK = 1
M.ROW_FRONT = 4
M.BACK_ROW_RANGE = 1.35
M.FRONT_ROW_ARMOR = 0.85
M.ROW_ROLE_POWER = 1.08 -- how the power counter rewards a squad in its row

function M.has_row_role(unit_type, row)
	if unit_type == M.UNIT_ARCHER then return row == M.ROW_BACK end
	return M.is_frontline(unit_type) and row == M.ROW_FRONT
end

-- Mortar shells
M.SHELL_SPEED = 190
M.SHELL_SPLASH_RADIUS = 60 -- reaches the neighbour cell (56), not the diagonal one (79)
M.SHELL_SPLASH_MULT = 0.5

-- Boss slam: the boss stops, a red circle grows, then everyone inside is hit.
-- Fast taps during the wind-up break it and stun the boss.
M.SLAM_FIRST = 3.0       -- seconds of fighting before the first slam
M.SLAM_COOLDOWN = 5.5
M.SLAM_WINDUP = 1.5
M.SLAM_RADIUS = 76
M.SLAM_DAMAGE_TIME = 1.1 -- damage = this many seconds of the boss's own DPS
M.BOSS_DAMAGE = 0.7      -- the slam is part of the boss's budget, so its swings are weaker
M.SLAM_BREAK_TAPS = 6
M.SLAM_STUN = 1.2

-- Economy
M.START_COINS = 30
M.PRICE_BASE = 10          -- coins per Tier-1 "value unit" in the shop
M.PRICE_LEVEL_STEP = 1.18  -- each purchase inside one level costs +18%
M.SHOP_GAP = 3             -- shop sells tier = best_tier - SHOP_GAP
M.SHOP_LUCKY_CHANCE = 0.12 -- chance that a bought squad arrives +1 tier

-- Trash Bin (Sell Zone). layout.lua overrides the exact position per orientation.
M.TRASH_BIN_POS = vmath.vector3(200, 348, 0.6)
M.TRASH_BIN_RADIUS = 36

-- Projectiles
M.PROJECTILE_POOL_SIZE = 400
M.PROJECTILE_SPEED = 300
M.PROJECTILE_HIT_RADIUS = 20

-- Circle collision/separation constants
M.SQUAD_RADIUS = 18
M.REPEL_FORCE = 55

-- Arena bounds during battle
M.ARENA_MIN_X = 70
M.ARENA_MAX_X = 330
M.ARENA_MIN_Y = 90
M.ARENA_MAX_Y = 550

-- Visual palette
M.COLOR_OUTLINE = vmath.vector4(0.09, 0.10, 0.16, 1.0)
M.COLOR_PLAYER_MELEE = vmath.vector4(0.22, 0.62, 1.0, 1.0)  -- Azure
M.COLOR_PLAYER_ARCHER = vmath.vector4(0.20, 0.88, 0.62, 1.0) -- Mint
M.COLOR_PLAYER_GUARD = vmath.vector4(0.52, 0.50, 1.0, 1.0) -- Indigo
M.COLOR_PLAYER_ARROW = vmath.vector4(0.75, 0.95, 1.0, 1.0)
M.COLOR_ENEMY_MELEE = vmath.vector4(1.0, 0.30, 0.32, 1.0)   -- Candy red
M.COLOR_ENEMY_ARCHER = vmath.vector4(1.0, 0.62, 0.18, 1.0)  -- Sunset orange
M.COLOR_ENEMY_GUARD = vmath.vector4(0.88, 0.24, 0.46, 1.0)  -- Raspberry
M.COLOR_ENEMY_FLYER = vmath.vector4(0.84, 0.36, 0.92, 1.0)  -- Bat violet
M.COLOR_ENEMY_SIEGE = vmath.vector4(0.80, 0.42, 0.28, 1.0)  -- Rusty iron
M.COLOR_ENEMY_ARROW = vmath.vector4(1.0, 0.85, 0.65, 1.0)

-- Distinct boss tints per boss variant (stay clearly in the enemy red/crimson/violet range)
M.BOSS_TINTS = {
	vmath.vector4(1.00, 0.26, 0.26, 1.0), -- 1: Horned Warlord (crimson)
	vmath.vector4(0.98, 0.38, 0.16, 1.0), -- 2: Iron King (molten orange-red)
	vmath.vector4(0.92, 0.22, 0.48, 1.0), -- 3: Cyclops Titan (ruby magenta)
	vmath.vector4(0.74, 0.28, 0.88, 1.0), -- 4: Spiked Juggernaut (void violet)
	vmath.vector4(0.96, 0.18, 0.22, 1.0), -- 5: Abyssal Demon (blood red)
}

function M.get_boss_tint(variant)
	local idx = (((variant or 1) - 1) % #M.BOSS_TINTS) + 1
	return M.BOSS_TINTS[idx]
end

-- Tier ring colors (cycles every 12 tiers, higher cycles get an aura)
M.TIER_RING_COLORS = {
	vmath.vector4(0.92, 0.94, 1.00, 0.95), -- T1 white
	vmath.vector4(0.40, 0.92, 0.36, 0.95), -- T2 lime
	vmath.vector4(0.20, 0.70, 1.00, 0.95), -- T3 azure
	vmath.vector4(0.70, 0.36, 1.00, 0.95), -- T4 purple
	vmath.vector4(1.00, 0.80, 0.10, 1.00), -- T5 gold
	vmath.vector4(1.00, 0.45, 0.12, 1.00), -- T6 flame
	vmath.vector4(1.00, 0.18, 0.40, 1.00), -- T7 ruby
	vmath.vector4(0.10, 0.95, 0.90, 1.00), -- T8 cyan
	vmath.vector4(1.00, 0.40, 0.85, 1.00), -- T9 pink
	vmath.vector4(0.65, 1.00, 0.20, 1.00), -- T10 acid
	vmath.vector4(1.00, 1.00, 1.00, 1.00), -- T11 diamond
	vmath.vector4(1.00, 0.70, 0.20, 1.00), -- T12 legend
}

M.COLOR_CELL_PLAYER = vmath.vector4(0.10, 0.30, 0.22, 0.30)
M.COLOR_CELL_ENEMY = vmath.vector4(0.30, 0.16, 0.12, 0.28)
M.COLOR_CELL_MERGE = vmath.vector4(1.0, 0.85, 0.20, 0.95)
-- The two role rows of the player field are tinted so the roles are visible
M.COLOR_CELL_BACK = vmath.vector4(0.04, 0.42, 0.30, 0.52)
M.COLOR_CELL_FRONT = vmath.vector4(0.08, 0.26, 0.58, 0.46)
M.COLOR_CELL_ROLE_HINT = vmath.vector4(1.0, 0.95, 0.55, 0.85)

local TEAM_COLORS = {
	[M.TEAM_PLAYER] = {
		[M.UNIT_MELEE] = M.COLOR_PLAYER_MELEE,
		[M.UNIT_ARCHER] = M.COLOR_PLAYER_ARCHER,
		[M.UNIT_GUARD] = M.COLOR_PLAYER_GUARD,
	},
	[M.TEAM_ENEMY] = {
		[M.UNIT_MELEE] = M.COLOR_ENEMY_MELEE,
		[M.UNIT_ARCHER] = M.COLOR_ENEMY_ARCHER,
		[M.UNIT_GUARD] = M.COLOR_ENEMY_GUARD,
		[M.UNIT_FLYER] = M.COLOR_ENEMY_FLYER,
		[M.UNIT_SIEGE] = M.COLOR_ENEMY_SIEGE,
	},
}

function M.get_unit_color(team, unit_type)
	local t = TEAM_COLORS[team] or TEAM_COLORS[M.TEAM_PLAYER]
	return t[unit_type] or t[M.UNIT_MELEE]
end

function M.get_tier_color(tier)
	local n = #M.TIER_RING_COLORS
	return M.TIER_RING_COLORS[((tier - 1) % n) + 1]
end

M.WEAPON_SKIN_COUNT = 16

function M.get_weapon_skin(unit_type, tier)
	-- Skins cycle every 16 tiers instead of clamping, so very high tiers keep
	-- the full visual progression instead of freezing on the last skin.
	local t = ((math.max(1, math.floor(tier or 1)) - 1) % M.WEAPON_SKIN_COUNT) + 1
	if unit_type == M.UNIT_ARCHER then
		return "unit_bow_" .. t
	elseif unit_type == M.UNIT_GUARD then
		return "unit_shield" -- tinted with the tier color instead of a skin per tier
	else
		return "unit_sword_" .. t
	end
end

function M.get_weapon_icon(unit_type, tier)
	return M.get_weapon_skin(unit_type, tier)
end

function M.get_unit_count(tier, unit_type, is_boss)
	if is_boss then return 1 + M.BOSS_ESCORTS end
	local counts = M.SPECIAL_COUNTS[unit_type] or M.UNIT_COUNTS
	return counts[math.max(1, math.min(tier, #counts))]
end

-- Value of a squad in Tier-1 units (two of tier t merge into one of t+1)
function M.get_tier_value(tier)
	return 2 ^ (tier - 1)
end

function M.get_tier_mult(tier)
	return M.TIER_GROWTH ^ (tier - 1)
end

function M.get_squad_stats(unit_type, tier, is_boss)
	local base = M.UNIT_STATS[unit_type] or M.UNIT_STATS[M.UNIT_MELEE]
	local count = M.get_unit_count(tier, unit_type, is_boss)
	local mult = M.get_tier_mult(tier)
	return {
		max_hp = base.hp * mult,
		damage = base.damage * mult * (is_boss and M.BOSS_DAMAGE or 1),
		attack_interval = base.attack_interval,
		attack_range = base.attack_range + (is_boss and 12 or 0),
		speed = base.speed,
		miss_radius = base.miss_radius or 0,
		unit_count = count,
	}
end

-- Power rating shown in UI ("number goes up"): geometric mean of HP and DPS
function M.get_squad_power(unit_type, tier)
	local base = M.UNIT_STATS[unit_type] or M.UNIT_STATS[M.UNIT_MELEE]
	local dps = base.damage / base.attack_interval
	return math.sqrt(base.hp * dps) * M.get_tier_mult(tier) * 0.35
end

-- Visual scale of one warrior sprite for a squad of `count`
local SPECIAL_SCALE = { [M.UNIT_FLYER] = 1.35, [M.UNIT_SIEGE] = 1.55, [M.UNIT_GUARD] = 1.05 }
M.BOSS_GIANT_SCALE = 1.0
M.BOSS_ESCORT_SCALE = 0.34

function M.get_unit_scale(unit_type, count)
	return M.get_warrior_scale(count) * (SPECIAL_SCALE[unit_type] or 1)
end

function M.get_warrior_scale(count)
	if count <= 1 then return 0.62 end
	if count <= 3 then return 0.5 end
	if count <= 7 then return 0.44 end
	if count <= 12 then return 0.38 end
	if count <= 20 then return 0.34 end
	return 0.3
end

local function add_ring(offsets, ring_count, radius, angle_offset)
	angle_offset = angle_offset or 0
	local step = (math.pi * 2) / ring_count
	for i = 1, ring_count do
		local angle = (i - 1) * step + angle_offset
		table.insert(offsets, vmath.vector3(math.cos(angle) * radius, math.sin(angle) * radius, 0.05))
	end
end

local PHALANX = {
	[9] = { 3, 3 }, [12] = { 4, 3 }, [16] = { 4, 4 }, [20] = { 5, 4 },
	[25] = { 5, 5 }, [30] = { 6, 5 }, [36] = { 6, 6 }, [42] = { 7, 6 },
}

-- Boss squad: the giant is warrior #1 (falls last), escorts stand around it
function M.get_boss_offsets()
	local offsets = { vmath.vector3(0, 0, 0.08) }
	add_ring(offsets, M.BOSS_ESCORTS, 29, math.pi / 6)
	return offsets
end

-- Formation offsets; forward is +Y (enemy squads mirror Y).
-- Front-most warriors come first so losses eat the back ranks last.
function M.get_formation_offsets(count)
	local offsets = {}
	if count == 1 then
		table.insert(offsets, vmath.vector3(0, 0, 0.05))
	elseif count == 3 then
		table.insert(offsets, vmath.vector3(0, 7, 0.05))
		table.insert(offsets, vmath.vector3(-8, -5, 0.05))
		table.insert(offsets, vmath.vector3(8, -5, 0.05))
	elseif count == 5 then
		table.insert(offsets, vmath.vector3(0, 0, 0.06))
		add_ring(offsets, 4, 11, math.pi * 0.25)
	elseif count == 7 then
		table.insert(offsets, vmath.vector3(0, 0, 0.06))
		add_ring(offsets, 6, 11.5, math.pi / 6)
	elseif PHALANX[count] then
		local cols, rows = PHALANX[count][1], PHALANX[count][2]
		local span = 42
		local sx = math.min(10, span / math.max(1, cols - 1))
		local sy = math.min(9, span / math.max(1, rows - 1))
		for r = rows, 1, -1 do
			for c = 1, cols do
				-- brick offset on every other rank for a lively crowd look
				local shift = (r % 2 == 0) and sx * 0.25 or -sx * 0.25
				local x = (c - (cols + 1) * 0.5) * sx + shift
				local y = (r - (rows + 1) * 0.5) * sy
				table.insert(offsets, vmath.vector3(x, y, 0.05 + (rows - r) * 0.001))
			end
		end
	else
		local GOLDEN_ANGLE = 2.39996323
		for i = 1, count do
			local r = 4.0 * math.sqrt(i - 1)
			local theta = (i - 1) * GOLDEN_ANGLE
			table.insert(offsets, vmath.vector3(math.cos(theta) * r, math.sin(theta) * r, 0.05))
		end
	end
	return offsets
end

return M
