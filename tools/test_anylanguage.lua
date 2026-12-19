-- English words reach only English players (Forever's bug pass, 2026-12-14).
--
-- The same kind of bug came back four times: roll names in English on every
-- client (2026-12-07), enchant names in English (2026-12-10), and now
-- weapon skill names in English inside German lines, and school spell
-- damage read off tooltips by an English sentence only, so it counted for
-- nothing on other clients. This guard reads the code the TOC loads:
-- 1. A pattern of English words matched against what the client says
--    (a tooltip line) must be listed here with how other languages read it.
-- 2. The data's English weapon skill names (`skill.name`, `result.skill`,
--    `result.ignoredSkill`) never go into player words without
--    WeaponSkills.Shown or Compare.SkillShown on the same line.
-- tools/test_skillnameslang.lua and tools/test_schoolslang.lua act both out.

local env = dofile(lfs_cwd .. "/tools/testenv.lua")
local suite = env.NewSuite("anylanguage")

-- Patterns of English words read off the client, and how other languages
-- are read.
local ENGLISH_PATTERNS = {
    { "Data/Items.lua", "damage done by", "Items.SCHOOL_WORDS reads the other five" },
    -- Not a pattern: a probe line's label on the same line as a :match.
    { "Probe/Probe.lua", "rolled gear in bags", "the probe stays in English" },
}

local CALLS = { ":match%(", ":find%(", ":gmatch%(", ":gsub%(", "string%.match%(", "string%.find%(" }
local PLAYER_WORDS = { "L%.Format%(", "ns%.Print%(", "L%[" }
local ENGLISH_NAMES = { "skill%.name", "result%.skill", "result%.ignoredSkill", "%.ignoredSkill" }
local HELPERS = { "Shown%(", "SkillShown%(" }

local function AnyOf(text, patterns)
    for _, pattern in ipairs(patterns) do
        if text:find(pattern) then return true end
    end
    return false
end

local patterns, names, read = {}, {}, 0
for _, path in ipairs(env.TocFiles()) do
    local file = io.open(lfs_cwd .. "/" .. path, "r")
    if file then
        read = read + 1
        local number = 0
        for line in file:lines() do
            number = number + 1
            local code = line:gsub("%-%-.*$", "")
            -- 1. A string of three English words or more given as a pattern.
            -- Player words (L.Format("...") and L["..."]) are not patterns.
            local bare = code:gsub('L%.Format%(%s*"[^"]*"', ""):gsub('L%[%s*"[^"]*"%s*%]', "")
            if AnyOf(bare, CALLS) then
                for literal in bare:gmatch('"([^"]*)"') do
                    if literal:match("%a%a+ %a%a+ %a%a+") then
                        local listed = false
                        for _, reviewed in ipairs(ENGLISH_PATTERNS) do
                            if path == reviewed[1] and literal:find(reviewed[2], 1, true) then listed = true end
                        end
                        if not listed then patterns[#patterns + 1] = ("%s:%d"):format(path, number) end
                    end
                end
            end
            -- 2. An English weapon skill name put in player words as it is.
            if AnyOf(code, PLAYER_WORDS) and AnyOf(code, ENGLISH_NAMES) and not AnyOf(code, HELPERS) then
                names[#names + 1] = ("%s:%d"):format(path, number)
            end
        end
        file:close()
    end
end

suite.check("the code was read", read > 100, read)
suite.check("no new English pattern is matched against the client's words", #patterns == 0,
    table.concat(patterns, ", "))
suite.check("no English weapon skill name goes into player words as it is", #names == 0,
    table.concat(names, ", "))

suite.done()
