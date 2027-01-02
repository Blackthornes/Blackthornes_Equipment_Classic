# Forever sync

Where this Classic Era copy stands against Forever Equipment
(`Blackthornes/Blackthornes_Equipment`). Forever is only ever read from here.

Last Forever commit copied over: `737d714` (Forever main, 2027-01-02; only the ideas below).
The first copy was made from `b871fde` (Forever main, the merge of
its PR #244, 2026-10-23). This copy was made from it with its history on
2026-10-24.
- `9ff6328` Shared minimap button shows the Blackthornes thorn B (2026-10-29,
  taken as it is: `UI/SharedMinimap.lua` at FILE_VERSION 2,
  `Media/Frame/MinimapBadge.tga` and `tools/make_minimap_art.py`, the same
  in all five Classic repos).
- `3975656` Slim the shared minimap menu: names only, sized to fit (2026-10-29,
  taken as it is: `UI/SharedMinimap.lua` at FILE_VERSION 3 and its test, the
  same in all five Classic repos).
- `d77e903` Settings: "Show Descriptions" in Title Case (2026-10-29,
  Forever PR #255, as it is).
- `804f19c` Dress the slot upgrades list in the house frame (2026-10-29,
  Forever PR #254, as it is).
- `e2089ea` Gold rim and close gem on the upgrade banner and the training
  drawer (2026-10-29, Forever PR #253, as it is).
- `7bccd3e` One look across the five addons (2026-10-29, Forever PR #268):
  `UI/HouseKit.lua`, `UI/RowMenu.lua`, `UI/Notice.lua` and
  `UI/SharedChoices.lua` as they are (the same in all five Classic repos),
  Upgrade Hunts' view tabs and panel gems, the upgrade quest's Options
  menu, Transparent for both panels (`UI/SeeThrough.lua`), one-line finder
  rows, Title Case buttons and the General page. Left out: Arrow Size
  (Equipment Classic has none). Show on Map keeps Classic's own pin.
  `UI/Plaque.lua` keeps Classic's own copy with the new `Plaque.TextWidth`,
  the same in Farmer, Pets, Equipment and Tradeskills Classic.
- `75bbd77` One Window steps aside for an open letter (2026-10-31): docked at
  the mailbox it moves beside the letter and back, and tells side panels
  when it docks, moves or undocks (`SharedWindow.Watch`, `DockedFrame`).
  `UI/SharedWindow.lua` is FILE_VERSION 5, the same in all five Classic
  repos.
- `35bf2b0` Set Default under Window Position keeps the one window's tab
  in place (2026-11-02, as it is).
- `23f0435` The gear slot tooltip and Alt-click list follow the upgrade
  window's source filters (2026-11-02, as it is).

- 2026-12-19: Veil fixes `1fb4687` and `94ac836` (the wheel part of
  `a65cb8e` stays out); `15fb335` the one window stays shut after a close on
  leaving a vendor (Classic SharedWindow FILE_VERSION 11, with its test).
  Not taken: `d65d9cc`, since Classic has no switches or toggle chips and
  its house kit chips already measure their own label.
  Also taken the same day, by hand onto Classic's code: `6074cae`,
  `410a177`, `2d08a56` and `f535124` (school damage lines read in every
  language the addon speaks, weapon skills named in the player's words,
  with the language guard test); `9596548` (item reads that ask the server
  wait while a quest or gossip window is open); the rolled link cache of
  `0538c3f` (Era keeps no stats cache, so a level-up drops nothing else);
  `861d9d3` (the vendor list read once a burst settles); `37c6f5b` (the
  upgrade quest is picked again after the stat weights change; the Stat
  Weights page part is left out, since Classic's weights window already
  opens on the spec in use); `da15ad8` (bank gear kept when the bank shuts
  before its first read, in `Logic/Alts.lua` with a check in
  `tools/test_alts.lua`); `ddf9fcc` (off-hand weapons at half damage for
  alts and weapon pairs); `5bd221f` (Put It On picks the piece up and
  equips it from the cursor, so the bind box stays; the Switch Gear and
  Put Them On parts are left out, Classic has neither); `95c8c21` (class
  training: the trainer's own level wins and is kept, the shared
  `Logic/ClassTraining.lua` changed only by Forever's diff); `c5827da` and
  `3bfa9d1` (a key to open or close the window, in the addon's own Key
  Bindings section, as Pets and Farmer Classic have it).
  Not taken: the quest side parts of `6074cae` (they lean on shipped
  Forever quest data, which Era leaves out) and its Off Spec, tracking and
  bag icon parts; `2608fd5` (places kept between scans builds on the
  finder's list of gear with no source, which Classic lacks); `aab3e19`
  (Classic has no quest greeting check); `4ef7700` (Forever's hit cap
  numbers); `92d9975` (the slim strip). The line above stays where it is,
  since `2608fd5` is not in.

Every catch-up reads `docs/CLASSIC_DIFFERENCES.md` first, and the PR that
brings Forever commits over updates the line above to the newest one it took.

Brought over one at a time since:

- `d55c65e` "Keep mail and plate as later upgrades only from level 38",
  blended with Classic's PR #6 (see "Mail and plate learned later" in
  `docs/CLASSIC_DIFFERENCES.md`).
- `3308557` Start release posts with the game name (2026-10-24, copied
  by hand with "Classic Era" in place of "Forever"; see
  "Discord release posts" in `docs/CLASSIC_DIFFERENCES.md`).
- `65e6c1e`, `80b98c4` and `90074aa` (sending vendors and quests to
  Blackthornes, 2026-10-26), with Classic's own recipients; see "Sending
  vendors and quests to Blackthornes goes to Era characters" in
  `docs/CLASSIC_DIFFERENCES.md`.
- `c281a6e` One minimap button for every Blackthornes addon (2026-10-28,
  Forever PR #261, cherry-picked as it is; `UI/SharedMinimap.lua` and its test
  are the same in all five Classic repos).
- `0d0b503` Time arrow flights by their real length (2026-10-29, as it is).
- `9992e47` Show on Map works without the game's pin (2026-10-29, blended
  on top of Classic's own marker; see "Show on map uses Equipment's own pin"
  in `docs/CLASSIC_DIFFERENCES.md`).
- `dea75f5` (Butler's) the way there card's rows grow when a step wraps
  (2026-10-29, `UI/TravelCard.lua` only).
- Picked fixes (2026-11-07, the owner said yes): the folded One Window
  opens full after docking (`UI/SharedWindow.lua` FILE_VERSION 8, the same
  in all five Classic repos) and `9d73ccf` soulbound gear is never offered
  to an alt (`Tooltip:BagSlot` also reads Era's bag buttons, whose bag is
  their frame's ID). `102d211` (white gear for casters) is not taken:
  Classic already weighs weapon damage and armor for casters (`f4a4f22`).
- `0746854` Bear Tank for druids (2026-11-07, the owner said yes): the new
  spec, its six-language name and `tank` meaning Bear Tank for a druid.
  Forever's cat reweighting of Feral Combat is not taken, and Bear Form's
  weapon dps counts only as a tie-breaker on Era (see "Bear Tank weighs
  weapon damage lightly" in `docs/CLASSIC_DIFFERENCES.md`).
- `db40457` The upgrade banner can be dragged and keeps its spot per
  character, right-click puts it back (2026-11-07, the owner said yes; as it
  is, with its six-language hover line).
- Weekly check of 2026-11-14 (the owner said do them all, 2026-11-15):
  `0410c9e` and `cca5fc1` Mute All Sounds and window spots
  (`UI/SharedWindow.lua` FILE_VERSION 9 and `UI/WhatsNew.lua` FILE_VERSION
  7, the same in all five Classic repos; the window test uses Era's
  `AuctionFrame`), `2638eef` Queue It on a later pattern (needs
  Tradeskills' `af0f9af`), and the fixes `0252e00`, `39a97ee`, `02a0b14`,
  `3ffd3da`, `f83b893`, `b49f9dc`, `9e8c4b9`, `5516776`, `7fa5228`,
  `e9d2298`, `121d28b`, `e6f59e1`, `ae7ab5e`, `d71177a` and `890e67e`.
  Kept Classic's own: the talent events (`CHARACTER_POINTS_CHANGED`,
  `PLAYER_TALENT_UPDATE`) wherever Forever lists only
  `TRAIT_CONFIG_UPDATED`, and the healers' weapon damage and armor weights
  (only their spell power halved, see "Healers' spell power" in
  `docs/CLASSIC_DIFFERENCES.md`). Left out for now: set bonuses
  (`72f72d7` and what follows, `ReplacedSlots` and `WithSets` in
  `Compare.lua`) and "its giver no longer offers it" (`NotOffered`).
  The upgrade quest panel redesign came after the mockup (the owner said
  build it, 2026-11-15): `215bfc8`, `53d4d5d`, `323d0c1`, `2b4c6b5`,
  `911fd57`, `01e2083`, `c024185`, `4b2b0b0` and `6955d86`. The map marker
  clicks went on Era's own Show on map pin (`Waypoints.marked`), since
  Classic has no `MapPins:Spotlight`.
- Idea checks of 2026-11-21 and 2026-11-28 (the owner said merge them,
  2026-11-30): `0d9699c`, `0a1f633`, `d0b844d`, `83699d5`, `e50a98c`,
  `4d34695`, `e9ed6f1`, `7810f5e`, `9bdc5e1`, `963b8ae`, `17be96e`,
  `d8bb688`, `8f7e47d`, `f27e781`, `e54b4d9`, `a5ca172`, `ced4d31`,
  `d8b8cb0`, `524addf`, `439982f`, `5203d3d`, `5762a84`, `356775a`,
  `54f72da` and `b1a004d`. `5762a84` Search Again sits in the upgrade quest's
  Options menu, since Classic has no small panel; `54f72da` marks owned gear
  in Dungeon Loot, since Classic has no Dungeons tab. `356775a` keeps
  Classic's own `Data/ForeverDrops.lua` and `tools/forever_facts.json`.
  `7810f5e` takes only the other side's quest check, not `NotOffered`.
  `5ca0a17` (hunters and thrown) needs nothing: Classic's hunter weapon list
  has no thrown. Left for their own port: `c356890` (needs Forever's realm
  code), `cba377c` (needs Forever's My Gear list, and Era links carry hex
  colours), `fabe081` and `409a9b6` (the partner weapon; they build on
  Forever's newer finder loop and tooltip block) and `1af561c` (its quest
  data was made from Forever's quest list and maps, so it needs making
  again from Classic's).
- Catch-up of 2026-12-06 (the owner said catch up and merge, no asking):
  `2d16eed` (materials in the bags no longer tick the skill and recipe
  steps), `80b7a69` and `3effe7e` (off-hand weapons weighed at half their
  damage, with `OffHandCut` and `OffHandScore` from `a7cd37d`; Classic reads
  `weights.meleeDps` since it has no `Weights.WeightOf`, and the test asks
  `Weights:ForPlayer()` since Classic's Judge keeps no weights on its
  answer), `a018912` (makers only on this realm and side), `9237b16` (the
  shared table built less often, the idea check leftover) and `d241a33`
  (the next batch asked for at once). `e557cf4` needs nothing: Classic
  already shows no Forever tag. Left out: everything built on Forever's
  `Core/Worker.lua`, backup weapons or Off Spec (`258ed78`, `5aaf850`,
  `341d13e`, `0e2cf65`, `1b74887`, `619dbf1`, `47fa72b`, `113fb1a`,
  `a86256b`, `39459c0`, `fd84240`, `d403e2a`, `69e90ed`, `9162370`,
  `3ff70f8`, `df13e22`, `576a509`, `a7b6942`, `bd5bc2c`) and `870147f`
  (its test is for Forever's character sheet); data made from Forever's
  tables (`db20af1`, `1af561c`, `b0c1a53`); Forever's Dungeons tab
  (`b642fd6`); the tooltip reorder that drops the boss drop line Classic
  keeps (`2ae9ec4`); shared files and looks, done by their own catch-up
  (arrow, travel, SharedWindow, Settings and look commits); class training,
  kept the same as Butler's (`691076b`, `9678376`, `18fcaf6`); Who Makes It,
  which needs a Tradeskills change (`5b18f50`); Forever's sharing recipient
  (`3c540b9`); commits that name other addons; release tools, notes, data
  refreshes and changelogs. Still left from before: `c356890`, `cba377c`,
  `fabe081` and `409a9b6`.
- Shared travel and arrow files, the same in all five Classic repos
  (2026-12-06): `56ef6fa`, `9a4b4fa`, `c966260`, `b44f7eb`, `837b2c9`,
  `f5a2a54` and `47bd0bd` (Farmer's; the same files here): mage portals and teleports, Walk
  Around Danger, roads and paths (`Data/TravelPaths.lua`: six walked
  borders, all in zones Era shares), the trail, steadier steps, boats and the
  corpse run, with "Use Teleports:", "Walk Around Danger:", "Show Trail:"
  and "Corpse Run:" under Guide Me (on unless unticked, shared through
  `UI/SharedChoices.lua`). The card and arrow looks those commits came
  with (`671a4fc`, `c3f783e`, `9015c91`, `9e47da4`) were not taken: Era
  keeps its own card and dial, and only the words and the ghost tint came.
- `ab2c7fb` and `c6611e7` the arrow put away for good: its close
  gem (or TomTom's arrow cleared) cancels what it tracked, and a newer
  Blackthornes arrow puts it away (2026-12-06; the big map marker parts left out
  where Era has no marker for them).
- Shared fixes (2026-12-06, the same in all five): `b16792e` notes pushed
  out are reused (`UI/Notice.lua`; its HouseKit part has nothing to fix on
  Era); `07b3699` an addon drawer that takes the minimap button keeps it
  (`UI/SharedMinimap.lua` FILE_VERSION 4, `SharedMinimap.TakenAway`);
  `e408e2f` vendor pop-ups show over the one window (`UI/SharedWindow.lua`
  FILE_VERSION 10, `SharedWindow.STRATA`, `Strata`, the vendor's `below`).
  Not taken: `bd73884` (a launcher needs another library), `564cda0` and
  `d12dbff` (built on Forever's newer window, which Era's has not caught up to).
- Idea check 2026-12-12 (the owner said do every one that fits Era):
  `00d8c0a`, `691076b`, `9678376`, `18fcaf6` (class training lines can
  be skipped, Take Me There), `61d7bf0` (roll names only on English
  clients), `ec5d546` (a quest never opens above its own level; only
  `OpensAt`, `HOME_SIDES` and the learned-quest part, since Era ships no
  Forever quest data), `dc4e56b` (dungeon quests keep a capital's side),
  `6ec0f03` (enchant names in the player's language), `2df0d6b`'s hit cap
  choice (Era's own numbers, see CLASSIC_DIFFERENCES), the shared
  minimap (`UI/SharedMinimap.lua` FILE_VERSION 5) and travel
  (`Logic/Travel.lua` FILE_VERSION 9, Hearthstone timing). Not taken:
  `9237b16` (already here), `1f6d6da`'s small panel and `2d874ee`
  (Forever's newer windows), `f721233`, `3306daf`, `b961ec3` (Forever data
  tools), `2df0d6b`'s Mental Dexterity (not in Era).
- Idea check 2026-12-26 (the owner said build all that fit): `c943e83`
  (an animation stopped mid step stays stopped), `8f6b2c4` and
  `2b7fde6`, `c0c0fe2` in game parts only (a player's name is never kept
  as a quest's giver; the Forever data tools stay as they were),
  `04db313` (the upgrade banner shows with Upgrades in Chat off), the
  Alts, enchant and Also Good parts of `9407861`, and What's New using
  the player's font (`UI/WhatsNew.lua` FILE_VERSION 8). Not taken:
  `f181f0a` and `748ec38` (lean on Butler and Forever alt code Era lacks),
  `86b261e` and `6353269` (Forever's newer windows and backup weapons),
  `befbf48`, `447869f`, `c8af908`, `b84721f` ("no use" for Butler, whose
  Sell Common Gear Drops Era skipped), `b73e892`, `6a9b4e7` (class
  training stays the same as Butler Classic's).
- Idea check 2027-01-02 (built with no input, as the owner set it):
  `38f2086` (the bug check, secure buttons against labels included),
  `90ed3c6` and `f2d8ea5` (the last spec stays when the talents go quiet),
  `e0d2668` and `9632a38` (Count My Enchants, off to start; the Inspect
  Gear, Why It's Better, Backup Weapons and Off Spec parts left out), and
  `5c05fdc`, `7255e19`, `737d714` (the profession and skill an item needs,
  on the tooltip and where to get it; My Gear and Gear Road are Forever's).
  Not taken: `30f63de`, `59bb241`, `fba004c`, `374bf94`, `a5d2dca` (Banner
  Stays, built on Forever's newer banner strip; Era's banner is the older
  build), `ff9d7c8` and `29e257f` (a two-hander against a pair, built on
  Backup Weapons and Forever's newer off hand math).
