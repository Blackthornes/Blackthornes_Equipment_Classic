# Classic differences

Every place this Classic Era copy differs from Forever Equipment, and why.
Keep it short and current: a PR that adds a Classic-only change adds its
line here in the same breath.

## The catch-up rule

Every Forever catch-up checks this note first, before sorting commits into
"fits Era", "Forever only, skip" or "needs changes for Era".

- A Forever commit that touches nothing listed here comes over as it is.
- A Forever commit that touches only a file Classic leaves out of the TOC
  (below), or its `tools/forever_*.py`, is "Forever only, skip", unless it
  also changes how the readers that ask for it behave.
- A Forever commit that lands on something listed here is a clash. Show the
  owner both versions side by side and offer three choices:
  - **Keep Classic's:** skip the Forever change.
  - **Take Forever's:** only when it really replaces what Classic did.
  - **Blend them (the usual pick):** bring Forever's idea over on top of
    Classic's version.
- Whatever is picked, nothing below gets lost by accident. If a pick changes
  a line here, the same PR changes the note.
- The data files are huge. Never open one whole to compare; diff or grep it.

## What differs

### The TOC
- `## Interface: 11509`, what the owner's Era client reports. Forever is 16001.
- `## X-Curse-Project-ID: 1763347`, Equipment Classic's own project.
  Forever's 1720051 must never be here: `tools/check_release.py` refuses a
  tag that has it (tested in `tools/test_check_release.py`;
  `tools/test_era.lua` checks the Classic ID is there).
- The folder and TOC (`Blackthornes_Equipment`), saved data
  (`BlackthornesEquipmentDB`, `BlackthornesEquipmentCharDB`), the global and
  `/beq` are the same as Forever's, on purpose. Never rename them.

### Forever data and sharing left out of the TOC
The files and their `tools/forever_*.py` stay in the repo so Forever changes
merge cleanly; Era never loads them. Every reader asks for the table first,
so Classic's data stands alone, and what is learned in game is still laid
over it.
- `Data/ForeverItems.lua`, `ForeverDrops.lua` (its dungeons and drops),
  `ForeverNPCs.lua`, `ForeverQuests.lua`, `ForeverGoneQuests.lua`,
  `ForeverVendors.lua`, `ForeverDungeonQuests.lua`.
- `tools/test_era.lua` checks the TOC and that the finder, Dungeon Loot and
  Dungeon Quests work without them. `tools/test_foreveritems.lua`,
  `test_gonequests.lua`, `test_dungeonquests.lua` and `test_settings.lua`
  were changed to match (no gone list, no Forever dungeon quests).

### Sending vendors and quests to Blackthornes goes to Era characters
The owner asked for it on Era (2026-10-26). `Logic/Contribute.lua` is
Forever's (through `90074aa`) with Era's changes:
- `RECIPIENTS` are the owner's Era characters, as Name-Realm, since Era
  whispers need the realm. Era names have no surname, so `Receiving`
  matches the name alone.
- A whisper reaches only the sender's own realm, so `Recipients()` keeps
  only names on the player's realm (`MyRealm`, `RealmKey`), none when the
  realm can't be read, and the About page's box shows only then.
- `REGIONS` is North America (1) only; Forever's test region 110 is gone.
- `Core/Comm.lua` gets Tradeskills' `WithRealm`, so a whisper target
  carries the realm.
- The fold-in tools (`forever_quests.py --shared` and the others) write
  Forever's data files, which Era's TOC leaves out. Where Era's shared
  data goes is a question for the owner at release.
- Tested in `tools/test_contribute.lua`, `tools/test_settings.lua` and
  `tools/test_era.lua`.

### Learned lists still lay without the shipped ones
- `QuestLearn:LayAll` (`Logic/QuestLearn.lua`) and `NPCSpots:LayAllVendors`
  (`Logic/NPCSpots.lua`) pass a missing shipped list to `ipairs` as `false`
  (`ns.ForeverQuests or false`, `ns.ForeverVendors or false`), never nil,
  or the learned list after it would be skipped. A Forever change to either
  function is a clash to blend; keep the `or false`.

