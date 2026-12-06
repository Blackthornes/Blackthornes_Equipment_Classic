-- A rogue holding a fish in the off hand (a Discord report, 2026-11-29).
-- A level 11 rogue wore Rusty Hatchet (a one-hand axe) and held 12 Pound
-- Mud Snapper (a "Held In Off-hand" fish, no stats). Simple Dagger in the
-- bags got no arrow: the tooltip said "Worse, -13%" against the axe and
-- never tried the off hand, since only a weapon or an empty hand there
-- was weighed.
--
-- What must hold:
--   1. For a class that can dual wield, a held item in the off hand is
--      weighed against a one-hander too, and the weaker hand is the one
--      it goes in.
--   2. The weapon there deals half its damage, so a held item with good
--      stats can still win.
--   3. A class that can't dual wield (or isn't old enough) is unchanged.
--   4. A shield in the off hand still keeps a one-hander out of it.

local env = dofile(lfs_cwd .. "/tools/testenv.lua")
local suite = env.NewSuite("heldoffhand")

local ARMOR, WEAPON = 4, 2
local AXE1H, DAGGER, SHIELD = 0, 15, 6
local function Melee(agility, dps)
    return { ITEM_MOD_AGILITY_SHORT = agility, ITEM_MOD_DAMAGE_PER_SECOND_SHORT = dps }
end

local ITEMS = {
    ["item:1"] = { loc = "INVTYPE_WEAPON", class = WEAPON, subclass = AXE1H, stats = Melee(0, 2.9) },  -- Rusty Hatchet
    ["item:2"] = { loc = "INVTYPE_HOLDABLE", class = 15, subclass = 0, stats = {} },                  -- the fish
    ["item:3"] = { loc = "INVTYPE_WEAPON", class = WEAPON, subclass = DAGGER, stats = Melee(0, 2.5) }, -- Simple Dagger
    ["item:4"] = { loc = "INVTYPE_HOLDABLE", class = ARMOR, subclass = 0, stats = { ITEM_MOD_AGILITY_SHORT = 40 } },
    ["item:5"] = { loc = "INVTYPE_SHIELD", class = ARMOR, subclass = SHIELD, stats = {} },
}

local ns = env.Load()
local class = "ROGUE"
_G.UnitClass = function() return class, class end
env.InstallItems(ITEMS, { [16] = "item:1", [17] = "item:2" }, { [0] = { [1] = "item:3" } }, 11)
_G.CanDualWield = nil
env.InstallHooks()

local Compare = ns.Compare
local function Judge()
    Compare:ForgetScores()
    return Compare:JudgeCarried("item:3")
end

local result = Judge()
suite.check("a rogue holding a fish: the dagger is an upgrade",
    result and result.verdict == "upgrade")
suite.check("it goes in the off hand, in place of the fish", result and result.slot == 17)
suite.check("the bag arrow counts it", Compare.WearableUpgrade(result) == true)
suite.check("the best in the bags for the off hand is the dagger",
    (Compare:BestInBags()[17] or {}).link == "item:3")
suite.check("judged for the main hand alone it is still worse",
    Compare:Judge("item:3", 16).verdict == "downgrade")

-- A held item with good stats beats a dagger dealing half its damage.
env.worn = { [16] = "item:1", [17] = "item:4" }
result = Judge()
suite.check("a held item with good stats keeps its place",
    result and not (result.verdict == "upgrade" and result.slot == 17))

-- A shield still keeps the one-hander out of the off hand.
env.worn = { [16] = "item:1", [17] = "item:5" }
result = Judge()
suite.check("a shield in the off hand: judged for the main hand only",
    result and result.slot == 16 and result.verdict == "downgrade")

-- Hunters and warriors learn it at 20: at 11 the fish is not up against
-- the dagger.
class = "HUNTER"
env.worn = { [16] = "item:1", [17] = "item:2" }
result = Judge()
suite.check("a hunter at 11: judged for the main hand only", result and result.slot == 16)

class = "WARRIOR"
result = Judge()
suite.check("a warrior at 11: judged for the main hand only", result and result.slot == 16)

suite.done()
