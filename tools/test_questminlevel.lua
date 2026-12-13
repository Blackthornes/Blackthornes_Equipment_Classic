-- A quest never opens above its own level.
--
-- The save keeps the level of the character who first saw a quest as the
-- level it opens at, so a level 20 quest first seen at 49 stayed out of Find
-- Upgrades and Upgrade Quest until 49 (deep audit, 2026-12-07: 420 of the
-- shipped quests opened above their own level). And once a quest was
-- learned, a lower level or a giver seen later was never used.

local env = dofile(lfs_cwd .. "/tools/testenv.lua")
local suite = env.NewSuite("quest lowest level")
local ns = env.Load()
ns.db = ns.db or {}
ns.db.learnedQuests = {}
ns.QuestLearn:LayAll()
local Finder = ns.Finder
Finder.QuestDone = function() return false end

--- Is `questID` a place to get `itemID` for a character of this level and side?
local function Shown(itemID, questID, level, faction)
    local player = {}
    for key, value in pairs(Finder:Player() or {}) do player[key] = value end
    player.level, player.faction = level, faction
    player.raceBit = faction == "A" and 1 or 2   -- a human or an orc
    for _, source in ipairs(Finder:SourcesFor(itemID, player) or {}) do
        if source.kind == "quest" and source.questID == questID then return true end
    end
    return false
end

-- A record that says nothing of the quest's level keeps its own.
ns.QuestLearn:Lay(990001, { title = "No Level Said", min = 12, rewards = {} })
suite.check("a record with no quest level keeps the level it opens at", ns.Sources.QUESTS[990001][2] == 12)
ns.QuestLearn:Lay(990002, { title = "Seen Late", level = 18, min = 30, rewards = {} })
suite.check("a new record never opens above its own level", ns.Sources.QUESTS[990002][2] == 18)

-- A quest learned first at a late level; the player's own game later saw it
-- lower, from its giver. (Era ships no learned quests, so it is laid here.)
ns.QuestLearn:Lay(990003, { title = "Learned Late", level = 20, min = 20, rewards = {} })
local row = ns.Sources.QUESTS[990003]
suite.check("the first reading names no giver", row[6] == "")
ns.QuestLearn:Lay(990003, { title = "Learned Late", level = 20, min = 14, giver = "Test Giver",
    zone = "Orgrimmar", x = 50.5, y = 60.5, rewards = {} })
suite.check("your own lower reading lowers it", row[2] == 14)
suite.check("and names the giver the first left out", row[6] == "Test Giver" and row[8] == 50.5 and row[9] == 60.5)
ns.QuestLearn:Lay(990003, { title = "Learned Late", level = 20, min = 40, giver = "Someone Else", rewards = {} })
suite.check("a later, higher reading never raises it", row[2] == 14)
suite.check("and never swaps a giver already known", row[6] == "Test Giver")

-- A Classic quest keeps Classic's levels and giver.
local classicID
for questID, quest in pairs(ns.Sources.QUESTS) do
    if not quest.learned and (quest[6] or "") ~= "" and (quest[2] or 0) > 1 then classicID = questID break end
end
local classic = ns.Sources.QUESTS[classicID]
local before = { classic[2], classic[6] }
ns.QuestLearn:Lay(classicID, { title = classic[1], level = classic[3], min = 1, giver = "Not Them", rewards = {} })
suite.check("a Classic quest keeps Classic's level and giver", classic[2] == before[1] and classic[6] == before[2])

suite.done()
