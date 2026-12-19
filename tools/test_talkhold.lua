-- Quest rewards went missing at a hand-in (Forever, 2026-12-14): the quest
-- window showed the reward it gives outright but none of the rewards to
-- choose from, and Complete then failed. Talking to the giver again showed
-- them all. The game loads a reward it has not seen before from the server
-- as the window opens, on the same line as every other item read. Reading
-- the whole of an item the client lacks (GetItemInfo) asks the server for
-- it, and a scan reads thousands, so this addon's asks queued ahead of the
-- rewards. While a quest or gossip window is open, nothing is read that
-- would ask; items the client has are read as before.

local env = dofile(lfs_cwd .. "/tools/testenv.lua")
local suite = env.NewSuite("talkhold")

local ns = env.Load()
local Items, Finder = ns.Items, ns.Finder

-- The client: items 1 to 10 are loaded, the rest are known by kind only.
-- A full read of one it lacks sends an ask to the server, as the game does.
local asks = 0
local function Id(link) return tonumber(tostring(link):match("item:(%d+)") or link) end
local function Have(id) return id ~= nil and id <= 10 end
_G.C_Item = {
    GetItemInfoInstant = function(link)
        return Id(link), "Armor", "Leather", "INVTYPE_CHEST", "icon", 4, 2
    end,
    GetItemInfo = function(link)
        local id = Id(link)
        if not Have(id) then asks = asks + 1; return nil end
        return "Item", link, 2, 10, 1, "Armor", "Leather", 1, "INVTYPE_CHEST", "icon", 100, 4, 2
    end,
    GetItemStats = function(link)
        local id = Id(link)
        if not Have(id) then asks = asks + 1; return nil end
        return { ITEM_MOD_AGILITY_SHORT = 3 }
    end,
    IsItemDataCachedByID = function(id) return Have(id) end,
    RequestLoadItemDataByID = function() asks = asks + 1 end,
}

local function Frame(shown)
    local frame = { shown = shown }
    function frame:IsShown() return self.shown end
    return frame
end

local function ScanReads(from, to)
    for id = from, to do
        local link = ("item:%d"):format(id)
        Items:Info(link)
        Items:Stats(link)
    end
end

-- The hand-in window is open: a scan's reads must not reach the server.
_G.QuestFrame = Frame(true)
asks = 0
ScanReads(11, 510)
suite.check("no asks while the hand-in window is open", asks == 0, asks)
local info = Items:Info("item:600")
suite.check("an item it lacks still tells its kind", info and info.equipLoc == "INVTYPE_CHEST")
suite.check("but not its level yet", info and info.minLevel == nil)
local loaded = Items:Info("item:3")
suite.check("an item the client has is read in full", loaded and loaded.minLevel == 1)
suite.check("and its stats too", Items:Stats("item:3") ~= nil)
suite.check("the finder asks nothing", not Finder:Request(700))

-- A gossip window comes first at most givers.
_G.QuestFrame = Frame(false)
_G.GossipFrame = Frame(true)
asks = 0
ScanReads(11, 110)
suite.check("no asks while a gossip window is open", asks == 0, asks)
suite.check("the finder asks nothing there either", not Finder:Request(701))

-- Once the player walks away, reads work as before.
_G.GossipFrame.shown = false
asks = 0
ScanReads(11, 20)
suite.check("reads ask again once the window closes", asks > 0, asks)
_G.GossipFrame = nil
_G.QuestFrame = nil

-- A client that cannot say what it has: read as before.
_G.QuestFrame = Frame(true)
_G.C_Item.IsItemDataCachedByID = nil
asks = 0
Items:Info("item:900")
suite.check("without the cache call nothing changes", asks == 1, asks)
_G.QuestFrame = nil

suite.done()
