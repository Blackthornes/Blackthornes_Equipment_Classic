-- Class training's skips (Logic/ClassTraining.lua, the same file as
-- Butler's). A skip covers the whole spell (a player asked, the owner said
-- yes, 2026-12-06).
--
-- What must hold:
--   1. Each rank's line is its first rank, by the rank before, and by name
--      past a gap in the data.
--   2. A skip from any rank hides every rank, now and after a level, from
--      the plan and its cost, for the character playing only; Butler's
--      copy is told.
--   3. Old one-rank records still count; bringing the spell back clears
--      them too.
--   4. With no GUID nothing is kept.
--   5. A skipped spell always has one row to bring it back, even before
--      any rank is due.

local env = dofile(lfs_cwd .. "/tools/testenv.lua")
local suite = env.NewSuite("classskips")

local ns = env.Load()
ns.CLASS_SPELLS = { MAGE = {
    { 1, 4, 1, "Frostbolt" },
    { 2, 8, 2, "Frostbolt", nil, 1 },
    { 3, 10, 1, "Frost Nova" },
    { 4, 12, 3, "Frostbolt", nil, 2 },
    { 6, 12, 1, "Quest Spell" },
} }
ns.CLASS_SPELL_PRICES = { [2] = 100, [3] = 150, [4] = 300, [6] = 50 }

local level, guid = 6, "Player-1-AAA"
local savedGUID = _G.UnitGUID
_G.UnitClass = function() return "Mage", "MAGE", 8 end
_G.UnitLevel = function() return level end
_G.UnitRace = function() return "Human", "Human", 1 end
_G.UnitGUID = function() return guid end
_G.IsPlayerSpell = function(id) return id == 1 end

for _, module in ipairs(ns.moduleOrder) do
    if module.OnEnable then module:OnEnable() end
end
local CT = ns.ClassTraining
CT:Data().skipped, CT:Data().skippedLines = {}, {}
CT:Changed()

local told = {}
_G.BlackthornesButler = { ClassTraining = {
    OwnSkips = function() return nil end,
    KeepSkip = function() end,
    KeepLineSkip = function(_, who, id, at) told[#told + 1] = { who, id, at } end,
} }

-- 1.
suite.check("each rank's line is its first rank", CT:LineOf(4) == 1 and CT:LineOf(2) == 1 and CT:LineOf(3) == 3)
local gap = CT.LinesOf({ { 20, 1, 1, "Holy Light" }, { 21, 6, 2, "Holy Light", nil, 20 }, { 22, 30, 5, "Holy Light" } })
suite.check("a gap in the data still joins the line", gap[22] == 20 and gap[21] == 20)

-- 2.
suite.check("a skip from any rank", CT:SetLineSkipped(2, true))
suite.check("kept under the first rank", (CT:Data().skippedLines[guid][1] or 0) > 0)
suite.check("Butler's copy is told", told[1] and told[1][1] == guid and told[1][2] == 1)
level = 12
CT:Changed()
local ids = {}
for _, spell in ipairs(CT:Plan().ready) do ids[#ids + 1] = spell.id end
suite.check("later ranks stay skipped after a level", table.concat(ids, ",") == "3,6", table.concat(ids, ","))
suite.check("and leave the cost", CT:Plan().cost == 200, CT:Plan().cost)
suite.check("named once in the skipped list", #CT:SkippedLines() == 1 and CT:SkippedLines()[1].name == "Frostbolt")
guid = "Player-1-BBB"
CT:Changed()
suite.check("another character keeps its own list", not CT:IsSkipped(4))
guid = nil
CT:Changed()
suite.check("nothing is kept without a GUID", CT:SetLineSkipped(3, true) == false)
guid = "Player-1-AAA"

-- One rank skipped the old way, then the whole spell (Frostbolt is still
-- skipped from 2.): one bring back clears both. Before, the old rank
-- stayed skipped until a second one (found 2026-12-06).
CT:Data().skipped[guid] = { [2] = 100 }
CT:Changed()
suite.check("the whole spell is skipped over an old one-rank skip", CT:IsSkipped(2) and CT:IsSkipped(4)
    and #CT:SkippedLines() == 1)
CT:SetLineSkipped(1, false)
suite.check("one bring back clears the old rank too", not CT:IsSkipped(2) and not CT:IsSkipped(4)
    and #CT:SkippedLines() == 0, #CT:SkippedLines())
CT:SetLineSkipped(2, true)

-- 3.
CT:Data().skipped[guid] = { [3] = 100 }
CT:Changed()
suite.check("an old one-rank skip still counts", CT:IsSkipped(3) and #CT:SkippedLines() == 2)
CT:SetLineSkipped(3, false)
CT:SetLineSkipped(4, false)
ids = {}
for _, spell in ipairs(CT:Plan().ready) do ids[#ids + 1] = spell.id end
suite.check("bringing back clears both", table.concat(ids, ",") == "2,3,4,6" and #CT:SkippedLines() == 0,
    table.concat(ids, ","))

-- 5. A spell skipped from Coming Soon, before any rank is due, still has
-- a row under Skipped: with none, Show Skipped stayed hidden and nothing
-- brought it back until its level (found 2026-12-06). One row a spell,
-- however many ranks are due.
level = 9
CT:Changed()
suite.check("Frost Nova is coming soon", CT:Plan().next[1] and CT:Plan().next[1].id == 3)
CT:SetLineSkipped(3, true)
local rows = CT:Plan().skipped
suite.check("skipped from Coming Soon, it can be brought back", #rows == 1 and rows[1].id == 3, #rows)
CT:SetLineSkipped(3, false)
suite.check("and comes back", CT:Plan().next[1] and CT:Plan().next[1].id == 3 and #CT:Plan().skipped == 0)
level = 12
CT:Changed()
CT:SetLineSkipped(2, true)
rows = CT:Plan().skipped
suite.check("a spell with two ranks due is one row", #rows == 1 and rows[1].id == 2, #rows)
CT:SetLineSkipped(2, false)

_G.BlackthornesButler = nil
_G.UnitGUID = savedGUID
CT:Data().skipped, CT:Data().skippedLines = {}, {}
CT:Changed()
suite.done()
