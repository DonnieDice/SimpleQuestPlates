-- Lua 5.1 regression: secret tooltip player/completion fields in restricted combat contexts.
-- Usage: lua5.1 tests/tooltip_secret_fields_test.lua (run from the repo root)

local SECRET = {}
issecretvalue = function(value) return rawequal(value, SECRET) end

UnitExists = function() return true end
UnitGUID = function() return nil end
UnitName = function(unit)
    if unit == "player" then return "Tester" end
    return "Defias Pillager"
end
GetTimePreciseSec = function() return 100 end

Enum = { TooltipDataLineType = { QuestTitle = 1, QuestPlayer = 2, QuestObjective = 3 } }
local lines = {}
C_TooltipInfo = { GetUnit = function() return { lines = lines } end }

local SQP = { db = { global = {} } }
local chunk = assert(loadfile("data/quest.lua"))
chunk("SimpleQuestPlates", SQP)
SQP.ActiveWorldQuests = {}
SQP.Compat = {
    GetNumQuestLogEntries = function() return 0 end,
    GetQuestObjectives = function() return {} end,
    IsQuestRelatedUnit = function() return true end,
}
SQP.PrintMessage = function() end

local failed = 0
local function check(name, condition, detail)
    if not condition then
        failed = failed + 1
        print("FAIL " .. name .. ": " .. tostring(detail))
    end
end

local function run(playerText, completed, objectiveText)
    lines = {
        { type = 1, leftText = "Deviate Hides" },
        { type = 2, leftText = playerText },
        { type = 3, leftText = objectiveText or "Defias Pillager slain: 3/10", completed = completed },
    }
    local ok, glob, _, kills = pcall(SQP.GetQuestProgress, SQP, "target")
    check("tooltip scan does not error", ok, tostring(glob))
    return glob, kills
end

local glob, kills = run("Tester", false)
check("accessible own objective remains", glob == "Defias Pillager slain: 3/10" and kills == 7, tostring(glob))

glob = run("OtherPlayer", false)
check("accessible other-player objective is filtered", glob == nil, tostring(glob))

glob = run(SECRET, false)
check("secret player name is unknown, not another player", glob == "Defias Pillager slain: 3/10", tostring(glob))

glob, kills = run("Tester", SECRET)
check("secret completion is unknown, not completed", glob == "Defias Pillager slain: 3/10" and kills == 7, tostring(glob))

glob = run("OtherPlayer", SECRET)
check("secret completion preserves other-player filtering", glob == nil, tostring(glob))

glob = run("Tester", true)
check("accessible completed objective is filtered", glob == nil, tostring(glob))

glob = run("Tester", false, SECRET)
check("secret objective text is ignored", glob == nil, tostring(glob))

if failed > 0 then os.exit(1) end
print("tooltip_secret_fields_test: ok")
