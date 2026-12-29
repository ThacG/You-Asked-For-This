-- Pure round rules. Only the server advances the clock and decides proximity.
local Contract = {}
Contract.catalog = {
    objective = {"Catch", "Rescue"},
    target = {"Chicken", "Duck"},
    location = {"Supermarket"},
    hazard = {"Microwave", "Quiet"},
    modifier = {"Normal", "Overtime"},
}

function Contract.roll(seed)
    local out = {}
    for _, key in ipairs({"target","hazard","modifier","objective","location"}) do
        local options = Contract.catalog[key]
        out[key] = options[seed % #options + 1]
        seed = math.floor(seed / #options)
    end
    return out
end

-- seconds: optional time limit. Without it, Overtime decides between 25 and 45.
function Contract.begin(spec, now, seconds)
    for key, options in pairs(Contract.catalog) do
        local valid = false
        for _, value in ipairs(options) do
            if spec[key] == value then valid = true end
        end
        assert(valid, "Unknown contract field " .. key)
    end
    return {spec=spec, deadline=now + (seconds or (spec.modifier=="Overtime" and 25 or 45)), phase="search"}
end

function Contract.step(round, now, event, nearby)
    if round.phase == "won" or round.phase == "lost" then return round.phase end
    if now >= round.deadline then
        round.phase = "lost"
    elseif nearby and event == "catch" and round.phase == "search" then
        round.phase = "returning"
    elseif nearby and event == "extract" and round.phase == "returning" then
        round.phase = "won"
    end
    return round.phase
end

-- Capsule runs. config is RunConfig, crew is {alive=, aboard=} as counted by the server.
Contract.twists = {"LowGravity","Talker"}

-- One job as shown on the contract board. Everything in it can be saved and sent.
function Contract.sheet(config, seed, depth, crew)
    local spec = Contract.roll(seed)
    local row = config.depth(depth)
    local overtime = spec.modifier == "Overtime"
    local twists = {}
    for i = 1, math.min(row.twists, #Contract.twists) do
        twists[i] = Contract.twists[(math.floor(seed / 7) + i) % #Contract.twists + 1]
    end
    local threats = (spec.hazard == "Microwave" and 1 or 0) + row.threats + (crew >= 3 and 1 or 0)
    return {
        seed = seed,
        depth = depth,
        spec = spec,
        seconds = math.floor(config.ContractTime * math.max(config.MinTime, row.time * (overtime and config.OvertimeTime or 1)) + 0.5),
        pay = math.floor(config.ContractPay * row.reward * (overtime and config.OvertimePay or 1) + 0.5),
        threats = threats,
        loot = config.LootBase + config.LootPerPlayer * crew + config.LootPerThreat * threats,
        twists = twists,
    }
end

function Contract.fair(config, sheet)
    return sheet.seconds >= config.FairTime * config.SoloTime[sheet.spec.location]
end

-- Deals up to count jobs that one player could finish in time. They differ in threats, time or twist, so the choice matters.
function Contract.deal(config, seed, depth, crew, count)
    local out, seen = {}, {}
    local pick = seed
    for _ = 1, 64 do
        pick = (pick * 1103515245 + 12345) % 1048576
        local sheet = Contract.sheet(config, math.floor(pick / 16), depth, crew) -- the lowest bits repeat too soon
        local key = table.concat({sheet.spec.hazard, sheet.spec.modifier, table.concat(sheet.twists, "+")}, "/")
        if not seen[key] and Contract.fair(config, sheet) then
            seen[key] = true
            table.insert(out, sheet)
            if #out == count then break end
        end
    end
    assert(#out > 0, "No fair contract at depth " .. depth)
    return out
end

-- Someone aboard pressed LEAVE. Only works once the job is done.
function Contract.leave(config, round, now, crew)
    if round.phase ~= "returning" or crew.aboard < 1 or crew.delivered == false then return false end
    local wait = crew.aboard >= crew.alive and config.LeaveTogether or config.LeaveTime
    round.leaveAt = math.min(round.leaveAt or math.huge, now + wait)
    return true
end

-- crew.delivered is false while the target is still outside. Coming home without it is a miss.
-- Ends the job when the doors shut. "won", "missed" (nothing to show for it) or "wiped" (nobody made it).
function Contract.watch(round, now, crew)
    if round.phase ~= "search" and round.phase ~= "returning" then return round.phase end
    if crew.alive == 0 then
        round.phase, round.why = "wiped", "Down"
        return round.phase
    end
    if crew.aboard == 0 then round.leaveAt = nil end
    if now >= math.min(round.deadline, round.leaveAt or math.huge) then
        round.forced = now >= round.deadline
        if crew.aboard == 0 then
            round.phase, round.why = "wiped", "LeftBehind"
        else
            round.phase = round.phase == "returning" and crew.delivered ~= false and "won" or "missed"
        end
    end
    return round.phase
end

return Contract
