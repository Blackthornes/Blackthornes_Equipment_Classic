-- Core/WhatsNewText.lua
-- Written by tools/make_whatsnew.py from NEWS.md. Never edit it by hand:
-- change NEWS.md and run the tool. UI/WhatsNew.lua shows it.

local _, ns = ...

ns.WHATS_NEW = {
    { version = "0.10.0", lines = {
        "Biggest Upgrade First puts your best upgrade at the top.",
        "Search Again looks for upgrades once more.",
        "Dungeon Loot marks gear you already own.",
    } },
    { version = "0.8.0", lines = {
        "Druids can judge gear as a Bear Tank.",
        "The upgrade banner can be dragged and remembers its place.",
    } },
    { version = "0.7.0", lines = {
        "Item icons now have a ring and a name colour that match their quality.",
        "Stack counts show on the corner of item icons.",
        "Items show a small mark and colour for what to do with them.",
    } },
}
