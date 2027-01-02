-- FullSend test suite. Run from the repository root:  lua5.1 tests/run.lua
-- Exits non-zero when any test fails.

package.path = "./tests/?.lua;" .. package.path
local Mock = require("mock")
Mock.root = "./"

local passed, failed = 0, 0

local function test(name, fn)
	local ok, err = pcall(fn)
	if ok then
		passed = passed + 1
	else
		failed = failed + 1
		print("FAIL " .. name .. "\n     " .. tostring(err))
	end
end

local function eq(actual, expected, what)
	if actual ~= expected then
		error(("%s: expected %s, got %s"):format(what or "value", tostring(expected), tostring(actual)), 2)
	end
end

local function ok(value, what)
	if not value then
		error((what or "expected a true value"), 2)
	end
end

local function has(text, part, what)
	if type(text) ~= "string" or not text:find(part, 1, true) then
		error(("%s: %q not found in:\n%s"):format(what or "text", part, tostring(text)), 2)
	end
end

local function hasnt(text, part, what)
	if type(text) == "string" and text:find(part, 1, true) then
		error(("%s: %q should not appear"):format(what or "text", part), 2)
	end
end

local function chatHas(part)
	for _, line in ipairs(Mock.chat) do
		if line:find(part, 1, true) then
			return true
		end
	end
	return false
end

-- True when a line of the FullSend log (/fs log) contains part.
local function logHas(ns, part)
	for _, line in ipairs(ns.db.log or {}) do
		if line:find(part, 1, true) then
			return true
		end
	end
	return false
end


local LINEN = { name = "Linen Cloth", quality = 1, sellPrice = 13, typeName = "Trade Goods", subtypeName = "Cloth", reagent = true }
local FANG = { name = "Broken Fang", quality = 0, sellPrice = 5, typeName = "Miscellaneous", subtypeName = "Junk" }
local SCROLL = { name = "Dusty Scroll", quality = 1, sellPrice = 0, classID = 12, typeName = "Quest", subtypeName = "Quest" }
local SEED = { name = "Seed of Life", quality = 1, sellPrice = 0, classID = 12, typeName = "Quest", subtypeName = "Quest" }
local BOOK = { name = "Arcanic Systems Manual", quality = 1, sellPrice = 0, classID = 5, typeName = "Reagent",
	subtypeName = "Reagent" }
local TOKEN = { name = "Dented Token", quality = 1, sellPrice = 0, classID = 12, typeName = "Quest", subtypeName = "Quest" }
local TROPHY = { name = "Tusk Trophy", quality = 1, sellPrice = 40, classID = 15, typeName = "Miscellaneous",
	subtypeName = "Other" }
local LETTER = { name = "Sealed Letter", quality = 1, sellPrice = 0, classID = 12, typeName = "Quest", subtypeName = "Quest" }

-- QuestieDB data for the quest tests. Field shapes follow QuestieDB's quest, item and NPC keys.
local function QuestWorld()
	local state = Mock.DefaultState()
	state.level = 49
	state.areas = { [1497] = "Undercity", [1519] = "Stormwind City", [17] = "The Barrens" }
	state.factions = { [68] = "Undercity" }
	state.questieData = {
		quests = {
			[7066] = { name = "Seed of Life", questLevel = 52, requiredLevel = 45, objectives = { nil, nil, { { 17760 } } },
				finishedBy = { { 3516 } } },
			[78145] = { name = "Arcanic Systems Manual", questLevel = 20, requiredLevel = 1,
				objectives = { nil, nil, { { 209847 } } }, finishedBy = { { 211022, 211033 } },
				reputationReward = { { 68, 250 } } },
			[1001] = { name = "Tokens of the Past", questLevel = 30, objectives = { nil, nil, { { 5001 } } } },
			[1002] = { name = "Old Trophies", questLevel = 30, objectives = { nil, nil, { { 5002 } } } },
			[1003] = { name = "Daily Tokens", questLevel = 45, objectives = { nil, nil, { { 5003 } } },
				questFlags = 4096 },
			[1004] = { name = "Alliance Only", questLevel = 45, requiredRaces = 1, objectives = { nil, nil, { { 5004 } } } },
			[1005] = { name = "Path A", questLevel = 45, exclusiveTo = { 1006 }, objectives = { nil, nil, { { 5005 } } } },
			[1006] = { name = "Path B", questLevel = 45, exclusiveTo = { 1005 } },
			[635] = { name = "Crystal in the Mountains", questLevel = 35, startedBy = { nil, nil, { 4614 } },
				sourceItemId = 4614 },
			[1008] = { name = "A Gift of Gear", questLevel = 30, startedBy = { nil, nil, { 5008 } } },
			[3517] = { name = "Stealing Knowledge", questLevel = 52, objectives = { nil, nil, { { 10538 } } } },
			[3518] = { name = "Delivery to Magatha", questLevel = 52, sourceItemId = 10538, preQuestSingle = { 3517 },
				finishedBy = { { 4046 } } },
			[1011] = { name = "Gahz'ridian", questLevel = 46, sourceItemId = 5011, objectives = { nil, nil, { { 8072 } } } },
			[7067] = { name = "The Pariah's Instructions", questLevel = 48, objectives = { nil, nil, { { 17758 } } },
				sourceItemId = 17781, requiredSourceItems = { 17757, 17761, 17762, 17763, 17764, 17765 } },
			[1020] = { name = "Cloth Turn-in", questLevel = 30, questFlags = 4096, objectives = { nil, nil, { { 4338 } } } },
			[1021] = { name = "Shredder Parts", questLevel = 40, objectives = { nil, nil, { { 3575 } } } },
			[1010] = { name = "Shaman Calling", questLevel = 30, requiredClasses = 64, objectives = { nil, nil, { { 5010 } } } },
			[1007] = { name = "A Sealed Letter", questLevel = 48, startedBy = { nil, nil, { 5007 } },
				finishedBy = { { 3000 } } },
		},
		items = {},
		npcs = {
			[3516] = { name = "Arch Druid Fandral Staghelm", zoneID = 1657, spawns = {}, friendlyToFaction = "A" },
			[211022] = { name = "Owen Thadd", subName = "Librarian", zoneID = 1497,
				spawns = { [1497] = { { 73.2, 33.6 } } }, friendlyToFaction = "H" },
			[211033] = { name = "Garion Wendell", subName = "Librarian", zoneID = 1519,
				spawns = { [1519] = { { 52.6, 72.4 } } }, friendlyToFaction = "A" },
			[4046] = { name = "Magatha Grimtotem", subName = "Elder Crone", zoneID = 1638,
				spawns = { [1638] = { { 70.2, 31.4 } } }, friendlyToFaction = "H" },
			[3000] = { name = "Gruff Courier", zoneID = 17, spawns = { [17] = { { 51.0, 30.2 } } }, friendlyToFaction = "AH" },
		},
	}
	return state
end

local function Verdict(ns, itemID)
	local a = ns.snapshot.assessment
	return a and a.byItem[itemID]
end

-- ---------------------------------------------------------------- mail tool

local HERB = { name = "Peacebloom", quality = 1, sellPrice = 10, classID = 7, subclassID = 9 }
local ORE = { name = "Copper Ore", quality = 1, sellPrice = 5, classID = 7, subclassID = 7 }
local GREEN = { name = "Bandit Cloak", quality = 2, sellPrice = 300, classID = 4, subclassID = 1, equipLoc = "INVTYPE_CLOAK" }

-- A world with a herb quest in the log, materials, gear and things that must stay home.
-- A new recipient starts with nothing selected: selects the materials for the picked one, as
-- older tests expect (the kinds marked on in Mail.CATEGORIES).
local function Materials(ns)
	local picks = ns.MailPanel.Picks()
	for _, def in ipairs(ns.Mail.CATEGORIES) do
		picks[def.key] = def.on == true
	end
	ns.MailPanel.Refresh()
end

local function MailWorld()
	local state = QuestWorld()
	state.questieData.quests[2001] = { name = "Flowers for Mara", questLevel = 49, objectives = { nil, nil, { { 2447 } } } }
	state.quests = { { questID = 2001, title = "Flowers for Mara", level = 49, objectives = {
		{ text = "0/10 Peacebloom", type = "item", finished = false },
	} } }
	Mock.Put(state, 0, 1, 2447, 20, HERB)
	Mock.Put(state, 0, 2, 2447, 5, HERB)
	Mock.Put(state, 0, 3, 2770, 20, ORE)
	Mock.Put(state, 0, 4, 2770, 20, ORE, { bound = true }) -- soulbound never goes
	Mock.Put(state, 0, 5, 9001, 1, FANG) -- grey junk is not mail
	Mock.Put(state, 0, 6, 8001, 1, GREEN)
	Mock.Put(state, 0, 7, 17760, 1, { name = "Seed of Life", quality = 1, sellPrice = 0, classID = 12 })
	return state
end

