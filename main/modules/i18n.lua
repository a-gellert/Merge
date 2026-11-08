local poki = require("main.modules.poki")
local M = {}

M.LANG_EN = "en"
M.LANG_ES = "es"
M.LANG_PT = "pt"
M.LANG_TR = "tr"
M.LANG_VI = "vi"
M.LANG_RU = "ru"
M.LANG_DE = "de"
M.LANG_FR = "fr"
M.LANG_IT = "it"
M.LANG_JA = "ja"
M.LANG_ZH = "zh"
M.LANG_KO = "ko"

local current_language = M.LANG_EN

local STRINGS = {
	[M.LANG_EN] = {
		VICTORY = "VICTORY",
		DEFEAT = "DEFEAT",
		NEW = "NEW!",
		NEW_TIER = "NEW TIER!",
		BOSS = "BOSS",
		TAP = "TAP!",
		FREE = "FREE",
		TUT_BUY = "Tap to recruit",
		TUT_MERGE = "Drag onto twin",
		TUT_FIGHT = "Fight!",
		TALENTS = "TALENTS",
		TALENT_MELEE_NAME = "Melee",
		TALENT_MELEE_DESC = "+5% HP & DPS",
		TALENT_ARCHER_NAME = "Archers",
		TALENT_ARCHER_DESC = "+5% DPS",
		TALENT_GOLD_NAME = "Bounty",
		TALENT_GOLD_DESC = "+8% Gold",
		TALENT_START_NAME = "Capital",
		TALENT_START_DESC = "+10 Coins",
		TALENT_LV = "Lv. {lv}",
		MAX = "MAX",
	},
	[M.LANG_ES] = {
		VICTORY = "VICTORIA",
		DEFEAT = "DERROTA",
		NEW = "NUEVO!",
		NEW_TIER = "NUEVO NIVEL!",
		BOSS = "JEFE",
		TAP = "TOCA!",
		FREE = "GRATIS",
		TUT_BUY = "Toca para reclutar",
		TUT_MERGE = "Arrastra al gemelo",
		TUT_FIGHT = "Luchar!",
		TALENTS = "TALENTOS",
		TALENT_MELEE_NAME = "Guerreros",
		TALENT_MELEE_DESC = "+5% Salud y DPS",
		TALENT_ARCHER_NAME = "Arqueros",
		TALENT_ARCHER_DESC = "+5% DPS",
		TALENT_GOLD_NAME = "Botin",
		TALENT_GOLD_DESC = "+8% Oro",
		TALENT_START_NAME = "Capital",
		TALENT_START_DESC = "+10 Monedas",
		TALENT_LV = "Niv. {lv}",
		MAX = "MAX",
	},
	[M.LANG_PT] = {
		VICTORY = "VITORIA",
		DEFEAT = "DERROTA",
		NEW = "NOVO!",
		NEW_TIER = "NOVO TIER!",
		BOSS = "CHEFE",
		TAP = "TOQUE!",
		FREE = "GRATIS",
		TUT_BUY = "Toque para recrutar",
		TUT_MERGE = "Arraste no gemeo",
		TUT_FIGHT = "Lutar!",
		TALENTS = "TALENTOS",
		TALENT_MELEE_NAME = "Guerreiros",
		TALENT_MELEE_DESC = "+5% Vida & DPS",
		TALENT_ARCHER_NAME = "Arqueiros",
		TALENT_ARCHER_DESC = "+5% DPS",
		TALENT_GOLD_NAME = "Recompensa",
		TALENT_GOLD_DESC = "+8% Ouro",
		TALENT_START_NAME = "Capital",
		TALENT_START_DESC = "+10 Moedas",
		TALENT_LV = "Niv. {lv}",
		MAX = "MAX",
	},
	[M.LANG_TR] = {
		VICTORY = "ZAFER",
		DEFEAT = "YENILGI",
		NEW = "YENI!",
		NEW_TIER = "YENI ASAMA!",
		BOSS = "BOSS",
		TAP = "DOKUN!",
		FREE = "BEDAVA",
		TUT_BUY = "Asker al",
		TUT_MERGE = "Ikizine surukle",
		TUT_FIGHT = "Savas!",
		TALENTS = "YETENEKLER",
		TALENT_MELEE_NAME = "Savasci",
		TALENT_MELEE_DESC = "+5% Can & Hasar",
		TALENT_ARCHER_NAME = "Okcular",
		TALENT_ARCHER_DESC = "+5% Hasar",
		TALENT_GOLD_NAME = "Ganimet",
		TALENT_GOLD_DESC = "+8% Altin",
		TALENT_START_NAME = "Sermaye",
		TALENT_START_DESC = "+10 Baslangic",
		TALENT_LV = "Sv. {lv}",
		MAX = "MAKS",
	},
	[M.LANG_VI] = {
		VICTORY = "CHIEN THANG",
		DEFEAT = "THAT BAI",
		NEW = "MOI!",
		NEW_TIER = "CAP MOI!",
		BOSS = "TRUM",
		TAP = "CHAM!",
		FREE = "MIEN PHI",
		TUT_BUY = "Cham de chieu mo",
		TUT_MERGE = "Keo vao o giong",
		TUT_FIGHT = "Chien dau!",
		TALENTS = "TAI NANG",
		TALENT_MELEE_NAME = "Chien binh",
		TALENT_MELEE_DESC = "+5% Mau & DPS",
		TALENT_ARCHER_NAME = "Cung thu",
		TALENT_ARCHER_DESC = "+5% DPS",
		TALENT_GOLD_NAME = "Chien loi",
		TALENT_GOLD_DESC = "+8% Vang",
		TALENT_START_NAME = "Von dau",
		TALENT_START_DESC = "+10 Xu",
		TALENT_LV = "Cap {lv}",
		MAX = "TOI DA",
	},
	[M.LANG_RU] = {
		VICTORY = "ПОБЕДА",
		DEFEAT = "ПОРАЖЕНИЕ",
		NEW = "НОВЫЙ!",
		NEW_TIER = "НОВЫЙ ТИР!",
		BOSS = "БОСС",
		TAP = "ТАПАЙ!",
		FREE = "ДАРОМ",
		TUT_BUY = "Тапни — найми",
		TUT_MERGE = "Тяни на близнеца",
		TUT_FIGHT = "В бой!",
		TALENTS = "ТАЛАНТЫ",
		TALENT_MELEE_NAME = "Мечники",
		TALENT_MELEE_DESC = "+5% HP и урон",
		TALENT_ARCHER_NAME = "Лучники",
		TALENT_ARCHER_DESC = "+5% урон",
		TALENT_GOLD_NAME = "Добыча",
		TALENT_GOLD_DESC = "+8% золота",
		TALENT_START_NAME = "Капитал",
		TALENT_START_DESC = "+10 на старте",
		TALENT_LV = "Ур. {lv}",
		MAX = "МАКС",
	},
	[M.LANG_DE] = {
		VICTORY = "SIEG",
		DEFEAT = "NIEDERLAGE",
		NEW = "NEU!",
		NEW_TIER = "NEUER RANG!",
		BOSS = "BOSS",
		TAP = "TIPPEN!",
		FREE = "GRATIS",
		TUT_BUY = "Tippen zum Anheuern",
		TUT_MERGE = "Auf Zwilling ziehen",
		TUT_FIGHT = "Kaempfen!",
		TALENTS = "TALENTE",
		TALENT_MELEE_NAME = "Krieger",
		TALENT_MELEE_DESC = "+5% LP & DPS",
		TALENT_ARCHER_NAME = "Bogenschuetzen",
		TALENT_ARCHER_DESC = "+5% DPS",
		TALENT_GOLD_NAME = "Beute",
		TALENT_GOLD_DESC = "+8% Gold",
		TALENT_START_NAME = "Startkapital",
		TALENT_START_DESC = "+10 Muenzen",
		TALENT_LV = "St. {lv}",
		MAX = "MAX",
	},
	[M.LANG_FR] = {
		VICTORY = "VICTOIRE",
		DEFEAT = "DEFAITE",
		NEW = "NOUVEAU!",
		NEW_TIER = "NOUVEAU RANG!",
		BOSS = "BOSS",
		TAP = "TOUCHEZ!",
		FREE = "GRATUIT",
		TUT_BUY = "Touchez pour recruter",
		TUT_MERGE = "Glissez sur le jumeau",
		TUT_FIGHT = "Combattez!",
		TALENTS = "TALENTS",
		TALENT_MELEE_NAME = "Guerriers",
		TALENT_MELEE_DESC = "+5% PV & DPS",
		TALENT_ARCHER_NAME = "Archers",
		TALENT_ARCHER_DESC = "+5% DPS",
		TALENT_GOLD_NAME = "Butin",
		TALENT_GOLD_DESC = "+8% Or",
		TALENT_START_NAME = "Capital",
		TALENT_START_DESC = "+10 Pieces",
		TALENT_LV = "Niv. {lv}",
		MAX = "MAX",
	},
	[M.LANG_IT] = {
		VICTORY = "VITTORIA",
		DEFEAT = "SCONFITTA",
		NEW = "NUOVO!",
		NEW_TIER = "NUOVO LIVELLO!",
		BOSS = "BOSS",
		TAP = "TOCCA!",
		FREE = "GRATIS",
		TUT_BUY = "Tocca per reclutare",
		TUT_MERGE = "Trascina sul gemello",
		TUT_FIGHT = "Combatti!",
		TALENTS = "TALENTI",
		TALENT_MELEE_NAME = "Guerrieri",
		TALENT_MELEE_DESC = "+5% Salute & DPS",
		TALENT_ARCHER_NAME = "Arcieri",
		TALENT_ARCHER_DESC = "+5% DPS",
		TALENT_GOLD_NAME = "Bottino",
		TALENT_GOLD_DESC = "+8% Oro",
		TALENT_START_NAME = "Capitale",
		TALENT_START_DESC = "+10 Monete",
		TALENT_LV = "Liv. {lv}",
		MAX = "MAX",
	},
	[M.LANG_JA] = {
		VICTORY = "勝利",
		DEFEAT = "敗北",
		NEW = "新規！",
		NEW_TIER = "新ランク！",
		BOSS = "ボス",
		TAP = "タップ！",
		FREE = "無料",
		TUT_BUY = "タップで召喚",
		TUT_MERGE = "同じユニットへドラッグ",
		TUT_FIGHT = "戦闘開始！",
		TALENTS = "タレント",
		TALENT_MELEE_NAME = "戦士",
		TALENT_MELEE_DESC = "+5% HP & DPS",
		TALENT_ARCHER_NAME = "弓兵",
		TALENT_ARCHER_DESC = "+5% DPS",
		TALENT_GOLD_NAME = "戦利品",
		TALENT_GOLD_DESC = "+8% ゴールド",
		TALENT_START_NAME = "初期資金",
		TALENT_START_DESC = "+10 コイン",
		TALENT_LV = "Lv. {lv}",
		MAX = "最大",
	},
	[M.LANG_ZH] = {
		VICTORY = "胜利",
		DEFEAT = "战败",
		NEW = "新！",
		NEW_TIER = "新阶级！",
		BOSS = "首领",
		TAP = "连点！",
		FREE = "免费",
		TUT_BUY = "点击招募",
		TUT_MERGE = "拖拽合成",
		TUT_FIGHT = "开战！",
		TALENTS = "天赋",
		TALENT_MELEE_NAME = "战士",
		TALENT_MELEE_DESC = "+5% 生命与伤害",
		TALENT_ARCHER_NAME = "弓箭手",
		TALENT_ARCHER_DESC = "+5% 伤害",
		TALENT_GOLD_NAME = "战利品",
		TALENT_GOLD_DESC = "+8% 金币",
		TALENT_START_NAME = "初始资金",
		TALENT_START_DESC = "+10 金币",
		TALENT_LV = "等级 {lv}",
		MAX = "满级",
	},
	[M.LANG_KO] = {
		VICTORY = "승리",
		DEFEAT = "패배",
		NEW = "신규!",
		NEW_TIER = "새 티어!",
		BOSS = "보스",
		TAP = "탭!",
		FREE = "무료",
		TUT_BUY = "탭하여 소환",
		TUT_MERGE = "같은 유닛으로 드래그",
		TUT_FIGHT = "전투 시작!",
		TALENTS = "특성",
		TALENT_MELEE_NAME = "전사",
		TALENT_MELEE_DESC = "+5% 체력 & DPS",
		TALENT_ARCHER_NAME = "궁수",
		TALENT_ARCHER_DESC = "+5% DPS",
		TALENT_GOLD_NAME = "보상",
		TALENT_GOLD_DESC = "+8% 골드",
		TALENT_START_NAME = "시작 자금",
		TALENT_START_DESC = "+10 코인",
		TALENT_LV = "Lv. {lv}",
		MAX = "최대",
	},
}

