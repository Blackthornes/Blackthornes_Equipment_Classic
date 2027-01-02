# News

What each release says in the Discord server's #general channel: a few
short bullets per version, in plain words for players, saying what they'll
notice, then one line thanking, by their Discord name, everyone whose
feedback or report led to the changes (each name once; no line when nobody
asked). Each release PR writes the new version's section here next to its
CHANGELOG.md section, and after the upload `tools/post_general.py` posts it
under a line with the addon's name and version that points players to
#announcements for the full list. No link or addon card goes with it. This
is the only report that names players. A version with no section here posts
nothing in #general.
This file does not ship in the addon, but its newest sections do, without
the thanks line: `python tools/make_whatsnew.py` writes them into
Core/WhatsNewText.lua for the in-game What's New window. Run it after
writing a section; the release check refuses a tag while it is behind.

The window shows new features only. Write a section's features first, then
a "Fixes and changes:" line with the fixes and other changes under it: those
go to Discord but stay out of the window, and a section of only fixes puts
nothing in it. Say what each feature does in a few plain words, the way you'd
tell a friend: no hype, no questions to the reader, no exclamation marks
outside the thanks line, no dashes as punctuation, no "now you can". The
tool prints a note for a shipped line that reads like an advert.

## 0.15.0

- Count My Enchants weighs the enchants on your gear when it looks for upgrades.

Fixes and changes:
- Various bug fixes.

## 0.14.0

Fixes and changes:
- Various bug fixes.

## 0.13.0

- A key opens or closes the Equipment window.

Fixes and changes:
- Various bug fixes.

## 0.12.0

- Class training lines can be skipped.
- Take Me There points the way to a trainer.
- Hit Cap picks Same Level or Raid Bosses.
- Enchant names show in your language.

Fixes and changes:
- Various bug fixes.

## 0.11.0

- The way there walks around zones too high for you.
- The way there leads a ghost back to its body.
- The arrow's close gem puts it away for good.

Fixes and changes:
- Various bug fixes.

## 0.10.1

- Biggest Upgrade First puts your best upgrade at the top.
- Search Again looks for upgrades once more.
- Dungeon Loot marks gear you already own.

Fixes and changes:
- Various bug fixes.

0.9.0

- The upgrade quest panel says why an upgrade was picked and what it asks of you.
- How You Gear Up picks a style for your upgrade quests.
- An Upgrade Done plaque shows when the gear goes on.
- Quest log rows show which rewards are upgrades.
- Queue It on a pattern you learn later queues the craft once you learn it.
- Mute All Sounds quiets every Blackthornes sound at once.
- Windows remember where you drag them.

Fixes and changes:
- Various bug fixes.

## 0.8.0

- Druids can judge gear as a Bear Tank.
- The upgrade banner can be dragged and remembers its place.

Fixes and changes:
- Various bug fixes.

## 0.7.6

Fixes and changes:
- Various bug fixes.

## 0.7.5

Fixes and changes:
- Various bug fixes.

## 0.7.4

Fixes and changes:
- Various bug fixes.

## 0.7.3

Fixes and changes:
- Various bug fixes.

## 0.7.2

Fixes and changes:
- Various bug fixes.

## 0.7.1

Fixes and changes:
- Various bug fixes.

## 0.7.0

- Item icons now have a ring and a name colour that match their quality.
- Stack counts show on the corner of item icons.
- Items show a small mark and colour for what to do with them.

Fixes and changes:
- Various bug fixes.

## 0.6.0

- All your Blackthornes add-ons now open in one window, with a button for each add-on down the side.
- The window moves beside the auction house, mailbox, vendor and trainer when you open them.

Fixes and changes:
- Various bug fixes.

## 0.5.0

- Every window has a new look that matches the other Blackthornes add-ons.

Fixes and changes:
- Various bug fixes.

## 0.4.1

Fixes and changes:
- Various bug fixes.

## 0.4.0

- The minimap button has a new Blackthornes badge.
- Show on Map now puts a gold marker on your map.

Fixes and changes:
- Various bug fixes.

## 0.3.0

- Quest, people, zone and item names now show in your own language.
- The Show on Map marker is bigger and easier to spot.
- One minimap button now opens all your Blackthornes add-ons.

## 0.2.3

Fixes and changes:
- Various bug fixes.

## 0.2.2

Fixes and changes:
- Various bug fixes.

## 0.2.1

Fixes and changes:
- Various bug fixes.

## 0.2.0

- The Take button has a new gold look.

Fixes and changes:
- Various bug fixes.

## 0.1.1

Fixes and changes:
- Various bug fixes.

## 0.1.0

- Equipment is here for Classic Era. A green arrow shows on any item in your bags that's better than what you wear.
- A Put It On button shows when a new upgrade lands in your bags.
- Where to Get Upgrades lists upgrades from vendors, quests, dungeons, raids and crafting.
- Dungeon Loot and Dungeon Quests show what each dungeon gives.

Thanks for trying it on Era.
