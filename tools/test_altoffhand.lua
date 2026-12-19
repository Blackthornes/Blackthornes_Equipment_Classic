-- An off-hand weapon judged for an alt (bug hunt, 2026-12-15). The alt's
-- worn gear was weighed with the off hand at full damage, where the same
-- piece on the character playing is weighed at half (Compare:OffHandCut).
-- So an alt with a two-hander was named for an off-hand axe that reads as
-- a downgrade once that alt logs in.

local env = dofile(lfs_cwd .. "/tools/testenv.lua")
local suite = env.NewSuite("altoffhand")

local WEAPON, AXE1H, AXE2H = 2, 0, 1
local function W(str, dps) return { ITEM_MOD_STRENGTH_SHORT = str, ITEM_MOD_DAMAGE_PER_SECOND_SHORT = dps } end
local ITEMS = {
    ["item:1"] = { loc = "INVTYPE_2HWEAPON", class = WEAPON, subclass = AXE2H, stats = W(0, 50) },
    ["item:2"] = { loc = "INVTYPE_WEAPONOFFHAND", class = WEAPON, subclass = AXE1H, stats = W(0, 60) },
    ["item:4"] = { loc = "INVTYPE_WEAPON", class = WEAPON, subclass = AXE1H, stats = W(30, 10) },
    ["item:5"] = { loc = "INVTYPE_WEAPON", class = WEAPON, subclass = AXE1H, stats = W(30, 40) },
    ["item:9"] = { loc = "INVTYPE_CHEST", class = 4, subclass = 1, stats = { ITEM_MOD_INTELLECT_SHORT = 5 } },
}
local ns = env.Load()
local class, guid, worn = "MAGE", "Player-1-0000000A", { [5] = "item:9" }
_G.UnitClass = function() return class, class end
_G.UnitGUID = function() return guid end
_G.UnitName = function() return guid == "Player-1-0000000A" and "Mage" or "Warrior" end
_G.GetRealmName = function() return "Here" end
_G.UnitFactionGroup = function() return "Alliance", "Alliance" end
_G.UnitRace = function() return "Dwarf", "Dwarf", 3 end
env.InstallItems(ITEMS, worn, { [0] = { [1] = "item:2" } }, 40)
_G.GetInventoryItemLink = function(_, slot) return worn[slot] end
_G.C_Container.GetContainerItemInfo = function() return { quality = 2, isBound = false, stackCount = 1 } end
for _, module in ipairs(ns.moduleOrder) do if module.OnEnable then pcall(module.OnEnable, module) end end
local Alts, Compare = ns.Alts, ns.Compare

-- The warrior alt's note: level 40, a two-hander on.
local note = { class = "WARRIOR", level = 40, spec = "arms", realm = "Here",
    faction = "Alliance", name = "Warrior", worn = { [16] = "item:1" }, at = 1 }
Alts:Notes()["Player-1-0000000B"] = note

local best = Alts:BestFor("item:2", 0, 1)
suite.check("the off-hand axe is no upgrade for the alt with a two-hander",
    not (best and best.key == "Player-1-0000000B"), best and (best.key .. " +" .. tostring(best.gain)))

-- The alt swings two axes: a hard-hitting axe with no stats is weighed at
-- half its damage in the off hand, against the worn off hand at half.
note.worn = { [16] = "item:5", [17] = "item:4" }
local weights = ns.Weights:Get("WARRIOR", "arms")
local perDps = weights.meleeDps
-- 10% over the worn off hand at full damage, well under it at half.
ITEMS["item:6"] = { loc = "INVTYPE_WEAPONOFFHAND", class = WEAPON, subclass = AXE1H,
    stats = W(0, Compare:ScoreOf("item:4", weights) * 1.10 / perDps) }
local judged = Alts:Judge(note, "item:6")
suite.check("the off-hand axe is no upgrade over the worn pair's off hand", judged == nil,
    judged and tostring(judged.gain))

-- Played on the warrior, the same axe reads the same.
class, guid, worn = "WARRIOR", "Player-1-0000000B", { [16] = "item:1" }
ns.charDB.spec = "arms"
ns.Weights:ForgetPoints(); Compare:ForgetScores(); if ns.Items.Forget then ns.Items.Forget() end
local result = Compare:JudgeCarried("item:2")
suite.check("played on that alt, the axe is no upgrade either", result and result.verdict ~= "upgrade",
    result and tostring(result.verdict))

suite.done()
