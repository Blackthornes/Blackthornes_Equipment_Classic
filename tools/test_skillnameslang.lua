-- Weapon skill names in the player's language (Forever's bug pass, 2026-12-14).
--
-- An upgrade that waits on a weapon skill named it in English inside a
-- German or Russian line ("sobald du Two-Handed Swords lernst"), in the
-- tooltip, chat, the banner and the Ignore line, while the Training tab
-- used the game's own name. The English name stays the key underneath.

local env = dofile(lfs_cwd .. "/tools/testenv.lua")
local suite = env.NewSuite("skillnameslang")

local function Weapon(subclass, strength)
    return { loc = "INVTYPE_2HWEAPON", class = 2, subclass = subclass, stats = { ITEM_MOD_STRENGTH_SHORT = strength } }
end
local ITEMS = { ["item:1"] = Weapon(1, 10), ["item:3"] = Weapon(8, 30) }
-- The game's own names for the skills' spells.
local NAMES = {
    deDE = { [227] = "Stäbe", [202] = "Zweihandschwerter" },
    ruRU = { [227] = "Посохи", [202] = "Двуручные мечи" },
}

for _, locale in ipairs({ "deDE", "ruRU" }) do
    local ns = env.Load(locale)
    _G.UnitClass = function() return "Krieger", "WARRIOR" end
    _G.UnitFactionGroup = function() return "Horde" end
    local known = { [196] = true, [197] = true }   -- axes only
    _G.IsPlayerSpell = function(id) return known[id] == true end
    _G.C_Spell = { GetSpellName = function(id) return NAMES[locale][id] end }
    env.InstallItems(ITEMS, { [16] = "item:1" }, { [0] = { [1] = "item:3" } })
    for _, module in ipairs(ns.moduleOrder) do if module.OnEnable then pcall(module.OnEnable, module) end end
    local own = NAMES[locale][202]
    local function Says(label, text)
        text = tostring(text)
        suite.check(locale .. ": " .. label .. " names the skill in the player's words",
            text:find(own, 1, true) ~= nil and not text:find("Two-Handed Swords", 1, true), text)
    end

    local result = ns.Compare:JudgeCarried("item:3")
    suite.check(locale .. ": the key stays the data's name", result and result.skill == "Two-Handed Swords",
        tostring(result and result.skill))
    Says("the tooltip line", (ns.Compare:Describe(result)))

    env.chat = {}
    ns.UpgradeChat:Untrained("item:3", result)
    Says("the chat line", env.ChatText())

    env.chat = {}
    ns.WeaponSkills:Ignore(8)
    Says("the Ignore line", env.ChatText())
    -- Ignored until trained: the tooltip's line names it too.
    ns.Weights:Changed()
    local ignored = ns.Compare:JudgeCarried("item:3")
    suite.check(locale .. ": an ignored type is judged ignored", ignored and ignored.ignoredSkill == "Two-Handed Swords",
        tostring(ignored and ignored.ignoredSkill))
    Says("the ignored tooltip line", (ns.Compare:Describe(ignored)))
    ns.WeaponSkills:ShowAll(true)

    Says("the weapon master line", (ns.WeaponSkills:Describe("item:3")))
end

suite.done()
