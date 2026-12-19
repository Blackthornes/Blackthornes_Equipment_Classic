-- A one-hander judged for the off hand of someone swinging two weapons
-- (bug hunt, 2026-12-15). It was scored at full damage against the worn
-- off hand at full damage, though a weapon there deals half
-- (Compare:OffHandCut). A hard-hitting weapon with few stats read as an
-- upgrade, and the pair was worse once it went on.

local env = dofile(lfs_cwd .. "/tools/testenv.lua")
local suite = env.NewSuite("offhandpair")

local WEAPON, DAGGER = 2, 15
local function W(agi, dps) return { ITEM_MOD_AGILITY_SHORT = agi, ITEM_MOD_DAMAGE_PER_SECOND_SHORT = dps } end
local ITEMS = {
    ["item:1"] = { loc = "INVTYPE_WEAPON", class = WEAPON, subclass = DAGGER, stats = W(30, 40) }, -- main hand
    ["item:2"] = { loc = "INVTYPE_WEAPON", class = WEAPON, subclass = DAGGER, stats = W(30, 10) }, -- off hand
    ["item:3"] = { loc = "INVTYPE_WEAPON", class = WEAPON, subclass = DAGGER, stats = W(0, 0) },   -- set below
    ["item:4"] = { loc = "INVTYPE_WEAPON", class = WEAPON, subclass = DAGGER, stats = W(40, 20) }, -- better all round
}
local ns = env.Load()
_G.UnitClass = function() return "Rogue", "ROGUE", 4 end
_G.UnitFactionGroup = function() return "Alliance", "Alliance" end
_G.UnitRace = function() return "Dwarf", "Dwarf", 3 end
env.InstallItems(ITEMS, { [16] = "item:1", [17] = "item:2" }, { [0] = { [1] = "item:3", [2] = "item:4" } }, 40)
for _, module in ipairs(ns.moduleOrder) do if module.OnEnable then pcall(module.OnEnable, module) end end
local Compare, Weights = ns.Compare, ns.Weights
local weights = Weights:ForPlayer()

-- 10% over the worn off hand at full damage, with no stats.
local perDps = weights.meleeDps
ITEMS["item:3"].stats = W(0, Compare:ScoreOf("item:2", weights) * 1.10 / perDps)
Compare:ForgetScores(); if ns.Items.Forget then ns.Items.Forget() end
local held, newHeld = Compare:OffHandScore("item:2", weights), Compare:OffHandScore("item:3", weights)
suite.check("the rig: held in the off hand it is worse", newHeld < held, newHeld .. " < " .. held)

local result = Compare:JudgeCarried("item:3")
suite.check("it is no upgrade for the off hand", result and result.verdict ~= "upgrade",
    result and (tostring(result.verdict) .. " " .. tostring(result.slot) .. " " .. tostring(result.percent)))

result = Compare:JudgeCarried("item:4")
suite.check("a dagger better in every way is still an off-hand upgrade",
    result and result.verdict == "upgrade" and result.slot == 17,
    result and (tostring(result.verdict) .. " " .. tostring(result.slot)))

suite.done()
