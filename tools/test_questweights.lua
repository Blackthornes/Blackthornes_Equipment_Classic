-- The upgrade quest follows the player's stat weights (Discord, 2026-12-15:
-- after changing their own weights, the suggestions stayed the same).
-- A quest the upgrade quest picked by itself is picked again under the new
-- weights; one the player followed by hand stays. The Stat Weights page
-- opens on the spec in use, also after the Main Spec changed.

local env = dofile(lfs_cwd .. "/tools/testenv.lua")
local suite = env.NewSuite("questweights")

local function Chest(stats) return { loc = "INVTYPE_CHEST", class = 4, subclass = 2, stats = stats } end

local ITEMS = {
    ["item:900"] = Chest({ ITEM_MOD_AGILITY_SHORT = 5 }),    -- worn
    ["item:1001"] = Chest({ ITEM_MOD_AGILITY_SHORT = 20 }),  -- vendor, agility
    ["item:1004"] = Chest({ ITEM_MOD_STRENGTH_SHORT = 25 }), -- vendor, strength
}

local ns = env.Load()
_G.UnitClass = function() return "Hunter", "HUNTER", 3 end
_G.UnitFactionGroup = function() return "Alliance", "Alliance" end
_G.UnitRace = function() return "Human", "Human", 1 end
_G.GetRealZoneText = function() return "Elwynn Forest" end
env.InstallItems(ITEMS, { [5] = "item:900" }, { [0] = {} }, 20)
_G.C_QuestLog = {
    IsQuestFlaggedCompleted = function() return false end,
    IsOnQuest = function() return false end,
    ReadyForTurnIn = function() return false end,
}

local S = ns.Sources
ns.Crafts.ITEMS = {}
ns.RollData.ITEMS = {}
S.ZONES = { [12] = "Elwynn Forest" }
S.NPCS = { [1] = { "Corina Steele", 12, 41.5, 65.9, "A" } }
S.QUESTS = {}
S.DUNGEONS = {}
S.BOSSES = {}
S.FOREVER = {}
S.ITEMS = {
    [1001] = { 15, 18, 0, 0, 1000, v = { 1, 0 } },
    [1004] = { 15, 18, 0, 0, 1000, v = { 1, 0 } },
}

local Quest, Weights = ns.UpgradeQuest, ns.Weights
local spec = Weights:CurrentSpec()

ns.HandleSlash("quest")
local quest = Quest:Current()
suite.check("a hunter's quest is the agility chest", quest and quest.itemID == 1001, quest and quest.itemID)

-- The player makes strength count far more than agility.
Weights:SetWeight("HUNTER", spec, "strength", 3)
Quest:Update()
quest = Quest:Current()
suite.check("after the weights change, the quest is the strength chest",
    quest and quest.itemID == 1004, quest and quest.itemID)
suite.check("the old pick is not skipped", not Quest:Skipped()[1001])

-- Back to the built-in weights: the agility chest again.
Weights:Reset("HUNTER", spec)
Quest:Update()
quest = Quest:Current()
suite.check("reset weights pick the agility chest again", quest and quest.itemID == 1001, quest and quest.itemID)

-- Nothing changed: the quest stays, and no new banner.
Quest:Update()
suite.check("no weight change, no new pick", Quest:Current().itemID == 1001)

-- A quest followed by hand stays the player's pick.
local finder = ns.Finder
local found = Quest:FreshScan()
local pick
for _, list in pairs(found and found.all or found and found.slots or {}) do
    for _, p in ipairs(list) do if p.itemID == 1001 then pick = p end end
end
suite.check("the agility chest is in the scan", pick ~= nil)
Quest:Follow(pick)
Weights:SetWeight("HUNTER", spec, "strength", 3)
Quest:Update()
suite.check("a quest followed by hand stays", Quest:Current().itemID == 1001, Quest:Current().itemID)
Weights:Reset("HUNTER", spec)
Quest:Update()

-- Weights for a spec that is not in use change nothing here.
local other
for _, key in ipairs(Weights.SPECS.HUNTER.order) do
    if key ~= spec then other = key break end
end
ns.charDB.upgradeQuestTabs = {}
ns.charDB.upgradeQuest = nil
Quest:Update()
suite.check("picked again from scratch", Quest:Current() and Quest:Current().itemID == 1001)
Weights:SetWeight("HUNTER", other, "strength", 3)
Quest:Update()
suite.check("another spec's weights leave the quest", Quest:Current().itemID == 1001, Quest:Current().itemID)
Weights:Reset("HUNTER", other)

_ = finder

suite.done()
