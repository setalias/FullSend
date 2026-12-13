-- What tools/check-locales.lua checks in FullSend: the files whose L["..."] texts need a
-- translation. The BagsNasty engine shows nothing of its own here.
return {
	code = { "Core.lua", "Mail.lua", "MailBox.lua", "MailPanel.lua", "Others.lua", "Settings.lua" },
}