### Mail and plate learned later
- Forever's `d55c65e` (only from 38) came over blended with Classic's PR #6.
  Classic keeps one rule, `Weights:KindTooFar` (`Weights.KIND_SOON`, 2),
  where Forever has `Compare.LATER_ARMOR_WITHIN`. `Compare:Judge` asks it
  (`result.laterArmor`, no tooltip line), and `Alts:Judge` asks it for
  every caller, so `Alts:BestFor` takes no `soonOnly`. Butler's own check
  stays as a guard. On a catch-up, keep `KindTooFar` and drop Forever's
  constant.

### Notes and docs
- `CLAUDE.md` opens with "This repo is the Classic Era copy".
- `README.md` names the Classic CurseForge project.

### Discord release posts
- `tools/announce_discord.py` and `tools/post_general.py` start both
  posts with "Classic Era: " (their `GAME`), where Forever's start with
  "Forever: ", so the two games' releases read apart. A catch-up that
  touches these tools keeps Classic's word. Tested in
  `tools/test_announce_discord.py` and `tools/test_post_general.py`.

### No Forever words for players
- The owner asked (2026-10-24) for no "Forever" a player can see. The
  finder's `[Forever]` tag (`FinderUI.SourceLine`), "Seen dropping on
  Forever." in the upgrade quest's steps, and "New on Forever" under a
  dungeon in Dungeon Quests and Dungeon Loot (`Levels`, `DQUI.Where`) are
  gone. The `forever` fields stay for clean merges. A catch-up that brings
  them back keeps Classic's. Tested in `tools/test_finder.lua` and
  `tools/test_upgradequest.lua`.
- The About thank-you (`About.THANKS`) has no "WoW Forever is almost here"
  paragraph (the owner, 2026-10-24). `UI/About.lua` is shared with Forever;
  a catch-up that brings the paragraph back keeps Classic's.

### Class training leaves Forever's spells out
`Logic/ClassTraining.lua` is Butler Classic's copy: `CT.Spells(class)` drops
Forever's own spells (IDs from `FOREVER_FIRST`, 1,000,000) and any the client
says it lacks, pointing a rank's "rank before" past the dropped ones. A
catch-up that brings Forever's file keeps `CT.Spells` and its four callers.
Tested in `tools/test_era.lua`.

### The upgrade quest reads Era's quest log
`OnQuest` and `QuestReady` in `Logic/UpgradeQuest.lua` fall back to
`QuestLog:Find` (the classic quest log calls) when the newer quest calls
don't answer, so a quest in the log, and done, counts on Era. A catch-up
that brings Forever's file keeps the fallbacks. Tested in `tools/test_era.lua`.

### Item tooltips without C_TooltipInfo
`Items.TooltipData` in `Data/Items.lua` reads an item's tooltip lines from
`C_TooltipInfo` when the client has it, else off a hidden tooltip of the
addon's own (`BlackthornesEquipmentScanTip`). `Items:SchoolDamage`,
`Items:ClassesOnTooltip` and `UI/BagIcons.lua`'s tool check read through it.
A catch-up keeps it. Tested in `tools/test_era.lua`.

### Show on map uses Equipment's own pin

Era's client takes no map pin of its own (`C_Map.SetUserWaypoint` may be
there, but no map takes one), so Show on map said "Couldn't put a pin on
the map." `Waypoints:Pin` now keeps the place in `Waypoints.marked`
(`Waypoints:Mark`, one at a time, for the session) and `UI/MapPins.lua`
draws it in the gold ring the tracked hunts use, then opens the world map
on that zone. The pin's hover leaves out "Click to pin it on your map"
where the game takes no pin (`Waypoints:GamePins`). Only with the Map Pins
setting off does it still say it couldn't. A Forever change to
`Logic/Waypoints.lua` or `UI/MapPins.lua` is a clash to blend, keeping
`Mark`. Tested in `tools/test_hunts.lua`.

Forever's `9992e47` ("Show on Map works without the game's pin") was
blended in on 2026-10-29, on top of `Mark` rather than Forever's
`MapPins:Spotlight`: with no game pin the quest arrow shows the way
(`Waypoints:AimArrow`), the marker goes once you stand on it
(`MapPins:MarkDone`, `MapPins.Reached`), and a place with only a zone gets
a "Somewhere in ZONE" marker in the zone's middle (`Waypoints:ShowArea`,
`marked.area`), from Show on map in the quest panel and the quest log too.
Forever's own zones stay out of `ZONE_MAPS`.

