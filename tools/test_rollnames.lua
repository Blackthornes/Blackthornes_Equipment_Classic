-- Random roll names on a client in another language.
--
-- The roll names ("of the Monkey", "of the Bear") are Classic's English
-- names, so a German, French, Spanish, Russian or Chinese player read
-- "of the Monkey" in the item tooltip and on Find Upgrades (deep audit,
-- 2026-12-07). There the roll is described by its stats alone, in the
-- player's language, as a roll with no known name already is.

local env = dofile(lfs_cwd .. "/tools/testenv.lua")
local suite = env.NewSuite("roll names")

local function Chest(stats)
    return { loc = "INVTYPE_CHEST", class = 4, subclass = 2, stats = stats }
end

local ITEMS = {
    ["item:900"] = Chest({ ITEM_MOD_AGILITY_SHORT = 10 }),
    ["item:4000"] = Chest({ RESISTANCE0_NAME = 50 }),
    ["item:4000::::::1"] = Chest({ RESISTANCE0_NAME = 50, ITEM_MOD_AGILITY_SHORT = 8, ITEM_MOD_STAMINA_SHORT = 8 }),
}

local ns = env.Load("deDE")
_G.UnitClass = function() return "Hunter", "HUNTER", 3 end
_G.UnitFactionGroup = function() return "Alliance", "Alliance" end
_G.UnitRace = function() return "Human", "Human", 1 end
env.InstallItems(ITEMS, { [5] = "item:900" }, {}, 20)

local name, stats = ns.Rolls:Describe("item:4000::::::1")
suite.check("a German client gets no English roll name", name == nil, name)
suite.check("but still reads what the roll adds", type(stats) == "string" and stats:find("+8", 1, true) ~= nil, stats)

local lines = ns.Tooltip:MoreLines("item:4000::::::1")
local line
for _, entry in ipairs(lines) do
    if entry.key == "suffix" then line = entry end
end
suite.check("the tooltip shows the roll line", line ~= nil)
suite.check("in the player's language, with no English name",
    line and not line[1]:find("of the", 1, true) and line[1] == ns.L.Format("Random roll: %s", stats), line and line[1])

local text = ns.Finder.RollText({ roll = { link = "item:4000::::::1", chance = 30, upgradeChance = 30 } })
suite.check("Find Upgrades' roll line names no English roll either",
    type(text) == "string" and not text:find("of the", 1, true), text)

suite.done()
