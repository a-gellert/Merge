-- Poki SDK wrapper: gameplay events, interstitials (commercial breaks),
-- rewarded ads with cooldowns, and analytics. Works as a no-op outside Poki.
local sound = require("main.modules.sound")

local M = {}

local is_gameplay_active = false
local is_ad_active = false
local resume_after_focus = false
local rounds_since_break = 0

-- Interstitial once every N finished rounds (wins and losses count the same).
-- Poki additionally throttles commercial breaks on its side.
M.ROUNDS_PER_BREAK = 5
-- Interstitial ads (commercial breaks) are enabled by default (Poki requires
-- them for monetization). For playtime tests pass --config=merge.interstitial=0
-- or call set_interstitial_enabled(false). Rewarded ads stay active regardless.
M.INTERSTITIAL_ENABLED = true

function M.is_interstitial_enabled()
	if not M.INTERSTITIAL_ENABLED then return false end
	if sys and sys.get_config_int then
		if sys.get_config_int("merge.interstitial", 1) == 0 then
			return false
		end
	end
	return true
end

function M.set_interstitial_enabled(enabled)
	M.INTERSTITIAL_ENABLED = enabled and true or false
end

local function sdk()
	return rawget(_G, "poki_sdk")
end

function M.is_ad_active()
	return is_ad_active
end

function M.on_player_input()
	M.gameplay_start()
end

function M.gameplay_start()
	if not is_gameplay_active and not is_ad_active then
		is_gameplay_active = true
		local s = sdk()
		if s and s.gameplay_start then s.gameplay_start() end
	end
end

function M.gameplay_stop()
	resume_after_focus = false
	if is_gameplay_active then
		is_gameplay_active = false
		local s = sdk()
		if s and s.gameplay_stop then s.gameplay_stop() end
	end
end

-- Focus lost (tab hidden, app minimized, alt-tab): active play pauses.
function M.on_focus_lost()
	if is_gameplay_active then
		M.gameplay_stop()
		resume_after_focus = true
	end
end

-- Focus gained: resume play only if it was interrupted by a focus loss.
function M.on_focus_gained()
	if resume_after_focus then
		resume_after_focus = false
		M.gameplay_start()
	end
end

function M.measure(category, what, action)
	-- Poki asks not to send analytics events while an ad is playing.
	if is_ad_active then return end
	local s = sdk()
	if s and s.measure then
		pcall(s.measure, category, what, action)
	end
end

-- Query player language from Poki SDK.
-- 1) Calls PokiSDK.getLanguage() via JavaScript in HTML5.
-- 2) Checks poki_sdk.get_url_param("lang") or ("locale").
-- Returns lowercase base language code (e.g. "en", "es", "ru") or nil.
function M.get_language()
	-- 1. Query PokiSDK.getLanguage() in HTML5 environment
	if html5 and html5.run then
		local js_code = [[(function(){
			try {
				if (window.PokiSDK && typeof window.PokiSDK.getLanguage === 'function') {
					var l = window.PokiSDK.getLanguage();
					if (l) return String(l);
				}
			} catch(e) {}
			return '';
		})()]]
		local ok, lang = pcall(html5.run, js_code)
		if ok and lang and type(lang) == "string" and #lang > 0 and lang ~= "null" and lang ~= "undefined" then
			print("[poki] Language from PokiSDK.getLanguage(): " .. tostring(lang))
			return lang
		end
	end

	-- 2. Query URL parameter through Defold Poki extension
	local s = sdk()
	if s and s.get_url_param then
		local ok, lang = pcall(s.get_url_param, "lang")
		if ok and lang and type(lang) == "string" and #lang > 0 then
			print("[poki] Language from poki_sdk.get_url_param('lang'): " .. tostring(lang))
			return lang
		end
		local ok_loc, loc = pcall(s.get_url_param, "locale")
		if ok_loc and loc and type(loc) == "string" and #loc > 0 then
			print("[poki] Language from poki_sdk.get_url_param('locale'): " .. tostring(loc))
			return loc
		end
	end

	return nil
end

-- Natural break after every finished round; a commercial every ROUNDS_PER_BREAK rounds
function M.level_break(on_complete)
	if not M.is_interstitial_enabled() then
		if on_complete then on_complete() end
		return
	end
	rounds_since_break = rounds_since_break + 1
	if rounds_since_break < M.ROUNDS_PER_BREAK then
		if on_complete then on_complete() end
		return
	end
	rounds_since_break = 0
	M.commercial_break(on_complete)
end

function M.commercial_break(on_complete)
	if not M.is_interstitial_enabled() then
		if on_complete then on_complete() end
		return
	end
	-- Shared pending state: never overlap ad requests.
	if is_ad_active then return end
	local s = sdk()
	if not (s and s.commercial_break) then
		if on_complete then on_complete() end
		return
	end
	M.gameplay_stop()
	sound.on_ad_start()
	is_ad_active = true
	local done = false
	s.commercial_break(function(_, status)
		if status == s.COMMERCIAL_BREAK_START then
			is_ad_active = true
		elseif not done then
			done = true
			is_ad_active = false
			sound.on_ad_stop()
			if on_complete then on_complete() end
		end
	end)
end

-- Rewarded break. on_reward(success)
function M.rewarded_break(size, on_reward)
	-- Shared pending state: never overlap ad requests.
	if is_ad_active then
		if on_reward then on_reward(false) end
		return
	end
	local s = sdk()
	if not (s and s.rewarded_break) then
		if on_reward then on_reward(true) end
		return
	end
	M.gameplay_stop()
	sound.on_ad_start()
	is_ad_active = true
	local done = false
	s.rewarded_break(size or "small", function(_, status)
		if status == s.REWARDED_BREAK_START then
			is_ad_active = true
		elseif not done then
			done = true
			is_ad_active = false
			sound.on_ad_stop()
			local success = (status == s.REWARDED_BREAK_SUCCESS)
			if success then
				-- Returning from a rewarded break must not immediately request a commercial break.
				rounds_since_break = 0
			end
			if on_reward then on_reward(success) end
		end
	end)
end

return M
