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
		TALENT_MELEE_DESC = "+6% HP & DPS",
		TALENT_ARCHER_NAME = "Archers",
		TALENT_ARCHER_DESC = "+6% HP & DPS",
		TALENT_GOLD_NAME = "Bounty",
		TALENT_GOLD_DESC = "+8% Gold",
		TALENT_START_NAME = "Discount",
		TALENT_START_DESC = "-3% Unit Cost",
		TALENT_LV = "Lv. {lv}",
		MAX = "MAX",
		CHEST_TITLE = "CHOOSE A CARD",
		CARD_UPGRADE_NAME = "Upgrade",
		CARD_UPGRADE_DESC = "+1 Tier",
		CARD_CLONE_NAME = "Clone",
		CARD_CLONE_DESC = "x2 Squad",
		CARD_MORPH_NAME = "Morph",
		CARD_MORPH_DESC = "Swap Type",
		CARD_SHIELD_NAME = "Shield",
		CARD_SHIELD_DESC = "+40% Shield",
		CARD_FIRE_NAME = "Fire",
		CARD_FIRE_DESC = "+40% DMG",
		CARD_RAGE_NAME = "Rage",
		CARD_RAGE_DESC = "+43% Speed",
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
		TALENT_MELEE_DESC = "+6% Salud y DPS",
		TALENT_ARCHER_NAME = "Arqueros",
		TALENT_ARCHER_DESC = "+6% Salud y DPS",
		TALENT_GOLD_NAME = "Botin",
		TALENT_GOLD_DESC = "+8% Oro",
		TALENT_START_NAME = "Descuento",
		TALENT_START_DESC = "-3% Costo",
		TALENT_LV = "Niv. {lv}",
		MAX = "MAX",
		CHEST_TITLE = "ELIGE UNA CARTA",
		CARD_UPGRADE_NAME = "Mejora",
		CARD_UPGRADE_DESC = "+1 Nivel",
		CARD_CLONE_NAME = "Clonar",
		CARD_CLONE_DESC = "x2 Escuadron",
		CARD_MORPH_NAME = "Cambio",
		CARD_MORPH_DESC = "Cambiar Tipo",
		CARD_SHIELD_NAME = "Escudo",
		CARD_SHIELD_DESC = "+40% Escudo",
		CARD_FIRE_NAME = "Fuego",
		CARD_FIRE_DESC = "+40% Dano",
		CARD_RAGE_NAME = "Furia",
		CARD_RAGE_DESC = "+43% Vel.",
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
		TALENT_MELEE_DESC = "+6% Vida & DPS",
		TALENT_ARCHER_NAME = "Arqueiros",
		TALENT_ARCHER_DESC = "+6% Vida & DPS",
		TALENT_GOLD_NAME = "Recompensa",
		TALENT_GOLD_DESC = "+8% Ouro",
		TALENT_START_NAME = "Desconto",
		TALENT_START_DESC = "-3% Custo",
		TALENT_LV = "Niv. {lv}",
		MAX = "MAX",
		CHEST_TITLE = "ESCOLHA CARTA",
		CARD_UPGRADE_NAME = "Melhoria",
		CARD_UPGRADE_DESC = "+1 Tier",
		CARD_CLONE_NAME = "Clone",
		CARD_CLONE_DESC = "x2 Tropas",
		CARD_MORPH_NAME = "Troca",
		CARD_MORPH_DESC = "Trocar Tipo",
		CARD_SHIELD_NAME = "Escudo",
		CARD_SHIELD_DESC = "+40% Escudo",
		CARD_FIRE_NAME = "Fogo",
		CARD_FIRE_DESC = "+40% Dano",
		CARD_RAGE_NAME = "Furia",
		CARD_RAGE_DESC = "+43% Vel.",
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
		TALENT_MELEE_DESC = "+6% Can & Hasar",
		TALENT_ARCHER_NAME = "Okcular",
		TALENT_ARCHER_DESC = "+6% Can & Hasar",
		TALENT_GOLD_NAME = "Ganimet",
		TALENT_GOLD_DESC = "+8% Altin",
		TALENT_START_NAME = "Indirim",
		TALENT_START_DESC = "-3% Maliyet",
		TALENT_LV = "Sv. {lv}",
		MAX = "MAKS",
		CHEST_TITLE = "KART SEC",
		CARD_UPGRADE_NAME = "Yukselt",
		CARD_UPGRADE_DESC = "+1 Asama",
		CARD_CLONE_NAME = "Klon",
		CARD_CLONE_DESC = "x2 Birlik",
		CARD_MORPH_NAME = "Donusum",
		CARD_MORPH_DESC = "Tur Degis",
		CARD_SHIELD_NAME = "Kalkan",
		CARD_SHIELD_DESC = "+40% Kalkan",
		CARD_FIRE_NAME = "Ates",
		CARD_FIRE_DESC = "+40% Hasar",
		CARD_RAGE_NAME = "Ofke",
		CARD_RAGE_DESC = "+43% Hiz",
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
		TALENT_MELEE_DESC = "+6% Mau & DPS",
		TALENT_ARCHER_NAME = "Cung thu",
		TALENT_ARCHER_DESC = "+6% Mau & DPS",
		TALENT_GOLD_NAME = "Chien loi",
		TALENT_GOLD_DESC = "+8% Vang",
		TALENT_START_NAME = "Giam gia",
		TALENT_START_DESC = "-3% Gia",
		TALENT_LV = "Cap {lv}",
		MAX = "TOI DA",
		CHEST_TITLE = "CHON MOT THE",
		CARD_UPGRADE_NAME = "Nang cap",
		CARD_UPGRADE_DESC = "+1 Cap",
		CARD_CLONE_NAME = "Nhan ban",
		CARD_CLONE_DESC = "x2 Doi",
		CARD_MORPH_NAME = "Bien doi",
		CARD_MORPH_DESC = "Doi Loai",
		CARD_SHIELD_NAME = "Khien",
		CARD_SHIELD_DESC = "+40% Giap",
		CARD_FIRE_NAME = "Lua",
		CARD_FIRE_DESC = "+40% Sat thuong",
		CARD_RAGE_NAME = "Cuong no",
		CARD_RAGE_DESC = "+43% Toc do",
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
		TALENT_MELEE_DESC = "+6% HP и урон",
		TALENT_ARCHER_NAME = "Лучники",
		TALENT_ARCHER_DESC = "+6% HP и урон",
		TALENT_GOLD_NAME = "Добыча",
		TALENT_GOLD_DESC = "+8% золота",
		TALENT_START_NAME = "Скидка",
		TALENT_START_DESC = "-3% цена найма",
		TALENT_LV = "Ур. {lv}",
		MAX = "МАКС",
		CHEST_TITLE = "ВЫБЕРИ КАРТУ",
		CARD_UPGRADE_NAME = "Апгрейд",
		CARD_UPGRADE_DESC = "+1 Тир",
		CARD_CLONE_NAME = "Клон",
		CARD_CLONE_DESC = "x2 Отряд",
		CARD_MORPH_NAME = "Смена",
		CARD_MORPH_DESC = "Сменить тип",
		CARD_SHIELD_NAME = "Щит",
		CARD_SHIELD_DESC = "+40% Щит",
		CARD_FIRE_NAME = "Огонь",
		CARD_FIRE_DESC = "+40% Урон",
		CARD_RAGE_NAME = "Ярость",
		CARD_RAGE_DESC = "+43% Скор.",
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
		TALENT_MELEE_DESC = "+6% LP & DPS",
		TALENT_ARCHER_NAME = "Bogenschuetzen",
		TALENT_ARCHER_DESC = "+6% LP & DPS",
		TALENT_GOLD_NAME = "Beute",
		TALENT_GOLD_DESC = "+8% Gold",
		TALENT_START_NAME = "Rabatt",
		TALENT_START_DESC = "-3% Kosten",
		TALENT_LV = "St. {lv}",
		MAX = "MAX",
		CHEST_TITLE = "KARTE WAEHLEN",
		CARD_UPGRADE_NAME = "Upgrade",
		CARD_UPGRADE_DESC = "+1 Rang",
		CARD_CLONE_NAME = "Klon",
		CARD_CLONE_DESC = "x2 Trupp",
		CARD_MORPH_NAME = "Tausch",
		CARD_MORPH_DESC = "Typ tauschen",
		CARD_SHIELD_NAME = "Schild",
		CARD_SHIELD_DESC = "+40% Schild",
		CARD_FIRE_NAME = "Feuer",
		CARD_FIRE_DESC = "+40% Schaden",
		CARD_RAGE_NAME = "Wut",
		CARD_RAGE_DESC = "+43% Tempo",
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
		TALENT_MELEE_DESC = "+6% PV & DPS",
		TALENT_ARCHER_NAME = "Archers",
		TALENT_ARCHER_DESC = "+6% PV & DPS",
		TALENT_GOLD_NAME = "Butin",
		TALENT_GOLD_DESC = "+8% Or",
		TALENT_START_NAME = "Rabais",
		TALENT_START_DESC = "-3% Cout",
		TALENT_LV = "Niv. {lv}",
		MAX = "MAX",
		CHEST_TITLE = "CHOISIR CARTE",
		CARD_UPGRADE_NAME = "Ameliorer",
		CARD_UPGRADE_DESC = "+1 Rang",
		CARD_CLONE_NAME = "Clone",
		CARD_CLONE_DESC = "x2 Escouade",
		CARD_MORPH_NAME = "Echange",
		CARD_MORPH_DESC = "Changer Type",
		CARD_SHIELD_NAME = "Bouclier",
		CARD_SHIELD_DESC = "+40% Bouclier",
		CARD_FIRE_NAME = "Feu",
		CARD_FIRE_DESC = "+40% Degats",
		CARD_RAGE_NAME = "Rage",
		CARD_RAGE_DESC = "+43% Vitesse",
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
		TALENT_MELEE_DESC = "+6% Salute & DPS",
		TALENT_ARCHER_NAME = "Arcieri",
		TALENT_ARCHER_DESC = "+6% Salute & DPS",
		TALENT_GOLD_NAME = "Bottino",
		TALENT_GOLD_DESC = "+8% Oro",
		TALENT_START_NAME = "Sconto",
		TALENT_START_DESC = "-3% Costo",
		TALENT_LV = "Liv. {lv}",
		MAX = "MAX",
		CHEST_TITLE = "SCEGLI CARTA",
		CARD_UPGRADE_NAME = "Potenzia",
		CARD_UPGRADE_DESC = "+1 Livello",
		CARD_CLONE_NAME = "Clona",
		CARD_CLONE_DESC = "x2 Squadra",
		CARD_MORPH_NAME = "Scambia",
		CARD_MORPH_DESC = "Cambia Tipo",
		CARD_SHIELD_NAME = "Scudo",
		CARD_SHIELD_DESC = "+40% Scudo",
		CARD_FIRE_NAME = "Fuoco",
		CARD_FIRE_DESC = "+40% Danni",
		CARD_RAGE_NAME = "Furia",
		CARD_RAGE_DESC = "+43% Vel.",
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
		TALENT_MELEE_DESC = "+6% HP & DPS",
		TALENT_ARCHER_NAME = "弓兵",
		TALENT_ARCHER_DESC = "+6% HP & DPS",
		TALENT_GOLD_NAME = "戦利品",
		TALENT_GOLD_DESC = "+8% ゴールド",
		TALENT_START_NAME = "割引",
		TALENT_START_DESC = "-3% コスト",
		TALENT_LV = "Lv. {lv}",
		MAX = "最大",
		CHEST_TITLE = "カードを選択",
		CARD_UPGRADE_NAME = "強化",
		CARD_UPGRADE_DESC = "+1 ランク",
		CARD_CLONE_NAME = "複製",
		CARD_CLONE_DESC = "部隊 x2",
		CARD_MORPH_NAME = "変換",
		CARD_MORPH_DESC = "兵種変更",
		CARD_SHIELD_NAME = "盾",
		CARD_SHIELD_DESC = "+40% シールド",
		CARD_FIRE_NAME = "炎",
		CARD_FIRE_DESC = "+40% 攻撃力",
		CARD_RAGE_NAME = "狂気",
		CARD_RAGE_DESC = "+43% 速度",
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
		TALENT_MELEE_DESC = "+6% 生命与伤害",
		TALENT_ARCHER_NAME = "弓箭手",
		TALENT_ARCHER_DESC = "+6% 生命与伤害",
		TALENT_GOLD_NAME = "战利品",
		TALENT_GOLD_DESC = "+8% 金币",
		TALENT_START_NAME = "折扣",
		TALENT_START_DESC = "-3% 招募费",
		TALENT_LV = "等级 {lv}",
		MAX = "满级",
		CHEST_TITLE = "选择卡牌",
		CARD_UPGRADE_NAME = "升级",
		CARD_UPGRADE_DESC = "+1 阶级",
		CARD_CLONE_NAME = "复制",
		CARD_CLONE_DESC = "双倍部队",
		CARD_MORPH_NAME = "转换",
		CARD_MORPH_DESC = "切换兵种",
		CARD_SHIELD_NAME = "护盾",
		CARD_SHIELD_DESC = "+40% 护盾",
		CARD_FIRE_NAME = "火焰",
		CARD_FIRE_DESC = "+40% 伤害",
		CARD_RAGE_NAME = "狂暴",
		CARD_RAGE_DESC = "+43% 攻速",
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
		TALENT_MELEE_DESC = "+6% 체력 & DPS",
		TALENT_ARCHER_NAME = "궁수",
		TALENT_ARCHER_DESC = "+6% 체력 & DPS",
		TALENT_GOLD_NAME = "보상",
		TALENT_GOLD_DESC = "+8% 골드",
		TALENT_START_NAME = "할인",
		TALENT_START_DESC = "-3% 비용",
		TALENT_LV = "Lv. {lv}",
		MAX = "최대",
		CHEST_TITLE = "카드 선택",
		CARD_UPGRADE_NAME = "강화",
		CARD_UPGRADE_DESC = "+1 티어",
		CARD_CLONE_NAME = "복제",
		CARD_CLONE_DESC = "부대 x2",
		CARD_MORPH_NAME = "변환",
		CARD_MORPH_DESC = "병종 변경",
		CARD_SHIELD_NAME = "방패",
		CARD_SHIELD_DESC = "+40% 보호막",
		CARD_FIRE_NAME = "화염",
		CARD_FIRE_DESC = "+40% 공격력",
		CARD_RAGE_NAME = "분노",
		CARD_RAGE_DESC = "+43% 속도",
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
