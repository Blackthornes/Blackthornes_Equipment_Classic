-- Core/WhatsNewText.lua
-- Written by tools/make_whatsnew.py from NEWS.md. Never edit it by hand:
-- change NEWS.md and run the tool. UI/WhatsNew.lua shows it.

local _, ns = ...

ns.WHATS_NEW = {
    { version = "0.11.0", lines = {
        "The way there walks around zones too high for you.",
        "The way there leads a ghost back to its body.",
        "The arrow's close gem puts it away for good.",
    } },
    { version = "0.10.1", lines = {
        "Biggest Upgrade First puts your best upgrade at the top.",
        "Search Again looks for upgrades once more.",
        "Dungeon Loot marks gear you already own.",
    } },
    { version = "0.8.0", lines = {
        "Druids can judge gear as a Bear Tank.",
        "The upgrade banner can be dragged and remembers its place.",
    } },
}
