# Changelog

## Unreleased

### Fixed
- You can now favorite as many alts as you like. Before, starring one alt took the star off the other. All of them show on the Favorites tab, and the one you used last is picked when you open a mailbox.

## 1.6.2

### Changed
- Profession tools (fishing poles, mining picks, blacksmith hammers and the like) start not selected in the mail list, so yours stay with you unless you send them.

## 1.6.1

### Changed
- Settings: the open page's icon in the menu is as bright as its name.
- Settings: the menu lists pages only. The sections of the open page are no longer repeated under its name.

### Fixed
- Settings: the tiles for the kinds of items no longer flicker under the mouse. A name that is cut off shows whole in a tooltip.

## 1.6.0

### Added
- Send gold, silver and copper to anyone, not only your alts. The Gold line is first in the list. For friends and guild members the amount goes once and is not saved.

### Changed
- The settings menu has a new layout, with page icons and each section in a box.
- The kinds of items on the Mail list page are small tiles with pictures.
- The tips for the mail list moved to the Help page.

### Fixed
- Menu rows no longer flicker under the mouse.

## 1.5.3

### Fixed
- Soulbound quest rewards are no longer mistaken for leftovers of the quest you accepted right after.

## 1.5.2

### Fixed
- The wand, dagger and shield for Weapons of Choice are listed under Junk once the quest is done.

## 1.5.1

### Changed
- Student Fodder is listed under Quest and Keep items instead of Junk once its quests are done: it heals you mid-fight.

## 1.5.0

### Changed
- The settings menu and windows have a new look, in the style of the game's own: metal frame, worn brown panels, red buttons, and your other addons from this family as tabs down the right side. Prefer the old look? Click Menu look at the bottom of any settings page. It changes all of them at once.

## 1.4.3

### Fixed
- Setting how many of an item to send now selects it too. It stayed gray until you clicked it.

## 1.4.2

### Fixed
- Clicking Clear over the items list no longer collapses the list: the Collapse all button covered part of it.

## 1.4.1

### Changed
- Quest rewards that do something (a sleeping bag, the Attuned Dampener) read Maybe instead of Keep: no quest needs them, so keep them only if you use them.
- The Cenarion Beacon reads Maybe instead of Keep, with a note on what it does: Felwood's salve items only drop while you carry it, and Maybess Riverbreeze gives a new one.

## 1.4.0

### Added
- A search box over the items list: type part of a name to see only those items. What is selected to send does not change.

## 1.3.7

### Fixed
- A keep or send number that splits a stack now sends exactly that many. The game put the whole stack on the letter (keep 10 of 11 potions sent a stack of 5); the part that goes is now set down in a free bag slot first.

## 1.3.6

### Changed
- Click a line in the "What's being sent" window to take it out: the item is set to "don't send" and money stops going.

### Fixed
- The other addons' icons at the foot of the settings menu no longer run past its edge when you have many of them: they wrap into rows, with the version on its own line.

## 1.3.5

### Changed
- A letter with only gold in it now has the amount as its subject ("125g 30s 0c"), so it reads at a glance in the inbox.

## 1.3.4

### Changed
- Someone you have never mailed from this character now starts with nothing selected, so nothing goes until you choose it.
- New "Clear" over the list: nothing goes to the picked person (every category and item unselected, no money). Your keep and send numbers stay for next time.

## 1.3.3

### Changed
- What you send is now remembered per character AND per recipient: how many to send or keep, and the gold, can differ for each person a character mails. Each recipient starts from the numbers you had before, so nothing is lost.
- Each character remembers up to 50 recipients. Past that, the one you mailed longest ago is forgotten first; mailing someone again keeps them.

## 1.3.2

### Changed
- Code comments tidied up. Nothing changes in game.

## 1.3.1

### Changed
- Where things always go (right-click a category, or Shift + right-click an item) is now remembered per character, like the rest of what each character sends. Each character starts from the routes it had before, so nothing is lost.

## 1.3.0

