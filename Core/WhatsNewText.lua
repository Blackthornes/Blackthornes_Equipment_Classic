-- Core/WhatsNewText.lua
-- Written by tools/make_whatsnew.py from NEWS.md. Never edit it by hand:
-- change NEWS.md and run the tool. UI/WhatsNew.lua shows it.

local _, ns = ...

ns.WHATS_NEW = {
    { version = "0.15.0", lines = {
        "Count My Enchants weighs the enchants on your gear when it looks for upgrades.",
    } },
    { version = "0.13.0", lines = {
        "A key opens or closes the Equipment window.",
    } },
    { version = "0.12.0", lines = {
        "Class training lines can be skipped.",
        "Take Me There points the way to a trainer.",
        "Hit Cap picks Same Level or Raid Bosses.",
        "Enchant names show in your language.",
    } },
}
