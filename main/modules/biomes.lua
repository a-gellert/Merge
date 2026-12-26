-- Regions of the campaign: the land changes every five levels, right after a
-- mini-boss or a chapter boss. Six regions make one world of 30 levels.
-- ground_player / ground_enemy recolor the arena art (see board_bg/ground.fp),
-- props decorate the edges, enemy_skin changes the silhouette of the enemy army.
local M = {}

M.REGION_SIZE = 5

M.LIST = {
	{
		id = "meadow", name_key = "BIOME_MEADOW", icon = "prop_bush",
		ground_player = vmath.vector4(0.70, 0.80, 0.54, 1), ground_enemy = vmath.vector4(0.29, 0.22, 0.19, 1),
		props = { "prop_bush", "prop_rock" },
	},
	{
		id = "desert", name_key = "BIOME_DESERT", icon = "prop_cactus",
		ground_player = vmath.vector4(0.93, 0.80, 0.53, 1), ground_enemy = vmath.vector4(0.50, 0.29, 0.17, 1),
		props = { "prop_cactus", "prop_bones" }, enemy_skin = "royal",
	},
	{
		id = "forest", name_key = "BIOME_FOREST", icon = "prop_mushroom",
		ground_player = vmath.vector4(0.42, 0.68, 0.50, 1), ground_enemy = vmath.vector4(0.20, 0.23, 0.34, 1),
		props = { "prop_mushroom", "prop_bush" }, enemy_skin = "ninja",
	},
	{
		id = "snow", name_key = "BIOME_SNOW", icon = "prop_pine",
		ground_player = vmath.vector4(0.84, 0.91, 0.97, 1), ground_enemy = vmath.vector4(0.29, 0.38, 0.51, 1),
		props = { "prop_pine", "prop_rock" }, enemy_skin = "viking",
	},
	{
		id = "crystal", name_key = "BIOME_CRYSTAL", icon = "prop_crystal",
		ground_player = vmath.vector4(0.72, 0.68, 0.92, 1), ground_enemy = vmath.vector4(0.27, 0.18, 0.42, 1),
		props = { "prop_crystal", "prop_rock" }, enemy_skin = "frost",
	},
	{
		id = "ash", name_key = "BIOME_ASH", icon = "prop_deadtree",
		ground_player = vmath.vector4(0.68, 0.60, 0.57, 1), ground_enemy = vmath.vector4(0.36, 0.13, 0.12, 1),
		props = { "prop_deadtree", "prop_bones" }, enemy_skin = "gold",
	},
}

M.WORLD_LEVELS = M.REGION_SIZE * #M.LIST

-- Absolute region number of a level: 1 for L1-5, 2 for L6-10, ...
function M.get_region(level)
	return math.floor((level - 1) / M.REGION_SIZE) + 1
end

function M.get_world(level)
	return math.floor((level - 1) / M.WORLD_LEVELS) + 1
end

function M.get_by_region(region)
	return M.LIST[(region - 1) % #M.LIST + 1]
end

function M.get(level)
	return M.get_by_region(M.get_region(level))
end

-- First and last level of an absolute region
function M.get_region_levels(region)
	return (region - 1) * M.REGION_SIZE + 1, region * M.REGION_SIZE
end

return M
