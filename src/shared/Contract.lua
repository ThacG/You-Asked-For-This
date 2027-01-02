-- Pure round rules. Only the server advances the clock and decides proximity.
local Contract = {}
Contract.catalog = {
    objective = {"Catch", "Rescue"},
    target = {"Chicken", "Duck"},
    location = {"Supermarket"},
    hazard = {"Microwave", "Quiet"},
    modifier = {"Normal", "Overtime"},
}
-- Only capsule runs go here, because the dice below would send the first prototype there too.
Contract.places = {"Supermarket", "Backrooms", "School", "Hospital", "Prison", "Mansion", "Station", "Forest", "City", "Beach", "Museum", "Circus", "Castle", "Desert", "Cavern", "Graveyard", "Farm", "Arctic", "Hotel", "Candyland", "Volcano", "Underwater", "Moon", "Airport", "Jungle", "Pool", "Zoo", "Cruise", "ThemePark"}
Contract.targets = {"Chicken", "Duck", "Cat",
    "Dog", "Pig", "Cow", "Rabbit", "Monkey", "Capybara", "Penguin", "Pizza", "Burger", "Donut", "Banana", "Taco",
    "Cake", "IceCream", "Cheese", "Coffee", "Phone", "Toilet", "Money", "Diamond", "Sock", "Homework", "Fish",
    "Balloon", "Football", "Magnet", "Pumpkin", "Piano", "Train",
    "Potato", "NestEgg", "Unicorn", "Teddy", "ToyCar",
    "LuckyBlock", "Umbrella", "Star", "Crown", "Trophy", "Turtle", "TreasureMap", "RobotDog"}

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
        if key == "location" then options = Contract.places elseif key == "target" then options = Contract.targets end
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

-- The live game leaves out problems that are not ready, see Unfinished.
function Contract.hold(ids)
    for i = #Contract.twists, 1, -1 do
        if table.find(ids, Contract.twists[i]) then table.remove(Contract.twists, i) end
    end
end

-- Capsule runs. config is RunConfig, crew is {alive=, aboard=} as counted by the server.
Contract.twists = {"LowGravity","Slippery","Blackout","Overtime","Echoes","Rage","Double",
    "Fog","Flood","Lava","Meteors","Tiny","Speed","Sleepy","Backwards","Wind","Invisible","Freeze","Swap",
    "GiantHeads","Hiccups","Sticky","Friendship","Tag","Bubbles","Birthday",
    "Earthquake","Gold","Dance",
    "Lag","TrafficLight","Sneeze",
    "Snow","Loudspeaker","Quiz","Meeting"}

-- One job as shown on the contract board. Everything in it can be saved and sent.
-- written: what the crew asked for, {target=, location=, twist=}. Deeper down head office adds twists of its own.
-- written.task, written.pay: optional, what has to be done with the target and how much more that pays, see Objectives.
-- written.fits(twist, others): optional, false when a twist cannot join the others in this place.
function Contract.sheet(config, seed, depth, crew, written)
    local spec = Contract.roll(seed)
    local row = config.depth(depth)
    spec.objective, spec.target, spec.location = "Catch", written.target, written.location
    local twists = {written.twist}
    local pick = seed * 37 + depth -- a prime above the number of problems, so that every one of them comes up
    for _ = 1, row.twists do
        local left = {}
        for _, twist in ipairs(Contract.twists) do
            local fine = not written.fits or written.fits(twist, twists)
            for _, other in ipairs(twists) do fine = fine and twist ~= other end
            if fine then table.insert(left, twist) end
        end
        if #left == 0 then break end
        table.insert(twists, left[pick % #left + 1])
        pick = math.floor(pick / 5)
    end
    local overtime = false
    for _, twist in ipairs(twists) do overtime = overtime or twist == "Overtime" end
    spec.modifier = overtime and "Overtime" or "Normal"
    local threats = (spec.hazard == "Microwave" and 1 or 0) + row.threats + (crew >= 3 and 1 or 0)
    return {
        seed = seed,
        depth = depth,
        spec = spec,
        task = written.task or "Catch",
        seconds = math.floor(config.ContractTime * math.max(config.MinTime, row.time * (overtime and config.OvertimeTime or 1)) + 0.5),
        pay = math.floor(config.ContractPay * row.reward * (overtime and config.OvertimePay or 1) * (written.pay or 1) + 0.5),
        threats = threats,
        loot = config.LootBase + config.LootPerPlayer * crew + config.LootPerThreat * threats,
        twists = twists, -- the first one was written by the crew
    }
end

function Contract.fair(config, sheet)
    return sheet.seconds >= config.FairTime * config.SoloTime[sheet.spec.location]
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
