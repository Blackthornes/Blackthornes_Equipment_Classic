-- School spell damage on clients in other languages (Forever's bug pass, 2026-12-14).
--
-- Only an English pattern read the Equip: line, so on a German, French,
-- Spanish, Russian or Chinese client the Azure Silk Pants' +10 Frost damage
-- counted for nothing and the Colorful Kilt was a big upgrade for a Frost
-- mage again: the case tools/test_schools.lua guards in English.

local env = dofile(lfs_cwd .. "/tools/testenv.lua")
local suite = env.NewSuite("schoolslang")

local ARMOR, CLOTH, LEGS = 4, 1, 7
local PANTS, KILT = "item:7062", "item:10055"
local ITEMS = {
    [PANTS] = { loc = "INVTYPE_LEGS", class = ARMOR, subclass = CLOTH, minLevel = 18,
        stats = { ITEM_MOD_INTELLECT_SHORT = 6, RESISTANCE0_NAME = 36 } },
    [KILT] = { loc = "INVTYPE_LEGS", class = ARMOR, subclass = CLOTH, minLevel = 14,
        stats = { ITEM_MOD_SPIRIT_SHORT = 5, ITEM_MOD_SPELL_POWER_SHORT = 5, RESISTANCE0_NAME = 29 } },
}

-- Each client's Equip: word and its school damage line for +10 Frost.
local CLIENTS = {
    enUS = { "Equip:", "Equip: Increases damage done by Frost spells and effects by up to 10." },
    deDE = { "Anlegen:", "Anlegen: Erhöht durch Frostzauber und Frosteffekte zugefügten Schaden um bis zu 10." },
    frFR = { "Équipé :", "Équipé : Augmente les dégâts infligés par les sorts et effets de Givre de 10 au maximum." },
    esES = { "Equipar:", "Equipar: Aumenta el daño causado por los hechizos y efectos de Escarcha hasta 10 como máximo." },
    ruRU = { "Если на персонаже:",
        "Если на персонаже: Увеличивает урон, наносимый заклинаниями и эффектами льда, на величину до 10 ед." },
    zhCN = { "装备：", "装备：提高冰霜法术和效果所造成的伤害，最多10点。" },
}

local function Run(locale)
    local ns = env.Load(locale ~= "enUS" and locale or nil)
    _G.UnitClass = function() return "Mage", "MAGE", 8 end
    _G.ITEM_SPELL_TRIGGER_ONEQUIP = CLIENTS[locale][1]
    env.InstallItems(ITEMS, { [LEGS] = PANTS }, {}, 25)
    _G.C_TooltipInfo = {
        GetHyperlink = function(link)
            local texts = link == PANTS and { "Azure Silk Pants", "36 Armor", "+6 Intellect", CLIENTS[locale][2] }
                or link == KILT and { "Colorful Kilt", "29 Armor", "+5 Spirit" }
                or { "Retrieving item information" }
            local lines = {}
            for _, text in ipairs(texts) do lines[#lines + 1] = { leftText = text } end
            return { lines = lines }
        end,
    }
    ns.charDB.spec = "frost"
    ns.Weights:Changed()
    return ns
end

for _, locale in ipairs({ "enUS", "deDE", "frFR", "esES", "ruRU", "zhCN" }) do
    local ns = Run(locale)
    local damage = ns.Items:SchoolDamage(PANTS)
    suite.check(locale .. ": the pants' Frost damage is read", damage and damage.frostDamage == 10,
        tostring(damage and damage.frostDamage))
    local result = ns.Compare:Judge(KILT)
    suite.check(locale .. ": the kilt is no upgrade for a Frost mage", result and result.verdict == "downgrade",
        tostring(result and result.verdict))
end

-- Lines that only look like it are left alone, in every language: healing
-- with damage, a chance on hit, a percent, two schools.
local ns = Run("deDE")
local Line = ns.Items.SchoolLine
local function None(text, why)
    local stat = Line(text)
    suite.check("deDE: not a school line: " .. why, stat == nil, tostring(stat))
end
None("Anlegen: Erhöht durch sämtliche Zauber und magische Effekte zugefügten Schaden und verursachte Heilung um bis zu 12.",
    "damage and healing")
None("Trefferchance: Trifft das Ziel mit einem Frostblitz, der 30 Frostschaden verursacht.", "a chance on hit")
None("Anlegen: Erhöht die Chance, mit Frostzaubern einen kritischen Schaden zu erzielen, um 1%.", "a percent")
None("Anlegen: Erhöht durch Feuerzauber und Frostzauber zugefügten Schaden um bis zu 10.", "two schools")
local stat, amount = Line("Anlegen: Erhöht durch Schattenzauber und Schatteneffekte zugefügten Schaden um bis zu 23.")
suite.check("deDE: Shadow is read as Shadow", stat == "shadowDamage" and amount == 23, tostring(stat))

suite.done()
