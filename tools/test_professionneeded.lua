-- The profession and skill an item needs, on its tooltip and where to get
-- it. Era has no My Gear or Gear Road, so only those two are checked.

local env = dofile(lfs_cwd .. "/tools/testenv.lua")
local suite = env.NewSuite("professionneeded")

local LEATHER = 2
local function Gear(agility)
    return { loc = "INVTYPE_HEAD", class = 4, subclass = LEATHER, bind = 0,
        stats = { ITEM_MOD_AGILITY_SHORT = agility } }
end

local function Load(locale)
    local ns = env.Load(locale)
    _G.UnitClass = function() return "Hunter", "HUNTER", 3 end
    _G.UnitFactionGroup = function() return "Alliance", "Alliance" end
    _G.UnitRace = function() return "Human", "Human", 1 end
    _G.InCombatLockdown = function() return false end
    _G.C_TooltipInfo = nil
    _G.C_TradeSkillUI = nil
    env.InstallItems({ ["item:800"] = Gear(5), ["item:1101"] = Gear(12), ["item:1102"] = Gear(11) },
        { [1] = "item:800" }, { [0] = {} }, 20)
    ns.Sources.ITEMS, ns.Sources.FOREVER = {}, {}
    ns.RollData.ITEMS = {}
    ns.Crafts.ITEMS = {
        -- Goggles only an engineer can wear, and a tailor's hat for anyone.
        [1101] = { 202, 230, 3934, 15, 20, 0, 0, 0, m = {}, w = { 202, 245 } },
        [1102] = { 197, 225, 3935, 15, 20, 0, 0, 0, m = {} },
    }
    for _, module in ipairs(ns.moduleOrder) do if module.OnEnable then module:OnEnable() end end
    return ns
end

local ns = Load()
suite.check("the tooltip names the profession and skill",
    ns.Crafting:TooltipLine(1102) == "Made with Tailoring 225", ns.Crafting:TooltipLine(1102))

-- A few late recipes carry a skill of 1 that is not so.
ns.Crafts.ITEMS[1103] = { 202, 1, 3936, 15, 20, 0, 0, 0, m = {} }
ns.Crafts.ITEMS[1104] = { 197, 1, 3937, 1, 5, 0, 0, 0, m = {}, s = 1 }
local function Made(itemID, profession, state)
    return ns.Crafting:Describe({ kind = "craft", itemID = itemID, state = state or "other", profession = profession, skill = 1 },
        ns.Finder.Money)
end
suite.check("a skill the data does not know is left out", Made(1103, "Engineering") == "Made with Engineering",
    Made(1103, "Engineering"))
suite.check("and when you can learn it", Made(1103, "Engineering", "learn") == "Engineering: you can learn it",
    Made(1103, "Engineering", "learn"))
suite.check("a recipe that comes with the profession keeps its 1", Made(1104, "Tailoring") == "Made with Tailoring 1",
    Made(1104, "Tailoring"))
suite.check("you can make it names the skill", ns.Crafting:Describe({ kind = "craft", itemID = 1102, state = "known",
    profession = "Tailoring", skill = 225 }, ns.Finder.Money):find("You can make it (Tailoring 225)", 1, true) ~= nil)

--------------------------------------------------------------------------------
-- An enchant's words follow gear's
--------------------------------------------------------------------------------

suite.check("an enchant you can make", ns.Enchants:Describe({ state = "known", profession = "Enchanting", skill = 150 })
    == "You can make it (Enchanting 150)", ns.Enchants:Describe({ state = "known", profession = "Enchanting", skill = 150 }))
suite.check("one with no known skill", ns.Enchants:Describe({ state = "alt", who = { "Bob Wither" },
    profession = "Enchanting" }) == "Bob Wither can make it (Enchanting)")

suite.done()
