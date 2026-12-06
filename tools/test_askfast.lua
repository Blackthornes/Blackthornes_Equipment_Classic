-- Asking the server about thousands of items must not take ten minutes.
-- A player's report on 2.10.0: the Find Upgrades footer said "Still asking
-- the server about 2740 items." and took ten minutes to reach 1860. Two
-- things held it back: each batch of 40 waited two quiet seconds after its
-- last answer before the next was asked, and an item the server said it
-- does not have was asked again on every full scan, three scans in all.
-- This plays the server with a clock: every answer comes 0.3 seconds after
-- the ask, and most items are ones the server does not have.

local env = dofile(lfs_cwd .. "/tools/testenv.lua")
local suite = env.NewSuite("askfast")

local ns = env.Load()
local Finder = ns.Finder

-- A clock and timers that run at their time.
local clock = 1000
local timers = {}
local function At(delay, fn)
    timers[#timers + 1] = { due = clock + (tonumber(delay) or 0), fn = fn }
end
local realAfter = _G.C_Timer.After
_G.C_Timer.After = At
local realNow = Finder.Now
Finder.Now = function() return clock end

-- The server: answers each ask 0.3 seconds later. Items 1..GOOD exist, the
-- rest do not (success false).
local GOOD, TOTAL = 880, 2740
local have, requests = {}, 0
_G.C_Item = _G.C_Item or {}
local realRequest = _G.C_Item.RequestLoadItemDataByID
local realCached = _G.C_Item.IsItemDataCachedByID
_G.C_Item.IsItemDataCachedByID = function(id) return have[id] == true end
_G.C_Item.RequestLoadItemDataByID = function(id)
    requests = requests + 1
    At(0.3, function()
        local exists = id <= GOOD
        if exists then have[id] = true end
        Finder:OnItemAnswer(id, exists)
    end)
end
local realQuestWindow = Finder.QuestWindowOpen
Finder.QuestWindowOpen = function() return false end

local realWatchers, realKeep = Finder.answerWatchers, Finder.keepAsking
local done = false
Finder.answerWatchers = { function(_, finished) if finished then done = true end end }
Finder.keepAsking = function() return true end
Finder.asked, Finder.tries, Finder.pending, Finder.askedAt = {}, {}, {}, {}
Finder.followUp = false

-- What a scan leaves: the first 40 asked, the rest queued.
local queue = {}
for id = TOTAL, 41, -1 do queue[#queue + 1] = id end
Finder.queue = queue
for id = 1, 40 do Finder:Request(id) end
Finder:WaitForAnswers()

-- Run the timers in order of time, up to ten virtual minutes.
local start = clock
while not done and #timers > 0 and clock - start < 600 do
    table.sort(timers, function(a, b) return a.due < b.due end)
    local t = table.remove(timers, 1)
    if t.due > clock then clock = t.due end
    t.fn()
end
local took = clock - start

local answered = 0
for id = 1, GOOD do if have[id] then answered = answered + 1 end end
suite.check("every item the server has came in", answered == GOOD, answered)
suite.check("all asked within a minute", done and took < 60, ("%.1f s"):format(took))
print(("askfast: drained in %.1f s"):format(took))

-- An item the server says it does not have is never asked again, and a
-- new scan no longer counts it as waiting.
local stillWaiting = 0
for id = GOOD + 1, TOTAL do
    if not Finder:GaveUp(id) then stillWaiting = stillWaiting + 1 end
end
suite.check("an item the server lacks is let go at its first answer", stillWaiting == 0, stillWaiting)
suite.check("each item asked once", requests == TOTAL, requests)
suite.check("a lacking item is not asked again", Finder:Request(TOTAL) == false)

-- Kept for the next session too, in the tooltip facts.
local facts = ns.Items and ns.Items.Facts and ns.Items.Facts()
if facts then
    suite.check("kept in the save's item facts", type(facts.missing) == "table" and facts.missing[TOTAL] == true)
    Finder.tries = {}
    suite.check("so a new session does not ask about it", Finder:GaveUp(TOTAL) == true)
end

-- An answer that does not say (nil) is an answer, never a "lacks".
Finder.asked, Finder.tries, Finder.pending, Finder.askedAt = {}, {}, {}, {}
Finder:Request(99001)
Finder:OnItemAnswer(99001)
suite.check("an answer with no word on success gives nothing up", Finder:GaveUp(99001) == false)

_G.C_Timer.After = realAfter
Finder.Now = realNow
_G.C_Item.RequestLoadItemDataByID = realRequest
_G.C_Item.IsItemDataCachedByID = realCached
Finder.QuestWindowOpen = realQuestWindow
Finder.answerWatchers, Finder.keepAsking = realWatchers, realKeep
Finder.asked, Finder.tries, Finder.pending, Finder.askedAt, Finder.queue = {}, {}, {}, {}, nil

suite.done()
