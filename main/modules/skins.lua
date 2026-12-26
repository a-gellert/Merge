-- Army skins. Purely cosmetic: silhouettes and colors, never stats.
-- Sources: rewarded ads (wardrobe or the offer after a chapter boss) and the
-- daily login streak. Sprites: unit_<type>_<skin> from tools/gen_sprites.js.
local config = require("main.modules.config")

local M = {}

local MELEE, ARCHER, GUARD = config.UNIT_MELEE, config.UNIT_ARCHER, config.UNIT_GUARD
local v4 = vmath.vector4

M.BASE = "base"

-- ads: rewarded views needed in the wardrobe; streak: login day that gives it
M.LIST = {
	{ id = M.BASE, name_key = "SKIN_BASE" },
	{
		id = "viking", name_key = "SKIN_VIKING", ads = 2,
		tints = { [MELEE] = v4(0.36, 0.76, 0.92, 1), [ARCHER] = v4(0.52, 0.86, 0.56, 1), [GUARD] = v4(0.50, 0.62, 0.95, 1) },
	},
	{
		id = "ninja", name_key = "SKIN_NINJA", ads = 3,
		tints = { [MELEE] = v4(0.34, 0.60, 1.0, 1), [ARCHER] = v4(0.20, 0.92, 0.80, 1), [GUARD] = v4(0.66, 0.48, 1.0, 1) },
	},
	{
		id = "gold", name_key = "SKIN_GOLD", ads = 5,
		tints = { [MELEE] = v4(0.88, 0.96, 1.0, 1), [ARCHER] = v4(0.82, 1.0, 0.86, 1), [GUARD] = v4(0.90, 0.86, 1.0, 1) },
	},
	{
		id = "frost", name_key = "SKIN_FROST", streak = 3,
		tints = { [MELEE] = v4(0.50, 0.88, 1.0, 1), [ARCHER] = v4(0.50, 0.98, 0.90, 1), [GUARD] = v4(0.62, 0.74, 1.0, 1) },
	},
	{
		id = "royal", name_key = "SKIN_ROYAL", streak = 7,
		tints = { [MELEE] = v4(0.26, 0.48, 1.0, 1), [ARCHER] = v4(0.10, 0.78, 0.60, 1), [GUARD] = v4(0.60, 0.36, 0.98, 1) },
	},
}

local by_id = {}
for i = 1, #M.LIST do by_id[M.LIST[i].id] = M.LIST[i] end

local owned = { [M.BASE] = true }
local ads_seen = {}
local equipped = M.BASE

function M.get(id) return by_id[id] end
function M.is_owned(id) return owned[id] == true end
function M.get_equipped() return equipped end

function M.get_ads_progress(id)
	local def = by_id[id]
	return ads_seen[id] or 0, def and def.ads or 0
end

function M.equip(id)
	if not M.is_owned(id) then return false end
	equipped = id
	return true
end

function M.unlock(id)
	if not by_id[id] or owned[id] then return false end
	owned[id] = true
	return true
end

-- One rewarded view towards a skin. Returns true when it unlocks the skin.
function M.add_ad(id)
	local def = by_id[id]
	if not def or not def.ads or owned[id] then return false end
	ads_seen[id] = (ads_seen[id] or 0) + 1
	if ads_seen[id] >= def.ads then return M.unlock(id) end
	return false
end

-- Skin offered after a chapter boss: the first ad skin the player lacks
function M.get_next_offer()
	for i = 1, #M.LIST do
		local def = M.LIST[i]
		if def.ads and not owned[def.id] then return def.id end
	end
	return nil
end

function M.get_streak_skin(day)
	for i = 1, #M.LIST do
		if M.LIST[i].streak == day then return M.LIST[i].id end
	end
	return nil
end

-- Sprite of a warrior body; special enemy units have no skins
function M.get_sprite(unit_type, id)
	if id and id ~= M.BASE and by_id[id] and (unit_type == MELEE or unit_type == ARCHER or unit_type == GUARD) then
		return "unit_" .. unit_type .. "_" .. id
	end
	return "unit_" .. unit_type
end

function M.get_tint(unit_type, id)
	local def = by_id[id or equipped]
	return def and def.tints and def.tints[unit_type] or config.get_unit_color(config.TEAM_PLAYER, unit_type)
end

function M.get_save_data()
	local list = {}
	for i = 1, #M.LIST do
		if owned[M.LIST[i].id] then list[#list + 1] = M.LIST[i].id end
	end
	return { owned = list, ads = ads_seen, equipped = equipped }
end

function M.set_save_data(data)
	M.reset()
	if type(data) ~= "table" then return end
	for _, id in ipairs(data.owned or {}) do
		if by_id[id] then owned[id] = true end
	end
	for id, n in pairs(data.ads or {}) do
		if by_id[id] then ads_seen[id] = tonumber(n) or 0 end
	end
	M.equip(data.equipped)
end

function M.reset()
	owned = { [M.BASE] = true }
	ads_seen = {}
	equipped = M.BASE
end

return M
