-- Put It On with gear that binds when worn (a player's report, 2026-12-17):
-- the game's "this will bind to you" box showed, then closed as soon as the
-- mouse passed over an NPC.
--
-- The game closes that box whenever the cursor changes shape while the
-- cursor holds no item (its CURSOR_CHANGED handler). EquipItemByName puts
-- nothing on the cursor, so a hover over a banker closed the box. A drag
-- from the bags holds the item on the cursor and the box stays. Put It On
-- and Put on upgrades now pick the piece up and equip it from the cursor,
-- the way a drag does.

local env = dofile(lfs_cwd .. "/tools/testenv.lua")
local suite = env.NewSuite("wearbindbox")

local function Chest(agility, bind)
    return { loc = "INVTYPE_CHEST", class = 4, subclass = 2, bind = bind,
        stats = { ITEM_MOD_AGILITY_SHORT = agility } }
end

local ITEMS = {
    ["item:1"] = Chest(10, 0),   -- worn
    ["item:3"] = Chest(30, 2),   -- binds when worn, not bound yet
}

local ns = env.Load()
_G.UnitClass = function() return "HUNTER", "HUNTER" end
env.InstallItems(ITEMS, { [5] = "item:1" }, { [0] = { [1] = "item:3" } })

-- The game, as far as this needs: the bind box, the cursor and its rule.
local cursor, boxShown, byName = nil, false, 0
_G.CursorHasItem = function() return cursor ~= nil end
_G.ClearCursor = function() cursor = nil end
_G.C_Container.PickupContainerItem = function(bag, slot)
    cursor = env.bags[bag] and env.bags[bag][slot] or nil
end
local function AskToBind(link)
    if ITEMS[link] and ITEMS[link].bind == 2 then boxShown = true end
end
_G.EquipCursorItem = function(slot)
    if cursor then AskToBind(cursor) end   -- the piece stays held until the box is answered
end
_G.AutoEquipCursorItem = function()
    if cursor then AskToBind(cursor) end
end
_G.C_Item.EquipItemByName = function(link)
    byName = byName + 1
    AskToBind(link)                        -- nothing is held on the cursor
end
-- The game's own CURSOR_CHANGED handler.
local function MouseOverBanker()
    if not CursorHasItem() then boxShown = false end
end

_G.InCombatLockdown = function() return false end

local ok = ns.Wear:PutOn("item:3")
suite.check("Put It On asks the game to put it on", ok == true)
suite.check("the bind box shows", boxShown)
suite.check("the piece is held on the cursor, like a drag", cursor == "item:3")
suite.check("not put on by name", byName == 0)
MouseOverBanker()
suite.check("a hover over an NPC leaves the bind box open", boxShown)

-- Something already on the cursor: it is not dropped or swapped; the old
-- way is used.
boxShown, cursor, byName = false, "item:99", 0
ns.Wear:PutOn("item:3")
suite.check("an item already held stays held", cursor == "item:99")
suite.check("and the old way is used", byName == 1)

-- A game with no cursor equip falls back to EquipItemByName.
boxShown, cursor, byName = false, nil, 0
local saved, savedAuto = _G.EquipCursorItem, _G.AutoEquipCursorItem
_G.EquipCursorItem, _G.AutoEquipCursorItem = nil, nil
ns.Wear.Equip("item:3", 5)
suite.check("without EquipCursorItem it goes on by name", byName == 1)
_G.EquipCursorItem, _G.AutoEquipCursorItem = saved, savedAuto

suite.done()
