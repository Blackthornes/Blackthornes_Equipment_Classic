-- Enchant names on a client in another language.
--
-- Data/Enchants.lua names each enchant in English ("Defense +5"), and the
-- enchant hover on Find Upgrades showed that name in "Gives" and "Now" on a
-- German, French, Spanish, Russian or Chinese client (bug pass,
-- 2026-12-10). There an enchant is told by what it gives, in the player's
-- language.

local env = dofile(lfs_cwd .. "/tools/testenv.lua")
local suite = env.NewSuite("enchant names")

local ns = env.Load("deDE")
local E = ns.Enchants
local data = ns.EnchantData

-- An enchant the data names that gives no stat the addon reads.
local nameOnly
for enchantID, effect in pairs(data.EFFECTS) do
    if effect.n and not effect.s and not effect.dmg then nameOnly = enchantID break end
end

local deflection = E:EnchantName(925)
suite.check("a German client gets no English enchant name", not deflection:find("Defense", 1, true), deflection)
suite.check("but reads what it gives, in German", deflection:match("^%+%d+ ") ~= nil and deflection:find(ns.L["Defense"], 1, true) ~= nil, deflection)
suite.check("a percent stat says so", E:EnchantName(2523) == "+3% " .. ns.L["Hit"], E:EnchantName(2523))
_G.HEALTH = "Gesundheit"
local health
for enchantID, effect in pairs(data.EFFECTS) do
    if effect.s and effect.s.health then health = E:EnchantName(enchantID) break end
end
suite.check("health takes the game's own word", health and health:find("Gesundheit", 1, true) ~= nil, health)
local gives = E:Gives(13646)
suite.check("Gives on the hover is in German too", gives and not gives:find("Defense", 1, true), gives)

local plain = nameOnly and E:EnchantName(nameOnly)
suite.check("one known only by its English name is just an enchant",
    plain and plain ~= data.EFFECTS[nameOnly].n and plain == ns.L["an enchant"], plain)

-- An English client keeps the data's names, and one the data leaves
-- unnamed reads as words, never as the addon's own stat keys.
local en = env.Load()
suite.check("an English client keeps the name", en.Enchants:EnchantName(925) == "Defense +5",
    en.Enchants:EnchantName(925))
suite.check("an unnamed one reads as words", en.Enchants:EnchantName(15) == "+1 Stamina, +8 Armor",
    en.Enchants:EnchantName(15))

suite.done()