### Talent points refresh the upgrades

Forever says talents moved with `TRAIT_CONFIG_UPDATED`; Era says it with
`CHARACTER_POINTS_CHANGED` and `PLAYER_TALENT_UPDATE`. `Logic/Weights.lua`
and `Logic/Alts.lua` already heard both, but the finder's kept verdicts,
the bag arrows, the tooltip lines, the upgrade quest and the gear window
heard only Forever's, so a new spec on Era kept the old upgrades until the
next gear or level change. They hear Era's too now (`Finder:OnEnable`,
`BagIcons` and `FinderUI` `EVENTS`, `Tooltip:OnEnable`, `UpgradeQuest`'s
`RESCAN_ON`). A catch-up keeps them. Tested in `tools/test_era.lua`.

## Not yet done
- Talent tabs, stats and the shared class training come next, a small PR
  each (the project's `equipment-classic-plan.md`). Each adds its line here.
- Skyborne races in `Finder.Side` and `FOREVER_DUNGEON_PLACES` are left in;
  they are harmless on Era.
- Not yet seen in an Era client. Client calls are read in a pcall.

## The house look (2026-10-29)

- Brought over from Forever's "One look across the five addons". The game
  calls it uses (`CreateFrame`, `C_Timer.After`, `GetTime`, the usual frame
  methods) are all in Era, so nothing needed a fallback.
- No Arrow Size here: the shared choice is heard and left alone.

## The one window

- `UI/SharedWindow.lua` is Classic's own (2026-10-30); Forever has no copy
  yet. "One Window:" is on unless unticked (2026-10-30). At the auction
  house only Tradeskills shows in it.
- Equipment's gear window and its Dungeon Quests, Dungeon Loot and Settings
  tabs move into it when ticked (`FinderUI.host`, `Route`, `Closed`);
  Forever's FinderWindow has none of it.
- Docking beside the auction house, mailbox, vendor and trainer (2026-10-30) is in the
  shared file, so Forever has none of it either.

## Bear Tank weighs weapon damage lightly

Forever's Bear Tank set (`0746854`) weighs weapon dps at 3, since Forever's
forms scale with the weapon. On Era they don't, so Classic's set has
`meleeDps = 0.3`, a tie-breaker. Forever also moved Feral Combat to a cat
set (less stamina and armor, no dodge or defense); Classic keeps its Feral
Combat weights as they were.

## Healers' spell power

Forever's `f83b893` counts gear that adds "damage and healing" toward both
spell power and healing, and halves the healers' spell power weight (0.8
to 0.4, Holy 0.9 to 0.45) so it isn't counted twice. Classic takes both,
but keeps its own weapon damage (0.3) and armor (0.01) weights for
Restoration druids and shamans, as for every caster (`f4a4f22`).

## The way there card keeps Era's look

Forever's newer travel steps came over (2026-12-06), but Era keeps its
older card with a row a step and its own dial. A step's "around" line
(Walk Around Danger) goes under the step you are on, a teleport reads like
the Hearthstone, and the arrow turns pale blue on a corpse run. Forever's
walked borders (`Data/TravelPaths.lua`) came too; all six are in zones Era
shares.

## Hit Cap: Same Level or Raid Bosses

"Hit Cap:" on the Gear page (per character, `hitCap`, nil for Same Level)
uses Era's numbers: 5% weapons and 3% spells against your level, 9% and
16% against raid bosses. Forever uses its own.

## Fixes taken from Forever on 2026-12-19

- A level-up drops nothing but the rolled link kept for each pick: Era
  keeps no item stats cache, so Forever's `0538c3f` stats part is not
  needed.
- The upgrade quest picks again after the stat weights change, but
  Classic's Stat Weights window already opens on the spec in use, so
  Forever's Stat Weights page part of `37c6f5b` is left out.
- Put It On equips from the cursor (`Wear.Equip`); Classic has no Switch
  Gear or Put Them On, which Forever's `5bd221f` also moved over.
- The bank gear read waits for the bank to stay open (`Alts.bankShown`);
  Classic reads the bank only for the note, with no Off Spec outfit.
