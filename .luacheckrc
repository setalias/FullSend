std = "lua51"
max_line_length = 120
-- Libs/BagsNastyEngine is checked in BagsNasty's own repository.
exclude_files = { "tools/**", ".luacheckrc", "Libs/LibStub/**", "Libs/BagsNastyEngine/**" }

-- Globals the addon defines.
globals = {
	"FullSendDB",
	"SLASH_FULLSEND1",
	"SLASH_FULLSEND2",
	"SLASH_FULLSEND3",
	"SLASH_FULLSEND4",
	"SlashCmdList",
}

-- Game API the addon reads.
read_globals = {
	-- Read once, on FullSend's first run, to bring over what BagsNasty's mail list saved.
	"BagsNastyDB",
	"GetLocale",
	"UnitFullName",
	"UnitName",
	"GetNormalizedRealmName",
	"GetRealmName",
	"UNKNOWNOBJECT",
	"GOLD_AMOUNT_SYMBOL",
	"SILVER_AMOUNT_SYMBOL",
	"COPPER_AMOUNT_SYMBOL",
	"LibStub",
	"issecretvalue",
	"C_AddOns",
	"C_Item",
	"C_Container",
	"C_Timer",
	"CreateFrame",
	"UIParent",
	"UISpecialFrames",
	"DEFAULT_CHAT_FRAME",
	"InCombatLockdown",
	"Minimap",
	"GameTooltip",
	"PlaySound",
	"SOUNDKIT",
	"GetCursorPosition",
	"date",
	"wipe",
	"GetTime",
	"unpack",
	"hooksecurefunc",
	"GetCoinTextureString",
	"Auctionator",
	"NUM_TOTAL_EQUIPPED_BAG_SLOTS",
	"NUM_BAG_SLOTS",
	"C_CurrencyInfo",
	"IsControlKeyDown",
	"IsShiftKeyDown",
}

-- Translations: one text per line, however long. In the code, a translated text stays one
-- string too (the translation table is keyed by it): mark such a line "-- luacheck: no max line length".
files["Locales/**"] = { max_line_length = false }

files["tests/**"] = {
	globals = { "_G" },
	allow_defined_top = true,
	max_line_length = false,
	ignore = { "111", "112", "113", "122", "142", "143", "211", "212" },
}
