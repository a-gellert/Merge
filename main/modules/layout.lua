-- Adaptive orientation for desktop / wide windows.
--
-- Portrait (design 300x600) keeps the classic top-vs-bottom field.
-- Landscape rotates the world camera +90 degrees so the player army is on the
-- left and the enemy army is on the right. The camera is zoomed to fit a
-- 620x340 world window, which makes the crowd readable on desktop monitors.
--
-- This module is view-only (uses window.*). Pure simulation modules never
-- require it, so tools/balance_sim.lua keeps working without stubs.
local M = {}

M.LANDSCAPE_ASPECT = 1.05       -- width must be at least this much larger than height
M.LANDSCAPE_VIEW_WIDTH = 620    -- world units visible horizontally after rotation
M.LANDSCAPE_VIEW_HEIGHT = 340   -- world units visible vertically after rotation
M.LANDSCAPE_CENTER = vmath.vector3(200, 322, 0)
M.PORTRAIT_CENTER = vmath.vector3(200, 300, 0)
-- Sell zone: slightly above the player's front row in portrait, shifted to
-- the right of the player's field in landscape (world +Y maps to screen +X).
M.SELL_ZONE_PORTRAIT = vmath.vector3(200, 348, 0.6)
M.SELL_ZONE_LANDSCAPE = vmath.vector3(200, 470, 0.6)
M.UPRIGHT_ROTATION = math.pi * 0.5

local landscape = false
local revision = 0
local zoom = 1
local center = M.PORTRAIT_CENTER
local rotation = 0
local window_width, window_height = 0, 0

local function display_scale()
	if window.get_display_scale then
		local scale = window.get_display_scale()
		if scale and scale > 0 then return scale end
	end
	return 1
end

-- Re-read the window size. Returns true when anything visible changed
-- (orientation, zoom or pixel size), so the caller can apply the camera once.
function M.refresh()
	local w, h = window.get_size()
	if not w or not h or w <= 0 or h <= 0 then return false end

	local scale = display_scale()
	local is_landscape = w > h * M.LANDSCAPE_ASPECT
	local new_zoom = 1
	if is_landscape then
		new_zoom = math.min(
			(w / scale) / M.LANDSCAPE_VIEW_WIDTH,
			(h / scale) / M.LANDSCAPE_VIEW_HEIGHT)
		new_zoom = math.max(0.25, new_zoom)
	end

	local changed = (is_landscape ~= landscape)
		or (w ~= window_width)
		or (h ~= window_height)
		or (math.abs(new_zoom - zoom) > 0.001)

	if changed then
		landscape = is_landscape
		window_width, window_height = w, h
		zoom = new_zoom
		center = is_landscape and M.LANDSCAPE_CENTER or M.PORTRAIT_CENTER
		-- +90 degrees puts the player field on the left, the enemy on the right.
		rotation = is_landscape and math.pi * 0.5 or 0
		revision = revision + 1
	end
	return changed
end

function M.get_revision()
	return revision
end

function M.is_landscape()
	return landscape
end

function M.get_zoom()
	return zoom
end

function M.get_center()
	return center
end

-- Camera rotation in radians (0 in portrait, +90 degrees in landscape).
function M.get_rotation()
	return rotation
end

-- Rotation that keeps a world-space decoration (badge, card, crate) upright
-- on screen: +90 degrees cancels the camera's +90-degree world rotation.
function M.get_upright_rotation()
	return landscape and M.UPRIGHT_ROTATION or 0
end

function M.get_sell_zone_pos()
	return landscape and M.SELL_ZONE_LANDSCAPE or M.SELL_ZONE_PORTRAIT
end

function M.get_window_size()
	return window_width, window_height
end

return M
