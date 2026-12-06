-- An off-hand weapon in the bags while a two-hander is worn (bug pass,
-- 2026-12-01). It counted its full damage in the bags and half once worn,
-- so a strong one showed as an upgrade, and once on, the two-hander
-- showed as the upgrade again.

local env = dofile(lfs_cwd .. "/tools/testenv.lua")
local suite = env.NewSuite("offhandbesidetwohander")

local WEAPON = 2
local ITEMS = {
    ["item:1"] = { loc = "INVTYPE_2HWEAPON", class = WEAPON, subclass = 1,
        stats = { ITEM_MOD_DAMAGE_PER_SECOND_SHORT = 40, ITEM_MOD_STRENGTH_SHORT = 20 } },
    ["item:2"] = { loc = "INVTYPE_WEAPONOFFHAND", class = WEAPON, subclass = 7,
        stats = { ITEM_MOD_DAMAGE_PER_SECOND_SHORT = 42 } },
    -- Twice the two-hander and more: better even at half its damage.
    ["item:3"] = { loc = "INVTYPE_WEAPONOFFHAND", class = WEAPON, subclass = 7,
        stats = { ITEM_MOD_DAMAGE_PER_SECOND_SHORT = 100, ITEM_MOD_STRENGTH_SHORT = 40 } },
}

local ns = env.Load()
_G.UnitClass = function() return "Warrior", "WARRIOR" end
_G.CanDualWield = function() return true end
env.InstallItems(ITEMS, { [16] = "item:1" }, { [0] = { "item:2", "item:3" } }, 40)
ns.charDB.spec = "arms"
local Compare = ns.Compare

local judged = Compare:JudgeCarried("item:2")
suite.check("an off-hand sword with a little more damage is no upgrade over the two-hander",
    judged and judged.verdict == "downgrade", judged and (tostring(judged.verdict) .. " " .. tostring(judged.percent)))
-- Classic: Judge keeps no weights on its answer, so ask for them.
local weights = ns.Weights:ForPlayer()
local alone = Compare:OffHandScore("item:2", weights)
suite.check("it is weighed at what it deals in the off hand",
    judged and math.abs((judged.score - judged.against) - (alone - Compare:ScoreOf("item:1", weights))) < 0.001,
    judged and (tostring(judged.score) .. " against " .. tostring(judged.against)))

judged = Compare:JudgeCarried("item:3")
suite.check("one better even at half its damage is still an upgrade", judged and judged.verdict == "upgrade",
    judged and judged.verdict)

-- With the weak one on, the two-hander is the upgrade: the two never trade
-- places as upgrades of each other.
env.worn = { [17] = "item:2" }
env.bags = { [0] = { "item:1" } }
judged = Compare:JudgeCarried("item:1")
suite.check("the two-hander beats the off-hand sword worn alone", judged and judged.verdict == "upgrade",
    judged and judged.verdict)

suite.done()
