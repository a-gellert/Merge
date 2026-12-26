-- Daily goals: a login streak with a skin on days 3 and 7, and one challenge a
-- day (win a battle without archers or without swordsmen).
-- Pure Lua: rewards are paid by battle_state, this module only keeps the state.
local config = require("main.modules.config")

local M = {}

M.STREAK_DAYS = 7
-- What each day of the streak gives. A skin that is already owned turns into a golden crate.
M.LOGIN_REWARDS = { "coins", "crate", "skin", "coins", "crate", "coins", "skin" }

local day = 0            -- local calendar day of the current state
local streak = 0         -- consecutive days, 1 on the first visit
local login_claimed = false
local challenge_done = false
local challenge_claimed = false

-- Days since 1970-01-01 of the player's local date, so a new day starts at local midnight
function M.today()
	local d = os.date("*t")
	local y, m = d.year, d.month
	if m <= 2 then y, m = y - 1, m + 12 end
	local days = 365 * y + math.floor(y / 4) - math.floor(y / 100) + math.floor(y / 400)
		+ math.floor((153 * (m - 3) + 2) / 5) + d.day - 1 - 719468
	local offset = sys and sys.get_config_int and sys.get_config_int("merge.day_offset", 0) or 0
	return days + offset
end

-- Rolls the state over to a new day. Returns true when the day changed.
-- A clock moved backwards never resets the streak or repeats rewards.
function M.refresh(now)
	now = now or M.today()
	if now <= day then return false end
	streak = (now == day + 1) and streak + 1 or 1
	day = now
	login_claimed, challenge_done, challenge_claimed = false, false, false
	return true
end

function M.get_streak() return streak end

-- Position inside the 7-day strip, 1..7
function M.get_streak_day()
	return (math.max(1, streak) - 1) % M.STREAK_DAYS + 1
end

function M.is_login_claimed() return login_claimed end

-- Returns the reward kind and the streak day once per calendar day
function M.claim_login()
	if login_claimed then return nil end
	login_claimed = true
	local d = M.get_streak_day()
	return M.LOGIN_REWARDS[d], d
end

-- Unit type that has to sit out today's challenge battle
function M.get_banned_unit()
	return (day % 2 == 0) and config.UNIT_ARCHER or config.UNIT_MELEE
end

function M.is_challenge_done() return challenge_done end
function M.is_challenge_claimed() return challenge_claimed end
function M.complete_challenge() challenge_done = true end

function M.claim_challenge()
	if not challenge_done or challenge_claimed then return false end
	challenge_claimed = true
	return true
end

function M.has_claimable()
	return not login_claimed or (challenge_done and not challenge_claimed)
end

function M.get_save_data()
	return {
		day = day, streak = streak, login_claimed = login_claimed,
		challenge_done = challenge_done, challenge_claimed = challenge_claimed,
	}
end

function M.set_save_data(data)
	M.reset()
	if type(data) ~= "table" then return end
	day = tonumber(data.day) or 0
	streak = tonumber(data.streak) or 0
	login_claimed = data.login_claimed and true or false
	challenge_done = data.challenge_done and true or false
	challenge_claimed = data.challenge_claimed and true or false
end

function M.reset()
	day, streak = 0, 0
	login_claimed, challenge_done, challenge_claimed = false, false, false
end

return M