local function normalize_lang(code)
	if not code or type(code) ~= "string" then return nil end
	local clean = string.lower(string.gsub(code, "^%s*(.-)%s*$", "%1"))
	if #clean < 2 then return nil end
	local prefix = string.sub(clean, 1, 2)
	if STRINGS[clean] then
		return clean
	elseif STRINGS[prefix] then
		return prefix
	end
	return nil
end

local function detect_language()
	-- 0. Check Defold game config override (e.g. --config=merge.lang=es)
	if sys and sys.get_config_string then
		local cfg_lang = sys.get_config_string("merge.lang", "")
		if cfg_lang and #cfg_lang > 0 then
			local matched = normalize_lang(cfg_lang)
			if matched then
				print("[i18n] Language from merge.lang config override: " .. matched)
				return matched
			end
		end
	end

	-- 1. Poki SDK (via poki module - queries PokiSDK.getLanguage() or poki_sdk.get_url_param)
	local poki_lang = poki and poki.get_language and poki.get_language()
	if poki_lang then
		local matched = normalize_lang(poki_lang)
		if matched then
			print("[i18n] Language detected via Poki SDK: " .. matched .. " (raw: " .. tostring(poki_lang) .. ")")
			return matched
		end
	end

	-- 2. Direct HTML5 JavaScript fallback (URL params ?lang= / ?locale= or browser navigator)
	if html5 and html5.run then
		-- Query URL parameters (?lang= or ?locale=)
		local ok_url, url_lang = pcall(html5.run, "(new URLSearchParams(window.location.search).get('lang') || new URLSearchParams(window.location.search).get('locale') || '')")
		if ok_url and url_lang and type(url_lang) == "string" and #url_lang > 0 then
			local matched = normalize_lang(url_lang)
			if matched then
				print("[i18n] Language detected via URL parameter: " .. matched)
				return matched
			end
		end

		-- Query browser navigator language
		local ok_nav, nav_lang = pcall(html5.run, "(navigator.languages && navigator.languages[0]) || navigator.language || navigator.userLanguage || ''")
		if ok_nav and nav_lang and type(nav_lang) == "string" and #nav_lang > 0 then
			local matched = normalize_lang(nav_lang)
			if matched then
				print("[i18n] Language detected via browser navigator: " .. matched)
				return matched
			end
		end
	end

	-- 3. Defold engine system info (desktop / mobile / native fallback)
	if sys and sys.get_sys_info then
		local sys_info = sys.get_sys_info()
		if sys_info then
			local matched = normalize_lang(sys_info.language) or normalize_lang(sys_info.device_language)
			if matched then
				print("[i18n] Language detected via Defold sys.get_sys_info(): " .. matched)
				return matched
			end
		end
	end

	print("[i18n] Falling back to default language: " .. M.LANG_EN)
	return M.LANG_EN
end

current_language = detect_language()

function M.detect_language()
	current_language = detect_language()
	return current_language
end

function M.set_language(lang)
	local matched = normalize_lang(lang)
	if matched and STRINGS[matched] then
		current_language = matched
	else
		current_language = M.LANG_EN
	end
	return current_language
end

function M.get_language()
	return current_language
end

function M.is_supported(lang)
	local matched = normalize_lang(lang)
	return matched ~= nil and STRINGS[matched] ~= nil
end

function M.get_languages()
	return {
		M.LANG_EN,
		M.LANG_ES,
		M.LANG_PT,
		M.LANG_TR,
		M.LANG_VI,
		M.LANG_RU,
		M.LANG_DE,
		M.LANG_FR,
		M.LANG_IT,
		M.LANG_JA,
		M.LANG_ZH,
		M.LANG_KO,
	}
end

function M.get(key, params)
	local dict = STRINGS[current_language] or STRINGS[M.LANG_EN]
	local text = dict[key] or STRINGS[M.LANG_EN][key] or key
	if params then
		for k, v in pairs(params) do
			text = string.gsub(text, "{" .. tostring(k) .. "}", tostring(v))
		end
	end
	return text
end

return M
