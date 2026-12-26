-- The upgrade banner and the chat line each have their own switch. With
-- Upgrades in Chat off and Upgrade Banner on, no banner showed at all: the
-- bags were not even looked at.

local env = dofile(lfs_cwd .. "/tools/testenv.lua")
local suite = env.NewSuite("upgradebanneralone")

local function Chest(agility)
    return { loc = "INVTYPE_CHEST", class = 4, subclass = 2, bind = 0, stats = { ITEM_MOD_AGILITY_SHORT = agility } }
end
local ITEMS = { ["item:1"] = Chest(10) }
for n = 2, 9 do ITEMS["item:" .. n] = Chest(10 * n) end
ITEMS["item:20"] = { loc = "INVTYPE_2HWEAPON", class = 2, subclass = 10, bind = 0,
    stats = { ITEM_MOD_AGILITY_SHORT = 200 } }

local ns = env.Load()
_G.UnitClass = function() return "HUNTER", "HUNTER" end
env.InstallItems(ITEMS, { [5] = "item:1" }, { [0] = { [1] = "item:500" } })

local UpgradeChat, Toast = ns.UpgradeChat, ns.Toast
UpgradeChat:OnEnable()
UpgradeChat:PLAYER_ENTERING_WORLD()
UpgradeChat.settling = false
UpgradeChat:Scan()

--- Loot one item with the switches set. Gives back whether its banner
--- showed and how many chat lines came.
local slot = 1
local function Loot(link, chat, banner)
    if Toast.frame then
        Toast.queue = {}
        Toast:Dismiss()
    end
    ns.db.upgradeChat, ns.db.upgradeToast = chat, banner
    local before = #env.chat
    slot = slot + 1
    env.bags[0][slot] = link
    UpgradeChat:Scan()
    local shown = Toast.frame ~= nil and Toast.frame:IsShown() and Toast.link == link
    return shown, #env.chat - before
end

local shown, lines = Loot("item:2", true, true)
suite.check("both on: the banner shows", shown)
suite.check("and one line in chat", lines == 1, env.ChatText())

shown, lines = Loot("item:3", false, true)
suite.check("chat off: the banner still shows", shown)
suite.check("with no line in chat", lines == 0, env.ChatText())

shown, lines = Loot("item:4", true, false)
suite.check("banner off: no banner", not shown)
suite.check("and one line in chat", lines == 1, env.ChatText())

shown, lines = Loot("item:5", false, false)
suite.check("both off: no banner", not shown)
suite.check("and no line in chat", lines == 0, env.ChatText())

-- What landed while both were off is not caught up on.
ns.db.upgradeToast = true
UpgradeChat:Scan()
suite.check("switching the banner on brings no old news", not Toast.frame:IsShown())

-- Put On Upgrades is on, but the piece is held back for a click.
ns.db.autoEquip = true
local HoldBack = ns.Wear.HoldBack
ns.Wear.HoldBack = function() return "it would bind to you" end
shown, lines = Loot("item:6", false, true)
suite.check("a piece held back for a click: the banner shows", shown)
suite.check("with no line in chat", lines == 0, env.ChatText())
ns.Wear.HoldBack = HoldBack
ns.db.autoEquip = false

-- A weapon whose skill is not trained yet, then learned.
local trained = false
ns.WeaponSkills.Untrained = function(_, link)
    if link == "item:20" and not trained then return "Staves", 10 end
end
shown, lines = Loot("item:20", false, true)
suite.check("an untrained weapon: the banner shows", shown)
suite.check("with no line in chat", lines == 0, env.ChatText())
Toast:Dismiss()
trained = true
local before = #env.chat
UpgradeChat:Recheck()
suite.check("its skill learned: the banner shows", Toast.frame:IsShown() and Toast.link == "item:20")
suite.check("still with no line in chat", #env.chat == before, env.ChatText())

suite.done()