test("mail plan: kinds, what a quest keeps, soulbound and unticked rows stay", function()
	local ns = Mock.Login(MailWorld())
	local plan = ns.Mail.Plan(ns.snapshot, { HERB = true, ORE = true }, {})
	local keys = {}
	for _, cat in ipairs(plan.categories) do
		keys[#keys + 1] = cat.key .. ":" .. cat.stacks
	end
	eq(table.concat(keys, ","), "HERB:1,ORE:1,GREEN:1,JUNK:1,KEPT:1", "every unbound item has a kind, in order")
	eq(plan.sendable, 5, "stacks of every kind")
	eq(plan.stacks, 2, "the green is not ticked")
	eq(plan.letters, 1)
	local herb = plan.categories[1].rows[1]
	eq(herb.count, 15, "25 Peacebloom, the quest keeps 10")
	eq(herb.held, 10)
	eq(herb.slots[1].count, 15, "off the big stack")
	eq(herb.slots[1].split, true, "a split, not the whole stack")
	local ore = plan.categories[2].rows[1]
	eq(ore.count, 20, "only the unbound ore")
	-- An unticked row stays.
	local less = ns.Mail.Plan(ns.snapshot, { HERB = true, ORE = true }, { [ore.itemID] = true })
	eq(less.stacks, 1)
	eq(less.categories[2].rows[1].skipped, true)
	-- Always keep stays.
	ns.Assess.ToggleMark(2770, nil, "Copper Ore")
	ns.ScanNow("test")
	local marked = ns.Mail.Plan(ns.snapshot, { HERB = true, ORE = true }, {})
	eq(#marked.categories, 4, "marked ore is no longer under Ore")
	eq(marked.stacks, 1)
	local kept = marked.categories[4]
	eq(kept.key, "KEPT")
	eq(#kept.rows, 2, "the quest item and the always keep ore: offered apart, not ticked")
	eq(ns.Mail.Plan(ns.snapshot, { KEPT = true }, {}).stacks, 2, "and they go when the player ticks them")
	-- A kind taken off the list on the Mail page is neither shown nor sent.
	local hidden = ns.Mail.Plan(ns.snapshot, { HERB = true, KEPT = true }, {}, { KEPT = true })
	eq(#hidden.categories, 3)
	eq(hidden.stacks, 1)
end)

test("mail list: keep some on hand, only the excess goes", function()
	local ns = Mock.Login(MailWorld())
	local base = ns.Mail.Plan(ns.snapshot, { ORE = true }, {})
	local ore = base.categories[2].rows[1]
	eq(ore.count, 20, "the unbound stack of 40 carried")
	-- 40 in the bags (20 of them soulbound): keep 25 on hand, 15 go.
	local plan = ns.Mail.Plan(ns.snapshot, { ORE = true }, {}, nil, { [ore.itemID] = 25 })
	local row = plan.categories[2].rows[1]
	eq(row.count, 15)
	eq(row.keep, 25)
	eq(row.slots[1].split, true)
	-- Keep more than there is: nothing goes, the row stays so the number can be changed.
	local none = ns.Mail.Plan(ns.snapshot, { ORE = true }, {}, nil, { [ore.itemID] = 100 })
	eq(none.categories[2].rows[1].count, 0)
	eq(none.categories[2].state, "none")
	eq(none.stacks, 0)
	-- The window saves it for the sending character.
	ns.MailPanel.Show()
	ns.MailPanel.SetKeep(ore.itemID, 25)
	eq(ns.MailPanel.Keep()[ore.itemID], 25)
	ns.MailPanel.EditKeep(ore.itemID)
	ns.MailPanel.SetKeep(ore.itemID, 0)
	eq(ns.MailPanel.Keep()[ore.itemID], nil, "0 takes the limit off")
end)

test("built into BagsNasty: a one-time note at the first Send Mail tab, with a button that turns the list off", function()
	local ns = Mock.Login(MailWorld())
	local P = ns.MailPanel
	-- The addon of its own never shows it.
	Mock.Fire("MAIL_SHOW")
	P.OnSendTab(true)
	eq(P.IntroShown(), nil, "not for the standalone addon")
	eq(ns.db.introSeen, nil)
	P.Hide()
	-- The built-in copy: not at the mailbox, once at the Send Mail tab.
	ns.builtIn = true
	ok(P.IntroDue())
	Mock.Fire("MAIL_SHOW")
	eq(P.IntroShown(), nil, "the mailbox alone does not show it")
	P.OnSendTab(true)
	local intro = P.IntroShown()
	ok(intro, "shown at the Send Mail tab")
	ok(intro.text:GetText():find("included with BagsNasty", 1, true), "sandy's line")
	eq(ns.db.introSeen, true, "remembered for the account")
	ok(not P.IntroDue(), "never again")
	-- Its button turns the mail list off, as the power button does, and closes the note.
	P.Show()
	intro.buttons[1]:GetScript("OnClick")(intro.buttons[1])
	eq(ns.db.mailEnabled, false)
	eq(P.IsShown(), false, "the list closes")
	eq(P.IntroShown(), nil, "and the note")
	-- /fs intro shows it again, whatever was seen.
	SlashCmdList.FULLSEND("intro")
	ok(P.IntroShown() == intro, "the same note again")
	ns.db.mailEnabled = true
	ns.builtIn = false
end)

test("mail list: right-click the header for the text size, by its number", function()
	local ns = Mock.Login(MailWorld())
	local P = ns.MailPanel
	P.Show()
	eq(P.FontSize(), 11, "the standard size")
	-- The menu lists point sizes, not words.
	local labels, picks = {}, {}
	_G.MenuUtil = { CreateContextMenu = function(owner, gen)
		gen(owner, { CreateTitle = function() end, CreateRadio = function(_, label, _, pick)
			labels[#labels + 1] = label
			picks[label] = pick
		end })
		return {}
	end }
	P.HeaderMenu({})
	_G.MenuUtil = nil
	eq(table.concat(labels, " "), "9 10 11 12 13 14 16 18")
	picks["14"]()
	eq(ns.db.mailFont, 14, "saved")
	eq(P.FontSize(), 14)
	-- No menus on this client: each right-click takes the next size.
	P.HeaderMenu({})
	eq(P.FontSize(), 16)
	P.SetFontSize(11)
end)

test("mail list: a send or keep number is for the item, shared over its separate copies", function()
	local ns = Mock.Login(MailWorld())
	-- The ore a second time as a group of its own, the way two bags of one kind are listed.
	local snap, ore = {}, nil
	for k, v in pairs(ns.snapshot) do
		snap[k] = v
	end
	snap.groups = {}
	for i, g in ipairs(ns.snapshot.groups) do
		snap.groups[i] = g
		if g.itemID == 2770 then
			ore = g
		end
	end
	local twin = {}
	for k, v in pairs(ore) do
		twin[k] = v
	end
	twin.key = tostring(ore.key) .. "~2"
	twin.stacks = { { bag = 1, slot = 1, count = 20, isBound = false, icon = ore.stacks[1].icon } }
	twin.count = 20
	snap.groups[#snap.groups + 1] = twin
	local function Ore(plan)
		local rows = {}
		for _, cat in ipairs(plan.categories) do
			for _, row in ipairs(cat.rows) do
				if row.itemID == 2770 then
					rows[#rows + 1] = row
				end
			end
		end
		return rows
	end
	-- Send 5: five go from the first copy, the other stays listed, idle.
	local rows = Ore(ns.Mail.Plan(snap, { ORE = true }, {}, nil, nil, { send = { [2770] = 5 } }))
	eq(#rows, 2)
	eq(rows[1].count, 5)
	eq(rows[1].rest, nil)
	eq(rows[2].count, 0, "not five more")
	eq(rows[2].stacks, 0)
	eq(rows[2].rest, true, "the copy that stays goes dim")
	-- Send 25: the first copy whole, five of the second.
	rows = Ore(ns.Mail.Plan(snap, { ORE = true }, {}, nil, nil, { send = { [2770] = 25 } }))
	eq(rows[1].count + rows[2].count, 25)
	eq(rows[2].rest, nil)
	-- Keep: the number is kept once, not once per copy.
	local carried = 0
	for _, g in ipairs(snap.groups) do
		if g.itemID == 2770 then
			for _, st in ipairs(g.stacks) do
				carried = carried + st.count
			end
		end
	end
	rows = Ore(ns.Mail.Plan(snap, { ORE = true }, {}, nil, { [2770] = 10 }))
	local free = Ore(ns.Mail.Plan(snap, { ORE = true }, {}))
	local kept = (free[1].count + free[2].count) - (rows[1].count + rows[2].count)
	ok(kept <= 10 and carried - (rows[1].count + rows[2].count) >= 10, "ten stay, the rest goes")
end)

test("mail list: send a set number; selections are each character's own", function()
	local ns = Mock.Login(MailWorld())
	local base = ns.Mail.Plan(ns.snapshot, { ORE = true }, {})
	local ore = base.categories[2].rows[1]
	-- 20 could go: send 5, the stack is split.
	local plan = ns.Mail.Plan(ns.snapshot, { ORE = true }, {}, nil, nil, { send = { [ore.itemID] = 5 } })
	local row = plan.categories[2].rows[1]
	eq(row.count, 5)
	eq(row.send, 5)
	eq(row.slots[1].split, true)
	-- More than there is: all of it goes. A send number wins over a keep number.
	plan = ns.Mail.Plan(ns.snapshot, { ORE = true }, {}, nil, { [ore.itemID] = 39 }, { send = { [ore.itemID] = 99 } })
	eq(plan.categories[2].rows[1].count, 20)
	eq(plan.categories[2].rows[1].keep, nil)
	-- The window: right-click, switch the word to send, type the number.
	local P = ns.MailPanel
	local me = ns.MailBox.Me().key
	P.Show()
	P.EditKeep(ore.itemID)
	eq(P.state.keepMode, "send", "an item with no number yet opens on send")
	P.EditKeep(ore.itemID)
	eq(P.state.keepMode, "keep", "right-click again while the box is open: the other word")
	P.EditKeep(ore.itemID)
	eq(P.state.keepMode, "send", "and back")
	P.SetKeep(ore.itemID, 25)
	P.EditKeep(ore.itemID)
	eq(P.state.keepMode, "keep", "an item with a keep number opens on keep")
	P.SwitchMode()
	eq(P.state.keepMode, "send", "Tab: the other word")
	P.SwitchMode("keep")
	eq(P.state.keepMode, "keep", "a click on a word picks it")
	P.SwitchMode("send")
	P.SetKeep(ore.itemID, 5, P.state.keepMode)
	eq(P.Send()[ore.itemID], 5)
	eq(P.Keep()[ore.itemID], nil, "one number or the other")
	P.EditKeep(ore.itemID)
	eq(P.state.keepMode, "send", "and opens on send the next time")
	P.SetKeep(ore.itemID, 0, "send")
	eq(P.Send()[ore.itemID], nil, "0 takes it off")
	-- Typed but not entered: the Send click saves it first, so the number counts.
	P.EditKeep(ore.itemID, "send")
	eq(P.CommitTyping("7"), true)
	eq(P.Send()[ore.itemID], 7, "saved as Enter would")
	eq(P.state.keeping, nil)
	eq(P.CommitTyping("9"), false, "nothing being typed: nothing changes")
	eq(P.Send()[ore.itemID], 7)
	P.SetKeep(ore.itemID, 0, "send")
	-- Saved before selections were per character: every character starts from a copy.
	ns.db.mail.sets["Banker-Testrealm"] = { ORE = true }
	ns.db.mail.folded.ORE = true
	local one, two = ns.Mail.Mine("One-Testrealm"), ns.Mail.Mine("Two-Testrealm")
	eq(ns.Mail.PicksFor("Banker-Testrealm", "One-Testrealm").ORE, true, "carried over")
	eq(ns.Mail.Folded("ORE", "Two-Testrealm"), true)
	ns.Mail.PicksFor("Banker-Testrealm", "One-Testrealm").ORE = false
	ns.Mail.SetFolded("ORE", false, "One-Testrealm")
	eq(two.sets["Banker-Testrealm"].ORE, true, "one character's change leaves the other alone")
	eq(ns.Mail.Folded("ORE", "Two-Testrealm"), true)
	eq(ns.db.mail.sets["Banker-Testrealm"].ORE, true, "and the old account copy")
	ok(one ~= two)
end)

test("mail routes: a routed kind or item always goes to its character; one Send mails each", function()
	local ns = Mock.Login(MailWorld())
	local P = ns.MailPanel
	local route = { routes = { HERB = "Herbie", ["item:2770"] = "Smelter" }, to = "Banker", self = "Thrallson" }
	local plan = ns.Mail.Plan(ns.snapshot, { HERB = true, ORE = true, GREEN = true }, {}, nil, nil, route)
	eq(plan.stacks, 1, "only the green is left for the picked one")
	eq(#plan.routed, 2)
	eq(plan.routed[1].to, "Herbie")
	eq(plan.routed[1].slots[1].count, 15, "the quest's share still stays")
	eq(plan.routed[2].to, "Smelter")
	eq(#plan.jobs, 3)
	eq(plan.jobs[3].to, "Banker", "the picked recipient last")
	eq(plan.allStacks, 3)
	eq(plan.categories[1].route, "Herbie")
	-- Routed to the picked one: goes without a tick. Routed to yourself: no route at all.
	route.to = "Herbie"
	local mine = ns.Mail.Plan(ns.snapshot, {}, {}, nil, nil, route)
	eq(mine.stacks, 1)
	eq(mine.categories[1].state, "all")
	route.self = "Herbie"
	eq(#ns.Mail.Plan(ns.snapshot, {}, {}, nil, nil, route).routed, 1, "only the ore's")
	-- The window: right-click routes to the picked name, the same click takes it off; one Send, two runs.
	Mock.Fire("MAIL_SHOW")
	P.Show()
	P.PickRecipient("Herbie", "friends")
	P.Route("HERB")
	eq(ns.Mail.Routes(ns.MailBox.Me()).HERB, "Herbie")
	P.PickRecipient("Amy", "friends")
	P.Route(nil, 2770)
	P.PickRecipient(nil)
	P.state.to = nil
	has(P.ButtonState(P.Plan()), "2 characters")
	P.SendClick()
	P.SendClick()
	Mock.Fire("MAIL_SEND_SUCCESS")
	Mock.RunTimers()
	Mock.Fire("MAIL_SEND_SUCCESS")
	Mock.RunTimers()
	eq(#Mock.state.mail.sent, 2, "a letter each")
	P.state.to = "Amy"
	P.Route(nil, 2770)
	eq(ns.Mail.Routes(ns.MailBox.Me())["item:2770"], nil, "off again")
end)

test("mail numbers are per recipient; each starts from the old ones; 50 remembered, least used goes", function()
	local ns = Mock.Login(MailWorld())
	local P = ns.MailPanel
	local me = ns.MailBox.Me().key
	-- Saved before numbers were per recipient: one set for the character.
	local db = ns.Mail.DB()
	for _, name in ipairs({ "Banker", "Amy" }) do -- saved money amounts are for your own alts
		ns.db.chars[name .. "-Testrealm"] = { who = { faction = "Horde" } }
	end
	db.keep[me], db.send[me], db.gold[me] = { [2770] = 10 }, { [765] = 3 }, 50000
	P.Show()
	P.PickRecipient("Banker", "alts")
	eq(P.Keep()[2770], 10, "carried over")
	eq(P.Send()[765], 3)
	eq(P.Gold(), 50000)
	P.SetKeep(2770, 4)
	P.SetGold(20000, "send")
	P.PickRecipient("Amy", "friends")
	eq(P.Keep()[2770], 10, "another recipient keeps its own")
	eq(P.Gold(), 50000)
	eq(P.GoldSend(), nil)
	P.PickRecipient("Banker", "alts")
	eq(P.Keep()[2770], 4, "remembered for Banker")
	eq(P.GoldSend(), 20000)
	eq(P.Gold(), nil)
	eq(db.keep[me][2770], 10, "the old copy stays as the seed")
	-- A number typed for one recipient is saved for that one when another is picked.
	P.EditKeep(765, "send")
	P.PickRecipient("Amy", "friends")
	eq(P.state.keeping, nil)
	-- At most 50 recipients; the one used longest ago is forgotten first, using one again keeps it.
	for i = 1, 60 do
		ns.Mail.NumbersFor("R" .. i .. "-Testrealm", me).keep[1] = i
		if i % 10 == 0 then
			P.PickRecipient("Banker", "alts")
			P.Keep()
		end
	end
	local mine = ns.Mail.Mine(me)
	local count = 0
	for key in pairs(mine.numbers) do
		if key ~= "*" then
			count = count + 1
		end
	end
	ok(count <= ns.Mail.MAX_RECIPIENTS, "no more than 50")
	ok(mine.numbers["Banker-Testrealm"] ~= nil, "used again: kept")
	eq(mine.numbers["R60-Testrealm"].keep[1], 60, "the newest kept")
	eq(mine.numbers["R1-Testrealm"], nil, "the oldest forgotten")
	eq(mine.sets["R1-Testrealm"], nil)
end)

test("send N on an item that was left out selects it; keep N does not", function()
	local ns = Mock.Login(MailWorld())
	local P = ns.MailPanel
	P.Show()
	P.PickRecipient("Banker", "alts")
	local function Going()
		local out = {}
		for _, slot in ipairs(P.Plan().slots) do
			out[slot.itemID] = (out[slot.itemID] or 0) + slot.count
		end
		return out
	end
	eq(next(Going()), nil, "nothing selected yet")
	P.EditKeep(2770, "keep")
	P.CommitTyping("4")
	eq(next(Going()), nil, "a keep number selects nothing")
	-- The kind is off: the item alone goes.
	P.EditKeep(2770, "send")
	P.CommitTyping("7")
	eq(Going()[2770], 7, "it goes, that many")
	for itemID in pairs(Going()) do
		eq(itemID, 2770, "and nothing else")
	end
	-- The kind is on, the item marked "don't send".
	Materials(ns)
	P.Skips()[2770] = true
	eq(Going()[2770], nil)
	local others = P.Plan().stacks
	ok(others > 0)
	P.EditKeep(2770, "send")
	P.CommitTyping("5")
	eq(Going()[2770], 5)
	ok(P.Plan().stacks > others, "what was going still goes")
	-- The click that left the box does not take it out again, the next one does.
	eq(P.ClickAdded(2770), true)
	eq(P.ClickAdded(2770), false)
	-- Already going: only the number changes. 0 takes the number off and selects nothing.
	eq(P.SetKeep(2770, 6, "send"), false)
	eq(Going()[2770], 6)
	P.Skips()[2770] = true
	P.SetKeep(2770, 0, "send")
	eq(Going()[2770], nil)
end)

test("Clear: nothing goes to the picked recipient; numbers stay for next time", function()
	local ns = Mock.Login(MailWorld())
	ns.db.chars["Banker-Testrealm"] = { who = { faction = "Horde" } }
	local P = ns.MailPanel
	Mock.Fire("MAIL_SHOW")
	P.Show()
	P.PickRecipient("Banker", "alts")
	eq(P.CanClear(), false, "nothing selected for a new recipient: nothing to clear")
	Materials(ns)
	P.SetKeep(2770, 4)
	P.SetGold(10000, "send")
	ok(P.Plan().stacks > 0)
	eq(P.CanClear(), true)
	P.ClearAll()
	eq(P.Plan().stacks, 0, "nothing goes")
	eq(P.GoldSend(), nil, "no money goes")
	eq(P.Keep()[2770], 4, "the keep number stays")
	eq(P.CanClear(), false)
end)

test("Collapse all is only as wide as its text and Clear sits beside it, not under it", function()
	local ns = Mock.Login(MailWorld())
	Mock.Fire("MAIL_SHOW")
	ns.MailPanel.Show()
	local P = _G.FullSendMail
	eq(P.clear.anchors[1][2], P.all, "placed from the button itself, not from its text")
	local width
	P.all.label.GetStringWidth = function()
		return 59.5
	end
	P.all.SetWidth = function(_, w)
		width = w
	end
	ns.MailPanel.Refresh()
	eq(width, 68, "the text and a little room")
end)

test("mail routes are per character; each one starts from the realm's old shared routes", function()
	local ns = Mock.Login(MailWorld())
	-- Saved before routes were per character: one table for the realm and faction.
	ns.Mail.DB().routes["Testrealm-Horde"] = { HERB = "Herbie" }
	local one = { key = "One-Testrealm", name = "One", realm = "Testrealm", faction = "Horde" }
	local two = { key = "Two-Testrealm", name = "Two", realm = "Testrealm", faction = "Horde" }
	eq(ns.Mail.Routes(one).HERB, "Herbie", "carried over")
	eq(ns.Mail.Routes(two).HERB, "Herbie")
	ns.Mail.Routes(one).HERB = nil
	ns.Mail.Routes(one)["item:2770"] = "Smelter"
	eq(ns.Mail.Routes(one).HERB, nil, "saved for that character")
	eq(ns.Mail.Routes(two).HERB, "Herbie", "the other character keeps its own")
	eq(ns.Mail.Routes(two)["item:2770"], nil)
	eq(ns.db.mail.routes["Testrealm-Horde"].HERB, "Herbie", "the old shared copy stays as the seed")
	eq(ns.db.mail.mine["One-Testrealm"].routes["item:2770"], "Smelter")
	-- The name not known yet: the realm's shared table, as before.
	local nameless = { realm = "Testrealm", faction = "Horde" }
	eq(ns.Mail.Routes(nameless).HERB, "Herbie")
end)

test("mail gold: an alt gets what is over the kept amount, in the last letter", function()
	local state = MailWorld()
	state.money = 1000000 -- 100g
	local ns = Mock.Login(state)
	ns.db.chars["Banker-Testrealm"] = { who = { faction = "Horde", classFile = "WARRIOR", level = 1 } }
	local P = ns.MailPanel
	Mock.Fire("MAIL_SHOW")
	P.Show()
	P.PickRecipient("Banker", "alts")
	eq(P.SendsGold(), false, "nothing set: no gold goes")
	P.SetGold(400000)
	eq(P.SpareGold(), 600000)
	P.ToggleCategory("ORE")
	P.SendClick()
	local letter = Mock.state.mail.sent[1]
	eq(letter.money, 1000000 - 400000 - 30, "100g less the 40g kept and this letter's postage")
	Mock.Fire("MAIL_SEND_SUCCESS")
	Mock.RunTimers()
	eq(ns.MailBox.Job(), nil)
	ok(logHas(ns, "Sent "), "the log names the gold")
	-- Gold alone, with nothing ticked: a letter of its own.
	Mock.state.money = 500000
	ns.ScanNow("test")
	P.ToggleCategory("HERB")
	P.ToggleCategory("HERB")
	local picks = P.Picks()
	for key in pairs(picks) do
		picks[key] = false
	end
	has(P.ButtonState(P.Plan()), "Banker")
	P.SendClick()
	eq(Mock.state.mail.sent[#Mock.state.mail.sent].money, 500000 - 400000 - 30)
	eq(#Mock.state.mail.sent[#Mock.state.mail.sent].items, 0)
	Mock.Fire("MAIL_SEND_SUCCESS")
	-- Less than one silver over: no letter is spent on a few copper.
	local before = #Mock.state.mail.sent
	eq(ns.MailBox.Start("Banker", {}, Mock.state.money - 80), true)
	Mock.RunTimers()
	eq(ns.MailBox.Job(), nil)
	eq(#Mock.state.mail.sent, before, "50c over the kept amount and postage: nothing mailed")
	P.SetGold(nil)
	eq(P.Gold(), nil)
	-- Send a set amount instead: that much goes, never more than is there.
	Mock.state.money = 500000
	P.EditKeep("gold")
	eq(P.state.keepMode, "keep")
	P.SwitchMode("send")
	P.CommitTyping("20")
	eq(P.GoldSend(), 200000, "a bare number is gold")
	eq(P.Gold(), nil, "one number or the other")
	eq(P.SpareGold(), 200000)
	eq(P.SendsGold(), true)
	P.SendClick()
	eq(Mock.state.mail.sent[#Mock.state.mail.sent].money, 200000, "20g, postage on top")
	Mock.Fire("MAIL_SEND_SUCCESS")
	Mock.RunTimers()
	P.SetGold(9000000, "send")
	eq(P.SpareGold(), Mock.state.money, "no more than the character has")
	P.EditKeep("gold")
	eq(P.state.keepMode, "send", "opens on send the next time")
	P.SetGold(0, "send")
	eq(P.SendsGold(), false, "0 sends none")
end)

test("mail gold: silver and copper count; a character with only 70s can mail it", function()
	local state = MailWorld()
	state.money = 7000 -- 70s
	local ns = Mock.Login(state)
	ns.db.chars["Banker-Testrealm"] = { who = { faction = "Horde", classFile = "WARRIOR", level = 1 } }
	local M, P = ns.Mail, ns.MailPanel
	eq(M.ParseMoney("70s"), 7000)
	eq(M.ParseMoney("1g 20s 5c"), 12005)
	eq(M.ParseMoney("1g20s"), 12000)
	eq(M.ParseMoney("12"), 120000, "a bare number is gold")
	eq(M.ParseMoney("0.5"), 5000)
	eq(M.ParseMoney("5 po 3 pa"), 50300, "French coin letters")
	eq(M.ParseMoney("3k"), 3, "German copper")
	eq(M.ParseMoney(""), nil)
	eq(M.ParseMoney("lots"), nil)
	eq(M.ParseMoney("5x"), nil)
	eq(M.MoneyInput(12005), "1g 20s 5c")
	eq(M.MoneyInput(7000), "70s")
	eq(M.MoneyInput(0), "0")
	Mock.Fire("MAIL_SHOW")
	P.Show()
	P.PickRecipient("Banker", "alts")
	P.EditKeep("gold")
	P.CommitTyping("0") -- keep nothing: all of it goes
	eq(P.Gold(), 0)
	eq(P.SpareGold(), 7000, "70s goes")
	eq(P.SendsGold(), true)
	P.SendClick()
	local letter = Mock.state.mail.sent[#Mock.state.mail.sent]
	ok(letter, "a letter went")
	eq(letter.money, 7000 - 30 * math.max(1, #letter.items), "70s less this letter's postage")
	Mock.Fire("MAIL_SEND_SUCCESS")
	Mock.RunTimers()
	-- Send a silver amount.
	Mock.state.money = 7000
	P.EditKeep("gold")
	P.SwitchMode("send")
	P.CommitTyping("25s")
	eq(P.GoldSend(), 2500)
	eq(P.SpareGold(), 2500)
	-- Three boxes, gold, silver and copper, like the game's own mail money.
	eq(M.CoinsCopper("1", "20", "5"), 12005)
	eq(M.CoinsCopper("", "70", ""), 7000)
	eq(M.CoinsCopper("", "", ""), nil, "all empty: no amount")
	local g, sv, c = M.CoinsOf(7005)
	eq(g .. "|" .. sv .. "|" .. c, "|70|5")
	eq((M.CoinsOf(0)), "0")
	local coins = _G.FullSendMail.coins
	P.EditKeep("gold")
	ok(coins:IsShown(), "money opens the three boxes")
	eq(_G.FullSendMail.keepBox:IsShown(), false, "not the one number box")
	eq(coins.s:GetText(), "25", "they open on the saved amount")
	coins.s:SetText("40")
	coins.c:SetText("3")
	P.SendClick()
	eq(P.GoldSend(), 4003, "typed but not entered still counts")
	eq(coins:IsShown(), false)
end)

test("mail gold: someone who is not your alt gets a typed amount, once", function()
	local state = MailWorld()
	state.money = 1000000
	local ns = Mock.Login(state)
	ns.db.chars["Banker-Testrealm"] = { who = { faction = "Horde" } }
	local P = ns.MailPanel
	Mock.Fire("MAIL_SHOW")
	P.Show()
	P.PickRecipient("Stranger", "favs")
	eq(P.ToAlt(), false)
	local line = _G.FullSendMail.items.rows[1]
	ok(line.gold and line:IsShown(), "the money line leads the list")
	line:GetScript("OnClick")(line, "LeftButton")
	eq(P.state.keepMode, "send")
	eq(_G.FullSendMail.words.keep:IsShown(), false, "no keep word: the rest never goes to a stranger")
	eq(_G.FullSendMail.words.send:IsShown(), true)
	P.SwitchMode()
	eq(P.state.keepMode, "send")
	_G.FullSendMail.coins.g:SetText("5")
	P.SendClick()
	eq(#Mock.state.mail.sent, 0, "the first click only asks")
	eq(P.GoldSend(), 50000, "typed but not entered counts")
	eq(P.Going(P.Plan())[1].count, 50000, "what's being sent shows it")
	P.SendClick()
	eq(#Mock.state.mail.sent, 1)
	eq(Mock.state.mail.sent[1].money, 50000)
	Mock.Fire("MAIL_SEND_SUCCESS")
	Mock.RunTimers()
	eq(P.SendsGold(), false, "it went once and is not kept for the next Send")
	-- Never everything over a number, even when asked for.
	P.SetGold(0)
	eq(P.SendsGold(), false)
	-- Someone else picked, or the window closed: the amount is gone.
	P.SetGold(30000, "send")
	P.PickRecipient("Banker", "alts")
	eq(P.SendsGold(), false)
	P.PickRecipient("Stranger", "favs")
	eq(P.SendsGold(), false)
	P.SetGold(30000, "send")
	eq(P.SendsGold(), true)
	_G.FullSendMail:Hide()
	P.Show()
	eq(P.SendsGold(), false)
end)

test("mail gold: amounts saved as whole gold become copper", function()
	local state = MailWorld()
	local ns = Mock.Login(state)
	ns.db.mail = { gold = { ["A-Testrealm"] = 40 }, goldSend = { ["B-Testrealm"] = 3 } }
	local db = ns.Mail.DB()
	eq(db.gold["A-Testrealm"], 400000)
	eq(db.goldSend["B-Testrealm"], 30000)
	eq(ns.Mail.DB().gold["A-Testrealm"], 400000, "only once")
end)

test("mail people: the list opens on the first tab with names", function()
	local state = MailWorld()
	local ns = Mock.Login(state)
	local P = ns.MailPanel
	local Box = ns.MailBox
	local had = { alts = Box.Alts, friends = Box.Friends, guild = Box.Guild }
	Box.Alts = function() return {} end
	Box.Friends = function() return {} end
	Box.Guild = function() return { { name = "Guildie" } } end
	Mock.Fire("MAIL_SHOW")
	P.Show()
	eq(P.state.tab, "guild", "no favorites, alts or friends: Guild")
	P.Hide()
	Box.Friends = function() return { { name = "Pal" } } end
	P.Show()
	eq(P.state.tab, "friends")
	P.Hide()
	Box.Alts, Box.Friends, Box.Guild = had.alts, had.friends, had.guild
end)

test("mail search: typing looks through every tab; Mail can be turned off", function()
	local state = MailWorld()
	state.friends = { { name = "Amy", level = 30, connected = true } }
	state.guild = { { name = "Amber", level = 20, online = true } }
	local ns = Mock.Login(state)
	local P = ns.MailPanel
	P.Show()
	P.state.search = "am"
	local names = {}
	for _, person in ipairs(P.People()) do
		names[#names + 1] = person.name .. ":" .. person.tab
	end
	table.sort(names)
	eq(table.concat(names, ","), "Amber:guild,Amy:friends")
	P.PickFirst()
	ok(P.state.to == "Amy" or P.state.to == "Amber", "Enter picks the first name")
	P.state.search = nil
	P.Hide()
	ns.db.mailEnabled = false
	Mock.Fire("MAIL_SHOW")
	P.OnSendTab(true)
	eq(P.IsShown(), false, "off: the list stays away")
end)

test("mail favorites: starred friends are kept for every character", function()
	local ns = Mock.Login(MailWorld())
	local me = ns.MailBox.Me()
	ns.MailPanel.Show()
	ns.MailPanel.FavClick({ name = "Amy", classFile = "MAGE", level = 30 })
	eq(ns.Mail.IsFavorite(me, "Amy"), true)
	ns.MailPanel.state.tab = "favs"
	eq(ns.MailPanel.People()[1].name, "Amy")
	eq(ns.MailPanel.People()[1].classFile, "MAGE")
	ns.MailPanel.FavClick({ name = "Amy" })
	eq(#ns.MailPanel.People(), 0)
end)

test("mail list: kinds fold and stay folded; the Mail page hides kinds", function()
	local ns = Mock.Login(MailWorld())
	eq(ns.Mail.Folded("HERB"), false, "open by default")
	eq(ns.Mail.Folded("JUNK"), true, "junk starts folded")
	eq(ns.Mail.Folded("KEPT"), true)
	ns.MailPanel.Show()
	ns.MailPanel.ToggleFold("HERB")
	ns.MailPanel.ToggleFold("JUNK")
	eq(ns.db.mail.mine[ns.MailBox.Me().key].folded.HERB, true, "remembered, for this character")
	eq(ns.db.mail.folded.HERB, nil, "not for the account")
	eq(ns.Mail.Folded("JUNK", ns.MailBox.Me().key), false)
	ns.MailPanel.FoldAll()
	ok(ns.MailPanel.AllFolded(), "collapse all")
	ns.MailPanel.FoldAll()
	eq(ns.Mail.Folded("KEPT", ns.MailBox.Me().key), false, "and expand all")
	ns.Settings.Open("mail")
	local page = ns.Settings.pages.mail
	ok(page and page.scroll.shown, "the Mail page opens")
	local grid
	for _, it in ipairs(page.items) do
		grid = grid or rawget(it, "tiles")
	end
	eq(#grid, #ns.Mail.CATEGORIES, "a tile for each kind")
	for _, tile in ipairs(grid) do
		ok(tile.icon.texture, "with a picture")
	end
	grid[1].scripts.OnClick(grid[1])
	eq(ns.Mail.DB().hidden[ns.Mail.CATEGORIES[1].key], true, "a click on a tile hides its kind")
	grid[1].scripts.OnClick(grid[1])
	eq(ns.Mail.DB().hidden[ns.Mail.CATEGORIES[1].key], nil, "and shows it again")
	ns.Mail.DB().hidden.JUNK = true
	for _, cat in ipairs(ns.MailPanel.Plan().categories) do
		ok(cat.key ~= "JUNK", "a hidden kind is off the list")
	end
end)

test("mail: letters of twelve, subjects and held-back rules", function()
	local ns = Mock.Login(Mock.DefaultState())
	local slots = {}
	for i = 1, 26 do
		slots[i] = { bag = 0, slot = i, count = 1, itemID = 1, name = "Thing" }
	end
	local letters = ns.Mail.Letters(slots)
	eq(#letters, 3)
	eq(#letters[1], 12)
	eq(#letters[3], 2)
	eq(ns.Mail.Subject(letters[3]), "Thing and 1 more")
	eq(ns.Mail.Subject({ slots[1] }), "Thing")
	eq(ns.Mail.GoldSubject(1253000), "125g 30s 0c", "a coins-only letter names its amount")
	eq(ns.Mail.GoldSubject(0), "Gold")
	eq(ns.Mail.HeldBack(nil, "x", nil, "HERB"), 0, "no verdict: free to go")
	eq(ns.Mail.HeldBack({ action = "VENDOR" }, "x", nil, "HERB"), 0)
	eq(ns.Mail.HeldBack({ action = "KEEP" }, "x", nil, "HERB"), math.huge, "Keep with no count: all stay")
	eq(ns.Mail.HeldBack({ action = "USE", decidedBy = "LEARNABLE" }, "x", nil, "RECIPE"), 0, "a ticked recipe goes")
	eq(ns.Mail.HeldBack({ action = "USE", decidedBy = "LEARNABLE" }, "x", nil, "OTHER"), math.huge)
	eq(ns.Mail.HeldBack({ action = "KEEP", marked = {} }, "x", nil, "HERB"), math.huge, "always keep")
	eq(ns.Mail.CategoryOf({ classID = 12 }, true), "KEPT", "quest items: apart")
	eq(ns.Mail.CategoryOf({ classID = 15, quality = 0 }, false), "JUNK")
	eq(ns.Mail.CategoryOf({ classID = 15, quality = 1 }, false), "MISC")
	eq(ns.Mail.CategoryOf({ classID = 0, subclassID = 8, quality = 1 }, false), "CONSUMABLE", "a fishing bauble")
	eq(ns.Mail.CategoryOf({ classID = 15, quality = 1 }, true), "AUCTION")
	eq(ns.Mail.CategoryOf({ classID = 4, quality = 1, equipLoc = "INVTYPE_CLOAK" }, false), "GEAR", "white gear")
	eq(ns.Mail.CategoryOf({ classID = 2, quality = 3, equipLoc = "INVTYPE_WEAPON" }, false), "BLUE")
	eq(ns.Mail.CategoryOf({ classID = 0, subclassID = 1 }, false), "POTION")
	eq(ns.Mail.CategoryOf({ classID = 0, subclassID = 5 }, false), "FOOD")
end)

test("mail recipients: alts of this realm and faction, the bank alt first; friends and guild tidied", function()
	local state = Mock.DefaultState()
	state.friends = {
		{ name = "Zed", level = 40, connected = false },
		{ name = "Amy-Testrealm", level = 30, connected = true },
		{ name = "Far-Otherrealm", level = 30, connected = true },
	}
	state.guild = {
		{ name = "Gil-Testrealm", level = 50, online = true, classFile = "MAGE" },
		{ name = "Thrallson-Testrealm", level = 50, online = true, classFile = "SHAMAN" },
	}
	local ns = Mock.Login(state)
	eq(ns.db.chars["Thrallson-Testrealm"].who.faction, "Horde", "this character's who-record is saved")
	ns.db.chars["Banker-Testrealm"] = { who = { faction = "Horde", classFile = "WARRIOR", level = 1 } }
	ns.db.chars["Aaron-Testrealm"] = {} -- never logged in since the tool arrived: listed
	ns.db.chars["Ally-Testrealm"] = { who = { faction = "Alliance" } }
	ns.db.chars["Else-Otherrealm"] = { who = { faction = "Horde" } }
	local function Names(list)
		local out = {}
		for _, p in ipairs(list) do
			out[#out + 1] = p.name
		end
		return table.concat(out, ",")
	end
	eq(Names(ns.MailBox.Alts()), "Aaron,Banker", "same realm and faction, not yourself")
	ns.Mail.ToggleAlt(ns.MailBox.Me(), "Banker")
	eq(Names(ns.MailBox.Alts()), "Banker,Aaron", "the bank alt first")
	eq(ns.Mail.StarredAlts(ns.MailBox.Me()).Banker, true)
	eq(Names(ns.MailBox.Friends()), "Amy,Zed", "this realm only, online first")
	eq(Names(ns.MailBox.Guild()), "Gil", "not yourself")
	eq(Names(ns.Mail.Filter(ns.MailBox.Friends(), " ZE ")), "Zed", "search, any case")
	ns.Mail.ToggleAlt(ns.MailBox.Me(), "Banker")
	eq(next(ns.Mail.StarredAlts(ns.MailBox.Me())), nil, "the same star again takes it off")
end)

test("mail on Forever (no realms, first name and surname): alts, full names, old records move", function()
	local state = Mock.DefaultState()
	state.noRealm = true
	state.name, state.surname = "Rated", "Hex"
	state.friends = { { name = "Zed Zul", level = 40, connected = true } }
	state.guild = {
		{ name = "Gil-Dor", level = 50, online = true, classFile = "MAGE" },
		{ name = "Rated-Hex", level = 54, online = true, classFile = "SHAMAN" },
	}
	state.bnFriends = {
		{ gameAccountInfo = { isOnline = true, clientProgram = "WoW", characterName = "Bn Pal",
			factionName = "Horde", characterLevel = 33, wowProjectID = 18 } },
		{ gameAccountInfo = { isOnline = true, clientProgram = "WoW", characterName = "Enemy Mine",
			factionName = "Alliance", wowProjectID = 18 } },
		{ gameAccountInfo = { isOnline = true, clientProgram = "WoW", characterName = "Retail Guy",
			factionName = "Horde", wowProjectID = 1 } },
		{ gameAccountInfo = { isOnline = true, clientProgram = "App" } },
	}
	Mock.Put(state, 0, 1, 2770, 20, ORE)
	Mock.Put(state, 0, 2, 2447, 20, HERB)
	Mock.Put(state, 0, 3, 2771, 20, { name = "Tin Ore", quality = 1, sellPrice = 25, classID = 7, subclassID = 7 })
	Mock.Put(state, 0, 4, 2772, 20, { name = "Iron Ore", quality = 1, sellPrice = 50, classID = 7, subclassID = 7 })
	local ns = Mock.Boot(state)
	-- Saved by an older version: keys without the surname, a star and ticks on the first name.
	_G.FullSendDB = { version = 1, chars = {
		["Rated-?"] = { specNames = { "resto" } },
		["Broke-?"] = { who = { faction = "Horde", classFile = "ROGUE", level = 1 } },
		["Casual-Trollin"] = { who = { faction = "Horde" } },
		["Casual-Trolln"] = { who = { faction = "Horde" } },
	}, mail = { bank = { ["Hex-Horde"] = "Broke" }, sets = { ["Broke-?"] = { HERB = true } },
		last = { ["Rated-Hex"] = { name = "Broke", tab = "alts" } } } }
	Mock.Fire("PLAYER_LOGIN")
	Mock.RunTimers()
	eq(ns.snapshot.characterKey, "Rated-Hex", "the key carries the surname")
	eq(ns.db.chars["Rated-?"], nil, "the old record moved")
	eq(ns.db.chars["Rated-Hex"].specNames[1], "resto", "with what it held")
	local function Names(list)
		local out = {}
		for _, p in ipairs(list) do
			out[#out + 1] = p.name
		end
		return table.concat(out, ",")
	end
	eq(Names(ns.MailBox.Alts()), "Broke,Casual Trollin,Casual Trolln", "the starred alt first; same first names stay apart")
	eq(ns.db.mail.bank["?-Horde"].Broke, true, "a star saved under the surname-as-realm came over")
	eq(Names(ns.MailBox.Friends()), "Bn Pal,Zed Zul", "same game and side only")
	eq(Names(ns.MailBox.Guild()), "Gil Dor", "not yourself; first and last name, as mail wants it")
	local P = ns.MailPanel
	P.Show()
	eq(P.state.to, "Broke", "the old star still picks the alt")
	Mock.Fire("MAIL_SHOW")
	local text, enabled = P.ButtonState(P.Plan())
	eq(text, "Log in to Broke once first", "a first name alone cannot be mailed on Forever")
	eq(enabled, false)
	Mock.Fire("MAIL_CLOSED")
	-- The alt logs in with this version: its record moves to the full name, star and ticks follow.
	ns.db.chars["Broke-Bobby"], ns.db.chars["Broke-?"] = ns.db.chars["Broke-?"], nil
	P.Hide()
	P.state.to = nil
	P.Show()
	eq(P.state.to, "Broke Bobby", "mailed by full name now")
	eq(P.Picks().HERB, true, "its ticks came along")
	eq(ns.db.mail.mine[ns.MailBox.Me().key].sets["Broke-?"], nil)
	has(P.ButtonState(P.Plan()), "Open a mailbox")
	Mock.Fire("MAIL_SHOW")
	eq(P.ButtonState(P.Plan()), "Send to Broke Bobby")
	-- Starring again takes the old first-name star off; once more puts it on by full name.
	P.StarClick("Broke Bobby")
	eq(next(ns.Mail.StarredAlts(ns.MailBox.Me())), nil)
	-- With no star, the last recipient is picked, by full name even when saved by first name.
	P.Hide()
	P.state.to = nil
	ns.db.mail.last["Rated-Hex"] = { name = "Broke", tab = "alts" }
	P.Show()
	eq(P.state.to, "Broke Bobby")
	P.StarClick("Broke Bobby")
	eq(ns.Mail.StarredAlts(ns.MailBox.Me())["Broke Bobby"], true)
	-- Kinds are ticked, half ticked or empty; what is picked is remembered for the recipient.
	local function Ore()
		for _, cat in ipairs(P.Plan().categories) do
			if cat.key == "ORE" then
				return cat
			end
		end
	end
	eq(Ore().state, "none", "ore is not ticked yet")
	eq(P.Plan().stacks, 1, "only the herbs")
	-- A click on one item of an unticked kind: that item alone goes, the kind is half ticked.
	P.ToggleRow(2771)
	eq(Ore().state, "some")
	eq(P.Plan().stacks, 2, "herbs and the tin")
	eq(ns.db.mail.mine[ns.MailBox.Me().key].skips["Broke-Bobby"][2770], true, "the others are saved as don't send")
	eq(ns.db.mail.mine[ns.MailBox.Me().key].skips["Broke-Bobby"][2771], nil)
	P.Hide()
	P.Show()
	eq(P.Plan().stacks, 2, "the same on the next visit")
	-- Another recipient has its own picks.
	P.PickRecipient("Casual Trollin", "alts")
	eq(Ore().state, "none", "nothing is selected for a new recipient")
	Materials(ns)
	eq(Ore().state, "all")
	P.ToggleRow(2772) -- in a ticked kind: that item is taken out
	eq(Ore().state, "some")
	eq(Ore().rows[2].name, "Iron Ore")
	eq(Ore().rows[2].skipped, true)
	P.ToggleRow(2772)
	eq(Ore().state, "all", "a second click puts it back")
	P.PickRecipient("Broke Bobby", "alts")
	eq(Ore().state, "some", "untouched by the other recipient")
	-- The checkbox: half ticked -> everything -> nothing -> everything.
	P.ToggleCategory("ORE")
	eq(Ore().state, "all")
	eq(P.Plan().stacks, 4)
	P.ToggleCategory("ORE")
	eq(Ore().state, "none")
	P.ToggleCategory("ORE")
	eq(Ore().state, "all")
	-- Taking the last item out unticks the kind.
	P.ToggleRow(2770)
	P.ToggleRow(2771)
	eq(Ore().state, "some")
	P.ToggleRow(2772)
	eq(Ore().state, "none")
	eq(ns.db.mail.mine[ns.MailBox.Me().key].sets["Broke-Bobby"].ORE, false)
	P.ToggleRow(2770)
	eq(P.Plan().stacks, 2, "herbs and the copper")
	P.SendClick()
	eq(Mock.state.mail.sent[1].to, "Broke Bobby", "the address mail takes: first name, space, surname")
end)

test("mail panel: bank alt picked, Send mails letters one by one and logs it", function()
	local state = MailWorld()
	for slot = 8, 16 do -- 9 more stacks: 14 stacks of ore in all, two letters
		Mock.Put(state, 0, slot, 2770, 20, ORE)
	end
	for slot = 1, 4 do
		Mock.Put(state, 1, slot, 2770, 20, ORE)
	end
	local ns = Mock.Login(state)
	ns.db.chars["Banker-Testrealm"] = { who = { faction = "Horde" } }
	ns.Mail.ToggleAlt(ns.MailBox.Me(), "Banker")
	local P = ns.MailPanel
	-- Not at a mailbox: the list shows, the button says so.
	P.Show()
	eq(P.state.to, "Banker", "the bank alt is picked")
	local text, enabled = P.ButtonState(P.Plan())
	eq(enabled, false)
	has(text, "Open a mailbox")
	Mock.Fire("MAIL_SHOW")
	eq(P.Plan().stacks, 0, "nothing goes to a recipient never mailed")
	Materials(ns)
	local plan = P.Plan()
	eq(plan.stacks, 15, "materials selected: 14 ore, 1 split of herbs")
	eq(plan.letters, 2)
	text, enabled = P.ButtonState(plan)
	eq(text, "Send to Banker")
	eq(enabled, true)
	P.SendClick() -- your own alt: one click
	local sent = Mock.state.mail.sent
	eq(#sent, 1, "the first letter went with the click")
	eq(sent[1].to, "Banker")
	eq(#sent[1].items, 12)
	eq(sent[1].items[1], "2447x15", "the herbs the quest does not need")
	eq(ns.MailBox.Job().waiting, true)
	eq(P.ButtonState(P.Plan()), "Stop")
	Mock.Fire("MAIL_SEND_SUCCESS")
	Mock.RunTimers()
	eq(#sent, 2, "the second letter after the first was confirmed")
	eq(#sent[2].items, 3)
	Mock.Fire("MAIL_SEND_SUCCESS")
	Mock.RunTimers()
	eq(ns.MailBox.Job(), nil, "run over")
	ok(logHas(ns, "Mailed 15 stacks to Banker in 2 letters. Postage: 4s 50c."), "logged, with the postage: " .. table.concat(ns.db.log or {}, " / "))
	eq(Mock.state.bags[0].slots[1].count + Mock.state.bags[0].slots[2].count, 10, "ten Peacebloom stayed for the quest")
	ok(Mock.state.bags[0].slots[4], "the soulbound ore stayed")
	ok(Mock.state.bags[0].slots[6], "the green stayed (not ticked)")
	ok(not chatHas("Mailed"), "nothing in chat")
end)

test("what's being sent: lists only what goes, follows the ticks, remembers open or closed", function()
	local state = MailWorld()
	local ns = Mock.Login(state)
	ns.db.chars["Banker-Testrealm"] = { who = { faction = "Horde" } }
	ns.Mail.ToggleAlt(ns.MailBox.Me(), "Banker")
	local P = ns.MailPanel
	Mock.Fire("MAIL_SHOW")
	P.Show()
	Materials(ns)
	eq(P.GoingOpen(), false, "closed until asked for")
	local plan = P.Plan()
	local going = P.Going(plan)
	local stacks = 0
	for _, cat in ipairs(plan.categories) do
		for _, row in ipairs(cat.rows) do
			if row.stacks > 0 and cat.state ~= "none" and not row.skipped then
				stacks = stacks + row.stacks
			end
		end
	end
	eq(stacks, plan.stacks, "the rows listed are the stacks that go")
	ok(#going > 0, "something goes")
	local first = going[1]
	P.ToggleGoing()
	eq(ns.db.mailGoing, true, "saved open")
	P.ToggleRow(first.itemID) -- don't send
	for _, entry in ipairs(P.Going(P.Plan())) do
		ok(entry.itemID ~= first.itemID, "an item taken out leaves the list")
	end
	eq(#P.Going(P.Plan()), #going - 1)
	P.ToggleRow(first.itemID)
	eq(#P.Going(P.Plan()), #going, "and comes back when ticked again")
	P.SetGold(0)
	eq(P.Going(P.Plan())[1].gold, P.SpareGold() > 0 or nil, "spare gold leads the list")
	-- A click on a line of the window takes it out.
	P.Drop(first)
	for _, entry in ipairs(P.Going(P.Plan())) do
		ok(entry.itemID ~= first.itemID, "a clicked item leaves the window")
	end
	P.ToggleRow(first.itemID)
	eq(#P.Going(P.Plan()), #going + 1, "a click in the list brings it back (money leads now)")
	if P.SpareGold() > 0 then
		local money = P.Going(P.Plan())[1]
		ok(P.CanDrop(money), "money can be taken out")
		P.Drop(money)
		ok(not P.Going(P.Plan())[1].gold, "a click on the money line stops the money")
		eq(P.Gold(), nil)
	end
	ok(not P.CanDrop({ itemID = 1, to = "Someone" }), "a routed line stays: its route decides")
	P.Hide()
	P.Show()
	eq(P.GoingOpen(), true, "still open the next time")
	P.ToggleGoing()
	eq(ns.db.mailGoing, false, "saved closed")
end)

test("mail list: the item search shows only matching items and changes nothing that goes", function()
	local ns = Mock.Login(MailWorld())
	ns.db.chars["Banker-Testrealm"] = { who = { faction = "Horde" } }
	ns.Mail.ToggleAlt(ns.MailBox.Me(), "Banker")
	local P = ns.MailPanel
	Mock.Fire("MAIL_SHOW")
	P.Show()
	Materials(ns)
	local plan = P.Plan()
	local before = plan.stacks
	eq(P.Searching(), false)
	P.state.itemSearch = "  PEACE "
	eq(P.Searching(), true)
	local shown = {}
	for _, cat in ipairs(plan.categories) do
		for _, item in ipairs(P.VisibleRows(cat) or {}) do
			shown[#shown + 1] = item.name
		end
	end
	eq(table.concat(shown, ","), "Peacebloom", "any case, spaces trimmed, other items hidden")
	P.state.itemSearch = "nothing like it"
	for _, cat in ipairs(plan.categories) do
		eq(P.VisibleRows(cat), nil, "a kind with no match is left out")
	end
	P.Refresh()
	eq(P.Plan().stacks, before, "searching sends the same")
	P.Hide()
	eq(P.state.itemSearch, nil, "closing the window empties the search")
end)

test("mail: part of a stack is set down in a free slot first, so the game cannot send the whole stack", function()
	local state = MailWorld()
	local POTION = { name = "Major Mana Potion", quality = 1, sellPrice = 3000, classID = 0, maxStack = 5 }
	Mock.Put(state, 1, 1, 13444, 5, POTION)
	Mock.Put(state, 1, 2, 13444, 5, POTION)
	Mock.Put(state, 1, 3, 13444, 1, POTION)
	local ns = Mock.Login(state)
	Mock.Fire("MAIL_SHOW")
	-- Keep 10 of 11: one goes, split off a stack of 5.
	local slots = { { bag = 1, slot = 1, count = 1, itemID = 13444, name = "Major Mana Potion", split = true } }
	ok(ns.MailBox.Start("Banker", slots))
	Mock.RunTimers()
	local sent = Mock.state.mail.sent
	eq(#sent, 1)
	eq(sent[1].items[1], "13444x1", "one potion went, not its stack of 5")
	local left = 0
	for _, bag in pairs(Mock.state.bags) do
		for _, st in pairs(bag.slots) do
			left = left + (st.itemID == 13444 and st.count or 0)
		end
	end
	eq(left, 10, "ten stayed")
	Mock.Fire("MAIL_SEND_SUCCESS")
	Mock.RunTimers()
	eq(ns.MailBox.Job(), nil)
	-- No free slot to split in: that part stays, the run says why, nothing else is held up.
	for bag, b in pairs(Mock.state.bags) do
		for slot = 1, b.size do
			if not b.slots[slot] then
				Mock.Put(Mock.state, bag, slot, 2770, 1)
			end
		end
	end
	slots = { { bag = 1, slot = 1, count = 1, itemID = 13444, name = "Major Mana Potion", split = true },
		{ bag = 1, slot = 3, count = 1, itemID = 13444, name = "Major Mana Potion" } }
	ok(ns.MailBox.Start("Banker", slots))
	Mock.RunTimers()
	eq(#sent, 2)
	eq(table.concat(sent[2].items, ","), "13444x1", "only the whole stack of 1 went")
	eq(Mock.state.bags[1].slots[1].count, 4, "the stack of 5 lost nothing more")
	Mock.Fire("MAIL_SEND_SUCCESS")
	Mock.RunTimers()
	has(ns.MailBox.last.text, "No free bag slot")
end)

test("mail: a friend needs a second click; a refused letter and a closed mailbox stop the run", function()
	local state = MailWorld()
	state.friends = { { name = "Amy", level = 30, connected = true } }
	local ns = Mock.Login(state)
	local P = ns.MailPanel
	Mock.Fire("MAIL_SHOW")
	P.Show()
	P.state.tab = "friends"
	P.PickRecipient("Amy")
	Materials(ns)
	eq(ns.db.mail.last["Thrallson-Testrealm"].name, "Amy", "remembered for this character")
	P.ToggleCategory("GREEN")
	eq(ns.db.mail.mine[ns.MailBox.Me().key].sets["Amy-Testrealm"].GREEN, true, "ticks are saved per recipient")
	P.SendClick()
	eq(#Mock.state.mail.sent, 0, "the first click only arms it")
	has(P.ButtonState(P.Plan()), "Click again")
	P.SendClick()
	eq(#Mock.state.mail.sent, 1)
	eq(#Mock.state.mail.sent[1].items, 3)
	Mock.Fire("MAIL_FAILED")
	eq(ns.MailBox.Job(), nil)
	ok(logHas(ns, "refused"), "says the game refused it")
	-- A server that never answers ends a run too.
	Mock.Put(Mock.state, 0, 3, 2770, 20, ORE)
	ns.ScanNow("test")
	P.SendClick()
	P.SendClick()
	Mock.RunTimers()
	ok(ns.MailBox.Job(), "still waiting: no time has passed")
	Mock.state.now = 200
	P.SendClick() -- Stop while a letter is on its way: waits for the answer
	eq(ns.MailBox.Job().stopping, true)
	Mock.Fire("MAIL_SEND_SUCCESS")
	eq(ns.MailBox.Job(), nil)
	ok(logHas(ns, "Stopped."))
	-- A closed mailbox ends a run.
	Mock.Put(Mock.state, 0, 3, 2770, 20, ORE)
	ns.ScanNow("test")
	P.SendClick()
	P.SendClick()
	ok(ns.MailBox.Job(), "running")
	Mock.Fire("MAIL_CLOSED")
	eq(ns.MailBox.Job(), nil)
	ok(logHas(ns, "The mailbox closed."))
	eq(ns.MailBox.Start("Amy", { {} }), false, "no mailbox, no run")
end)

test("mail: a client that wants a click per letter gets a Send next letter button", function()
	local state = MailWorld()
	for slot = 8, 16 do
		Mock.Put(state, 0, slot, 2770, 20, ORE)
	end
	for slot = 1, 4 do
		Mock.Put(state, 1, slot, 2770, 20, ORE)
	end
	local ns = Mock.Login(state)
	ns.db.chars["Banker-Testrealm"] = { who = { faction = "Horde" } }
	local P = ns.MailPanel
	Mock.Fire("MAIL_SHOW")
	P.Show()
	P.PickRecipient("Banker", "alts")
	Materials(ns)
	P.SendClick()
	eq(#Mock.state.mail.sent, 1)
	Mock.state.mail.blocked = true -- the next SendMail, from a timer, is refused
	Mock.Fire("MAIL_SEND_SUCCESS")
	Mock.RunTimers()
	eq(#Mock.state.mail.sent, 1, "the letter no click started did not go")
	eq(ns.db.mail.manual, true, "remembered")
	local job = ns.MailBox.Job()
	eq(job.pending, true)
	eq(P.ButtonState(P.Plan()), "Send next letter (2 of 2)")
	P.SendClick()
	eq(#Mock.state.mail.sent, 2, "the click sent it")
	Mock.Fire("MAIL_SEND_SUCCESS")
	eq(ns.MailBox.Job(), nil)
end)

test("mail: no money for postage stops before sending; the Send Mail tab opens the list", function()
	local state = MailWorld()
	state.money = 10
	local ns = Mock.Login(state)
	local shown
	_G.SendMailFrame = nil
	Mock.Fire("MAIL_SHOW")
	eq(ns.MailBox.Start("Banker", ns.Mail.Plan(ns.snapshot, { ORE = true }, {}).slots), true)
	eq(#Mock.state.mail.sent, 0)
	ok(logHas(ns, "Not enough money for the postage"))
	eq(#Mock.state.mail.attached, 0, "attachments went back")
	-- The Send Mail tab: opens the list when there is something to mail and the setting is on.
	ns.MailPanel.OnSendTab(true)
	shown = ns.MailPanel.IsShown()
	eq(shown, true)
	ns.MailPanel.OnSendTab(false)
	eq(ns.MailPanel.IsShown(), false, "closes with the tab")
	ns.db.mailOpen = false
	ns.MailPanel.OnSendTab(true)
	eq(ns.MailPanel.IsShown(), false, "setting off: stays closed")
	ns.COMMANDS.mail()
	eq(ns.MailPanel.IsShown(), true, "/fs mail opens it anyway")
end)

test("mail: two quests that want one item keep both amounts home", function()
	local state = MailWorld()
	state.questieData.quests[2002] = { name = "More Flowers", questLevel = 49, objectives = { nil, nil, { { 2447 } } } }
	state.quests[2] = { questID = 2002, title = "More Flowers", level = 49, objectives = {
		{ text = "0/8 Peacebloom", type = "item", finished = false },
	} }
	local ns = Mock.Login(state)
	eq(ns.Mail.QuestNeed("Peacebloom", ns.snapshot), 18, "ten for one quest, eight for the other")
	eq(ns.Mail.QuestNeed("Copper Ore", ns.snapshot), 0)
	local plan = ns.Mail.Plan(ns.snapshot, { HERB = true }, {})
	local sent = 0
	for _, slot in ipairs(plan.slots) do
		sent = sent + slot.count
	end
	eq(sent, 7, "25 in the bags, 18 stay for the two quests")
	-- A scan that only lists the items by name still counts.
	eq(ns.Mail.QuestNeed("Peacebloom", { questLog = { objectiveItems = { peacebloom = { need = 4 } } } }), 4)
	eq(ns.Mail.QuestNeed(nil, ns.snapshot), 0)
end)

test("mail: the game's own confirm window is waited for; No ends the run; a late timeout ends nothing", function()
	local state = MailWorld()
	state.friends = { { name = "Amy", level = 30, connected = true } }
	local ns = Mock.Login(state)
	local P = ns.MailPanel
	Mock.Fire("MAIL_SHOW")
	P.Show()
	P.state.tab = "friends"
	P.PickRecipient("Amy")
	Materials(ns)
	P.SendClick()
	P.SendClick()
	eq(#Mock.state.mail.sent, 1)
	Mock.Fire("SECURE_TRANSFER_CONFIRM_SEND_MAIL")
	eq(ns.MailBox.Job().confirming, true)
	has(P.NoteText(P.Plan()), "Confirm the letter")
	Mock.state.now = 500 -- the player takes their time: the run is still there
	Mock.RunTimers()
	ok(ns.MailBox.Job(), "no timeout while the game asks")
	Mock.Fire("SECURE_TRANSFER_CANCEL")
	eq(ns.MailBox.Job(), nil, "No ends the run")
	ok(logHas(ns, "You cancelled the letter."))
	eq(#Mock.state.mail.attached, 0, "the attachments went back")
	-- Yes: the run goes on as after any letter.
	Mock.Put(Mock.state, 0, 3, 2770, 20, ORE)
	ns.ScanNow("test")
	P.SendClick()
	P.SendClick()
	Mock.Fire("SECURE_TRANSFER_CONFIRM_SEND_MAIL")
	Mock.Fire("MAIL_SEND_SUCCESS")
	Mock.RunTimers()
	eq(ns.MailBox.Job(), nil)
	ok(logHas(ns, "Mailed "), "the confirmed letter counts: " .. table.concat(ns.db.log or {}, " / "))
	-- A cancel with no run, or outside the confirm window, does nothing.
	Mock.Fire("SECURE_TRANSFER_CANCEL")
	Mock.Fire("SECURE_TRANSFER_CONFIRM_SEND_MAIL")
	eq(ns.MailBox.Job(), nil)
end)

test("mail: the timeout of one run's letter never ends the next run", function()
	local state = MailWorld()
	local ns = Mock.Login(state)
	ns.db.chars["Banker-Testrealm"] = { who = { faction = "Horde" } }
	Mock.Fire("MAIL_SHOW")
	local function Ore()
		return ns.Mail.Plan(ns.snapshot, { ORE = true }, {}).slots
	end
	eq(ns.MailBox.Start("Banker", Ore()), true)
	eq(#Mock.state.mail.sent, 1)
	Mock.Fire("MAIL_SEND_SUCCESS") -- run one is over; its 15 second timer is still pending
	eq(ns.MailBox.Job(), nil)
	Mock.Put(Mock.state, 0, 3, 2770, 20, ORE)
	ns.ScanNow("test")
	Mock.state.now = 300
	eq(ns.MailBox.Start("Banker", Ore()), true)
	ok(ns.MailBox.Job().waiting, "run two's first letter is on its way")
	Mock.state.now = 310 -- run one's timer fires now; run two's letter is 10 seconds old
	Mock.RunTimers()
	ok(ns.MailBox.Job(), "run two goes on")
	Mock.Fire("MAIL_SEND_SUCCESS")
	eq(ns.MailBox.Job(), nil)
	ok(not logHas(ns, "did not answer"), "no false timeout")
end)

test("mail gold: a letter the client blocked takes its gold along on the click that sends it", function()
	local state = MailWorld()
	state.money = 1000000
	local ns = Mock.Login(state)
	ns.db.chars["Banker-Testrealm"] = { who = { faction = "Horde" } }
	local P = ns.MailPanel
	Mock.Fire("MAIL_SHOW")
	P.Show()
	P.PickRecipient("Banker", "alts")
	P.SetGold(400000)
	P.ToggleCategory("ORE")
	Mock.state.mail.blocked = true
	P.SendClick()
	eq(#Mock.state.mail.sent, 0, "blocked")
	eq(ns.MailBox.Job().pending, true)
	P.SendClick()
	eq(#Mock.state.mail.sent, 1)
	ok(Mock.state.mail.sent[1].money > 500000, "the gold went with the letter that did go")
	Mock.Fire("MAIL_SEND_SUCCESS")
	Mock.RunTimers()
	eq(ns.MailBox.Job(), nil)
end)

-- Another addon's mail helper, as FullSend sees it: EllesmereUI's saved switch and panel,
-- NaowhForever's settings store.
local function WithHelpers(state)
	state.loadedAddons = state.loadedAddons or {}
	state.loadedAddons.EllesmereUIBlizzardSkin = true
	local hidden = { n = 0 }
	_G.EllesmereUIDB = { mailAltList = true }
	_G.EllesmereUIMailAltList = { Hide = function()
		hidden.n = hidden.n + 1
	end, GetWidth = function()
		return 200
	end }
	local values = { enabled = true, mailAlts = true, mailQuickAttach = false, mailGroups = true, mailMarker = true }
	_G.NaowhForever = { QoLSettings = { Get = function(key)
		return values[key]
	end, Set = function(key, value)
		values[key] = value
	end } }
	return values, hidden
end

local function NoHelpers()
	_G.EllesmereUIDB, _G.EllesmereUIMailAltList, _G.NaowhForever = nil, nil, nil
end

test("other addons' mail helpers make way once, and come back from the setting", function()
	local state = MailWorld()
	local naowh, hidden = WithHelpers(state)
	local ns = Mock.Login(state)
	local O = ns.Others
	eq(#O.Present(), 2, "both are seen")
	eq(O.Room(), 214, "before the first mailbox visit: the list would open past the Alt List")
	Mock.Fire("MAIL_SHOW")
	eq(_G.EllesmereUIDB.mailAltList, false, "EllesmereUI's Alt List is off")
	eq(hidden.n, 1, "and hidden if it was up")
	eq(naowh.mailAlts, false)
	eq(naowh.mailGroups, false)
	eq(naowh.mailMarker, true, "the new mail marker is not a helper in the way")
	eq(#ns.db.others.NaowhForever.keys, 2, "only what was on is remembered")
	eq(O.Room(), 0, "nothing in the way now")
	ok(logHas(ns, "Turned off EllesmereUI's Alt List"), "logged")
	ok(not chatHas("Turned off"), "nothing in chat")
	ns.MailPanel.Show()
	has(ns.MailPanel.NoteText(ns.MailPanel.Plan()), "is off now", "said once in the list")
	ns.MailPanel.Hide()
	ns.MailPanel.Show()
	hasnt(ns.MailPanel.NoteText(ns.MailPanel.Plan()), "is off now", "only once")
	-- The player turns one back on in its own addon: it stays on, and the list opens beside it.
	_G.EllesmereUIDB.mailAltList = true
	Mock.Fire("MAIL_CLOSED")
	Mock.Fire("MAIL_SHOW")
	eq(_G.EllesmereUIDB.mailAltList, true, "done once, not every visit")
	eq(O.Room(), 214)
	-- Unticking FullSend's setting brings back exactly what it switched.
	naowh.mailQuickAttach = false
	ns.db.takeOver = false
	O.Apply()
	eq(naowh.mailAlts, true)
	eq(naowh.mailGroups, true)
	eq(naowh.mailQuickAttach, false, "what was off stays off")
	eq(ns.db.others.NaowhForever, nil)
	Mock.Fire("MAIL_CLOSED")
	Mock.Fire("MAIL_SHOW")
	eq(naowh.mailAlts, true, "setting off: left alone")
	eq(O.Room(), 214)
	-- Ticking it again makes them make way again.
	ns.db.takeOver = true
	O.Apply()
	eq(naowh.mailAlts, false)
	eq(_G.EllesmereUIDB.mailAltList, false)
	-- FullSend's power button off: they come back.
	ns.db.mailEnabled = false
	O.Apply()
	eq(naowh.mailAlts, true)
	eq(_G.EllesmereUIDB.mailAltList, true)
	NoHelpers()
end)

test("other addons' mail helpers: none installed, off already, or one that will not switch", function()
	NoHelpers()
	local ns = Mock.Login(MailWorld())
	eq(#ns.Others.Present(), 0)
	eq(ns.Others.Room(), 0)
	Mock.Fire("MAIL_SHOW")
	eq(next(ns.db.others or {}), nil, "nothing to remember")
	ns.Settings.Open("mail")
	ok(ns.Settings.pages.mail, "the Mail list page builds without the row")
	-- Installed but off: nothing is touched, nothing comes back later.
	local state = MailWorld()
	local naowh = WithHelpers(state)
	_G.EllesmereUIDB.mailAltList = false
	naowh.enabled = false
	local ns2 = Mock.Login(state)
	Mock.Fire("MAIL_SHOW")
	eq(next(ns2.db.others or {}), nil)
	ns2.db.takeOver = false
	ns2.Others.Apply()
	eq(_G.EllesmereUIDB.mailAltList, false, "was off before FullSend: stays off")
	ns2.Settings.Open("mail")
	ok(ns2.Settings.pages.mail, "the page builds with the row")
	-- A settings store that ignores the switch: not recorded, and the list opens beside it.
	local state3 = MailWorld()
	WithHelpers(state3)
	_G.EllesmereUIDB = nil
	_G.NaowhForever.QoLSettings.Set = function() end
	local ns3 = Mock.Login(state3)
	Mock.Fire("MAIL_SHOW")
	eq((ns3.db.others or {}).NaowhForever, nil)
	eq(ns3.Others.Room(), 72)
	NoHelpers()
end)

-- ---------------------------------------------------------------- FullSend's own

test("first run: BagsNasty's saved mail list comes over; a second run leaves FullSend's alone", function()
	local state = MailWorld()
	state.bnDB = { version = 1, debug = true, mailOpen = false, mailPoint = { "CENTER", 10, 20 },
		chars = { ["Banker-Testrealm"] = { who = { faction = "Horde", level = 5 }, bank = { 1, 2 } },
			["Nobody-Testrealm"] = { specNames = { "x" } } },
		mail = { bank = { ["Testrealm-Horde"] = "Banker" }, keep = { ["Me-Testrealm"] = { [2447] = 20 } } } }
	local ns = Mock.Login(state)
	eq(ns.db.importedFromBagsNasty, true)
	eq(ns.db.mail.bank["Testrealm-Horde"], "Banker", "the bank alt star")
	eq(ns.db.mail.keep["Me-Testrealm"][2447], 20)
	eq(ns.db.mailOpen, false, "the open setting")
	eq(ns.db.chars["Banker-Testrealm"].who.level, 5, "who the alts are")
	eq(ns.db.chars["Banker-Testrealm"].bank, nil, "nothing else of BagsNasty's")
	eq(ns.db.chars["Nobody-Testrealm"], nil)
	eq(ns.db.debug, nil)
	ok(ns.db.mail ~= state.bnDB.mail, "a copy: BagsNasty's own table is untouched")
	-- Later: FullSend has its own saved table and BagsNasty's is not read again.
	local state2 = MailWorld()
	state2.savedDB = { version = 1, mail = { bank = { ["Testrealm-Horde"] = "Other" } } }
	state2.bnDB = state.bnDB
	local ns2 = Mock.Login(state2)
	eq(ns2.db.mail.bank["Testrealm-Horde"], "Other")
	eq(ns2.db.importedFromBagsNasty, nil)
end)

test("BagsNasty was off on FullSend's first run: its mail list still comes over on a later login", function()
	-- First run without BagsNasty: FullSend saved only empty tables and defaults.
	local state = MailWorld()
	-- A mailbox visit made empty tables of its own (this character's keep numbers, routes).
	state.savedDB = { version = 1, mailOpen = true, mail = { bank = {}, sets = {}, folded = {},
		keep = { ["Thrallson-Testrealm"] = {} }, routes = { ["Testrealm-Horde"] = {} } } }
	state.bnDB = { version = 1, mail = { bank = { ["Testrealm-Horde"] = "Banker" } },
		chars = { ["Banker-Testrealm"] = { who = { faction = "Horde", level = 5 } } } }
	local ns = Mock.Login(state)
	eq(ns.db.importedFromBagsNasty, true)
	eq(ns.db.mail.bank["Testrealm-Horde"], "Banker")
	eq(ns.db.chars["Banker-Testrealm"].who.level, 5)
	-- Once the player ticked something in FullSend, BagsNasty's table is never read.
	local state2 = MailWorld()
	state2.savedDB = { version = 1, mail = { bank = {}, sets = { ["Friend-Testrealm"] = { HERB = true } } } }
	state2.bnDB = state.bnDB
	local ns2 = Mock.Login(state2)
	eq(ns2.db.mail.bank["Testrealm-Horde"], nil)
	eq(ns2.db.importedFromBagsNasty, nil)
end)

test("commands: /fs opens settings, /fs mail the list; the power button turns the list off", function()
	local ns = Mock.Login(MailWorld())
	SlashCmdList.FULLSEND("")
	eq(ns.Settings.IsShown(), true, "/fs opens settings")
	ok(ns.Settings.pages.mail, "the Mail list page")
	ns.Settings.Open("help")
	ok(ns.Settings.pages.help, "the Commands page")
	SlashCmdList.FULLSEND("")
	eq(ns.Settings.IsShown(), false, "and closes them")
	SlashCmdList.FULLSEND("mail")
	eq(ns.MailPanel.IsShown(), true, "/fs mail opens the list")
	SlashCmdList.FULLSEND("mail")
	eq(ns.MailPanel.IsShown(), false)
	ns.db.mailEnabled = false
	SlashCmdList.FULLSEND("mail")
	eq(ns.MailPanel.IsShown(), false, "off: stays closed")
	ok(chatHas("FullSend is off"), "and says why")
	ns.MailPanel.OnSendTab(true)
	eq(ns.MailPanel.IsShown(), false, "off: the Send Mail tab opens nothing")
	SlashCmdList.FULLSEND("log")
	SlashCmdList.FULLSEND("help")
	ok(chatHas("/fs mail"), "help lists the commands")
	ns.Settings.Click("RightButton")
	eq(ns.MailPanel.IsShown(), false)
	ns.Settings.Click("LeftButton")
	eq(ns.Settings.IsShown(), true, "the minimap button's left click")
end)

test("with BagsNasty running, FullSend plans from BagsNasty's scan and runs no engine of its own", function()
	local state = MailWorld()
	Mock.Boot(state)
	local theirs = { characterKey = "Me-Testrealm", groups = {}, stacks = {}, questLog = { objectiveItems = {} },
		assessment = { entries = {}, byItem = {} } }
	_G.BagsNastyAPI = { Snapshot = function()
		return theirs
	end }
	local ns = Mock.ns
	Mock.Fire("PLAYER_LOGIN")
	Mock.RunTimers()
	eq(ns.snapshot, theirs, "their snapshot is the one in use")
	_G.BagsNastyAPI = nil
end)

test("favorites tab: the starred bank alt is listed there too, first", function()
	local ns = Mock.Login(MailWorld())
	ns.db.chars["Banker-Testrealm"] = { who = { faction = "Horde", classFile = "ROGUE", level = 5 } }
	local P = ns.MailPanel
	P.Show()
	P.StarClick("Banker")
	P.state.tab, P.state.search = "favs", nil
	local list = P.People()
	eq(#list, 1, "the bank alt is a favorite")
	eq(list[1].name, "Banker")
	eq(list[1].starred, true)
	P.StarClick("Banker")
	eq(#P.People(), 0, "star off: gone again")
end)

test("favorites: several alts wear a star at once, and the one used last is picked", function()
	local state = MailWorld()
	state.savedDB = { version = 1, mail = { bank = { ["Testrealm-Horde"] = "Banker" } } } -- one star, as saved before
	state.guild = { { name = "Cook-Testrealm", level = 9, online = true, classFile = "MAGE" } }
	local ns = Mock.Login(state)
	for _, name in ipairs({ "Banker", "Cook", "Dyer" }) do
		ns.db.chars[name .. "-Testrealm"] = { who = { faction = "Horde", classFile = "ROGUE", level = 5 } }
	end
	local P = ns.MailPanel
	local function Names(tab)
		P.state.tab, P.state.search = tab, nil
		local out = {}
		for _, p in ipairs(P.People()) do
			out[#out + 1] = p.name .. (p.starred and "*" or "")
		end
		return table.concat(out, ",")
	end
	P.Show()
	eq(P.state.to, "Banker", "the old single star still counts")
	P.StarClick("Dyer")
	P.StarClick("Cook")
	eq(Names("favs"), "Banker*,Cook*,Dyer*")
	eq(Names("alts"), "Banker*,Cook*,Dyer*")
	eq(Names("guild"), "Cook*", "an alt in the guild wears the same star there")
	eq(P.state.to, "Banker", "starring does not change who gets the mail")
	P.PickRecipient("Dyer", "favs")
	P.Hide()
	P.state.to = nil
	P.Show()
	eq(P.state.to, "Dyer", "the starred alt used last")
	P.StarClick("Banker")
	eq(Names("favs"), "Cook*,Dyer*", "one star off, the others stay")
	-- An alt starred from the Guild tab by an older version: one click takes that star off too.
	ns.Mail.ToggleFavorite(ns.MailBox.Me(), { name = "Banker" })
	eq(Names("alts"), "Banker*,Cook*,Dyer*")
	P.StarClick("Banker")
	eq(Names("favs"), "Cook*,Dyer*")
end)

test("friends tab: every game account of a Battle.net friend counts, and one seen is listed offline later", function()
	local state = MailWorld()
	state.friends = { { name = "Amy", level = 30, connected = false } }
	state.bnFriends = {
		{ gameAccountInfo = { isOnline = true, clientProgram = "App" }, accounts = {
			{ isOnline = true, clientProgram = "App" },
			{ isOnline = true, clientProgram = "WoW", characterName = "Pal", factionName = "Horde", characterLevel = 20 },
		} },
	}
	local ns = Mock.Login(state)
	local function Names()
		local out = {}
		for _, p in ipairs(ns.MailBox.Friends()) do
			out[#out + 1] = p.name .. (p.online and "+" or "")
		end
		return table.concat(out, ",")
	end
	eq(Names(), "Pal+,Amy", "the WoW account behind the app is found; offline friends are listed")
	ok(logHas(ns, "1 here"), "the log says what the game answered")
	state.bnFriends = {}
	eq(Names(), "Amy,Pal", "seen once: listed while away")
end)

test("search: a full name nobody lists can still be picked and starred (Forever names)", function()
	local state = Mock.DefaultState()
	state.noRealm = true
	state.name, state.surname = "Rated", "Hex"
	local ns = Mock.Login(state)
	local me = ns.MailBox.Me()
	eq(ns.Mail.Typed("  cora   nerr ", me), "Cora Nerr")
	eq(ns.Mail.Typed("cora", me), nil, "a first name alone is not an address here")
	eq(ns.Mail.Typed("cora nerr 2", me), nil)
	local P = ns.MailPanel
	P.Show()
	P.state.search = "cora nerr"
	local list = P.People()
	eq(#list, 1)
	eq(list[1].name, "Cora Nerr")
	P.PickFirst()
	eq(P.state.to, "Cora Nerr", "Enter picks the typed name")
	P.FavClick(list[1])
	P.state.search, P.state.tab = nil, "favs"
	eq(P.People()[1].name, "Cora Nerr", "and a star keeps it on Favorites")
end)

test("renamed from GetSent: the old saved table comes over, the old copy is switched off, old commands work", function()
	local state = MailWorld()
	state.oldDB = { version = 1, mailOpen = false, mail = { bank = { ["Testrealm-Horde"] = "Banker" } } }
	state.loadedAddons = { GetSent = true }
	local disabled
	local ns = Mock.Boot(state)
	_G.C_AddOns.DisableAddOn = function(name)
		disabled = name
	end
	Mock.Fire("PLAYER_LOGIN")
	Mock.RunTimers()
	eq(ns.db.mail.bank["Testrealm-Horde"], "Banker", "settings came over")
	eq(ns.db.mailOpen, false)
	ok(ns.db ~= state.oldDB, "as a copy")
	eq(disabled, "GetSent", "the old copy is off from the next login")
	eq(ns.waiting, true, "and FullSend waits for the reload: never two mail lists")
	ok(chatHas("new name of GetSent"))
	SlashCmdList.FULLSEND("mail")
	eq(ns.MailPanel.IsShown(), false)
	-- After the reload: the old copy is gone, FullSend runs on what it took over.
	local state2 = MailWorld()
	state2.savedDB = ns.db
	local ns2 = Mock.Login(state2)
	eq(ns2.waiting, nil)
	eq(ns2.db.mail.bank["Testrealm-Horde"], "Banker")
	eq(SLASH_FULLSEND2, "/fs")
	eq(SLASH_FULLSEND3, "/gs")
end)

print(("%d passed, %d failed"):format(passed, failed))
if failed > 0 then
	os.exit(1)
end