### Changed
- New look for the settings window, the one TransmuteReminder has: night violet and gold, the banner at the top left with no box around it, and each page's title over its settings.
- The FullSend name and its power button now sit under the page list.
- The Send Mail list wears the same colors.

## 1.2.3

### Changed
- The mail list window is titled "Send Mail" instead of "Mail".
- Right-click the mail list window's header to set the text size of the lists, by its number (9 to 18).

## 1.2.2

### Changed
- Right-click an item in the mail list: the number you type is now an amount to send, unless the item already has a keep number. The two words beside the box read "send" then "keep". Right-click the item again while the box is open to switch between them.

## 1.2.1

### Fixed
- An item you carry as separate copies (two bags of one kind, for example) with "send 1" set: one goes, and only that one is lit in the list. Before, each copy was marked "send 1" and each would have gone. A keep number is shared over the copies the same way.

### Changed
- Settings: the section "Kinds in the list" is now called "Categories".

## 1.2.0

### Fixed
- Money now counts gold, silver and copper. A character with less than 1 gold can still mail what it has. The line is now called "Gold, silver and copper", and clicking it opens three boxes, one for each coin, like the game's own mail.

### Changed
- FullSend is also built into BagsNasty (from BagsNasty 2.9). This addon is still its own download: when both are installed, this one runs and keeps your settings, and BagsNasty's minimap button is the only one.
- With BagsNasty installed, FullSend's settings sit in BagsNasty's menu under their own heading, with the power button beside it. One window for the bag addons. Without BagsNasty nothing changes.
- The people list opens on the first tab that has names. A new player with no favorites, alts or friends yet lands on Guild.

## 1.1.2

### Added
- Send a set number: right-click an item, pick send beside the number box, and type how many go. The Gold line has the same choice. Keep on hand still works as before.

### Changed
- A number typed but not entered now counts: the Send button and a click elsewhere save it first. Only Escape drops it.
- What you select is remembered for each character, not for the whole account. Each character starts from what is saved now.

## 1.1.1

### Changed
- Wording: the list now says "Select items to send" where it said "Tick what to send".

## 1.1.0

### Added
- What's being sent: click List beside the Send button to open a small window that lists only what goes in the mail. It updates as you tick and untick, and stays open or closed the way you left it.

### Changed
- The mail list gives its items more room: the line above the Send button only shows while a run is under way or has just ended.

## 1.0.1

- New name: GetSent is now FullSend. Type `/fs` (the old `/gs` still works). If the old GetSent folder is still installed, your settings come over at the next login and FullSend asks for one `/reload`.
- New icon: painted art (a flying letter) replaces the lettered badge on the minimap button, in the AddOns list and in the settings menu.

## 1.0.0

First release. The mail list that began inside BagsNasty, now an addon of its own.

### Added
- A mail list beside the Send Mail tab: pick an alt, a favorite, a friend or a guild member, tick what goes, press Send.
- Your bags sorted by kind: herbs, ore, cloth, leather, gems, recipes, gear, consumables and more. Fold a kind, or hide it for good in settings.
- A bank alt star: that character is picked every time.
- Routes: right-click a kind or Shift + right-click an item to always send it to one character. One Send mails everyone their share.
- Keep on hand: right-click an item and type a number. Only what you carry over it is mailed.
- Keep gold: with an alt picked, send your spare gold along and keep the amount you set.
- Quest safe: what a quest in your log still needs stays in your bags.
- Your ticks are remembered for each recipient.
- One search box across alts, favorites, friends and guild.
- Opens beside Postbox when you use it.
- Makes room at the mailbox: EllesmereUI's Alt List and NaowhForever's mail buttons open where the mail list does, so FullSend turns them off once and says so. A setting brings them back.
- When the game asks you to confirm a letter, the run waits for your answer.
- A power button in settings turns the whole list off.
- German, French and Spanish.
- If you used the mail list in a BagsNasty 2.7.0 beta, your bank alt, ticks, routes and favorites come over the first time FullSend runs.
