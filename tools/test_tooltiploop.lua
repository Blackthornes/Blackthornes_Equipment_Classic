-- Hovering gear on the character sheet (a player's report, 2026-11-28):
-- the tooltip kept refreshing and the game slowed, and the Tooltips page
-- set to Off did not take Equipment's lines off.
--
-- The game is played here the way Forever plays it. While the pointer
-- rests on a slot the game draws its tooltip again five times a second:
-- it clears the tooltip, writes its own lines, says GET_ITEM_INFO_RECEIVED
-- for the item shown (Forever does each time a tooltip reads gear it
-- knows) and calls the tooltip post-call. Between draws the tooltip's
-- OnUpdate runs every frame.

local env = dofile(lfs_cwd .. "/tools/testenv.lua")
local suite = env.NewSuite("tooltiploop")

local ARMOR, LEATHER = 4, 2
local function Piece(loc, n)
    return { loc = loc, class = ARMOR, subclass = LEATHER, stats = { ITEM_MOD_AGILITY_SHORT = n }, bind = 0 }
end
local ITEMS = {
    ["item:900"] = Piece("INVTYPE_CHEST", 10),     -- worn
    ["item:901"] = Piece("INVTYPE_CHEST", 14),     -- in the bags
    ["item:1101"] = Piece("INVTYPE_CHEST", 12),    -- at a vendor
}

local postCalls = {}
local function postCall(...) for _, fn in ipairs(postCalls) do fn(...) end end
local ns = env.Load()
_G.UnitClass = function() return "Hunter", "HUNTER", 3 end
_G.UnitFactionGroup = function() return "Alliance", "Alliance" end
_G.UnitRace = function() return "Human", "Human", 1 end
env.InstallItems(ITEMS, { [5] = "item:900" }, { [0] = { "item:901" } }, 20)
_G.Enum = { TooltipDataType = { Item = 0 } }
_G.TooltipDataProcessor = { AddTooltipPostCall = function(_, fn) postCalls[#postCalls + 1] = fn end }
local clock = 100
_G.GetTime = function() return clock end

local S = ns.Sources
ns.Crafts.ITEMS = {}
ns.RollData.ITEMS = {}
S.ZONES = { [12] = "Elwynn Forest" }
S.NPCS = { [1] = { "Corina Steele", 12, 41.5, 65.9, "A" } }
S.QUESTS, S.DUNGEONS, S.BOSSES, S.FOREVER = {}, {}, {}, {}
S.ITEMS = { [1101] = { 15, 15, 0, 0, 100, v = { 1, 0 } } }

local sheet = env.Stub({})
sheet.IsVisible = function() return true end
_G.CharacterFrame = sheet
local chest = env.Stub({ GetID = function() return 5 end })
_G.CharacterChestSlot = chest

for _, module in ipairs(ns.moduleOrder) do
    if module.OnEnable then module:OnEnable() end
end
ns.db.whyTooltip = false

local tip = _G.GameTooltip
tip._shown = true
tip.GetOwner = function() return chest end
local shows = 0
tip.Show = function(self) shows = shows + 1 self._shown = true end

local judges, scans = 0, 0
local Compare, Finder = ns.Compare, ns.Finder
local realJudge, realCarried, realBuild = Compare.Judge, Compare.JudgeCarried, Finder.Build
Compare.Judge = function(...) judges = judges + 1 return realJudge(...) end
Compare.JudgeCarried = function(...) judges = judges + 1 return realCarried(...) end
Finder.Build = function(...) scans = scans + 1 return realBuild(...) end
local workOuts = 0
local realWork = ns.Tooltip.WorkOutLines
ns.Tooltip.WorkOutLines = function(...) workOuts = workOuts + 1 return realWork(...) end
local slotWrites = 0
local realAdd = ns.SlotUpgrades.AddLines
ns.SlotUpgrades.AddLines = function(...) slotWrites = slotWrites + 1 return realAdd(...) end

local function Fire(event, ...) ns.eventFrame:GetScript("OnEvent")(ns.eventFrame, event, ...) end

--- The game draws the worn chest's tooltip.
local function Draw()
    if tip._scripts.OnTooltipCleared then tip._scripts.OnTooltipCleared(tip) end
    tip._lines = { "Worn Chest", "Leather", "+10 Agility" }
    Fire("GET_ITEM_INFO_RECEIVED", 900, true)
    postCall(tip, { id = 900, hyperlink = "item:900" })
end
local function Frame()
    local onUpdate = tip._scripts.OnUpdate
    if onUpdate then onUpdate(tip, 0.016) end
end
local function Has(text)
    for _, line in ipairs(tip._lines) do
        if type(line) == "string" and line:find(text, 1, true) then return true end
    end
    return false
end

-- The pointer goes onto the slot.
Draw()
chest:GetScript("OnEnter")(chest)
suite.check("the slot's upgrades go on its tooltip", Has("Upgrades on offer"))

judges, scans, workOuts, slotWrites, shows = 0, 0, 0, 0, 0
-- Two seconds resting on it: ten draws, twelve frames between each.
local late = 0
for _ = 1, 10 do
    Draw()
    -- Before any frame passes: the list is back on with the draw itself.
    if not Has("Upgrades on offer") then late = late + 1 end
    for _ = 1, 12 do Frame() end
    clock = clock + 0.2
end
suite.check("resting on a slot judges its gear once a second at most", judges <= 3, judges)
suite.check("and starts no scan", scans == 0, scans)
suite.check("the upgrades go back on with each draw, not a frame later", late == 0, late)
suite.check("once a draw", slotWrites == 10, slotWrites)
-- Classic has no tooltip block: the enchant line sits right under the
-- item's own lines, above the list, once.
suite.check("the enchant line sits above the list, once",
    tip._lines[4] and tip._lines[4]:find("Best enchant", 1, true) and #tip._lines == 8, #tip._lines)

-- The Tooltips page, every line Off.
for _, key in ipairs({ "tooltipLine", "whyTooltip", "suffixLine", "altTooltipLine", "enchantTooltip", "dropsTooltip" }) do
    ns.db[key] = false
end
ns.Tooltip.ForgetLines()
Draw()
chest:GetScript("OnEnter")(chest)
for _ = 1, 3 do Frame() end
suite.check("with every Tooltips line Off, the slot's tooltip gets nothing from Equipment",
    #tip._lines == 3, #tip._lines)

-- Tooltip Line back on: the list is back, and Character Sheet: still
-- takes it off by itself.
ns.db.tooltipLine = true
Draw()
chest:GetScript("OnEnter")(chest)
suite.check("Tooltip Line on brings the list back", Has("Upgrades on offer"))
ns.db.slotUpgrades = false
Draw()
chest:GetScript("OnEnter")(chest)
for _ = 1, 3 do Frame() end
suite.check("Character Sheet unticked still takes it off", not Has("Upgrades on offer"))

suite.done()
