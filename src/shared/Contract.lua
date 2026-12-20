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

function Contract.begin(spec, now)
    for key, options in pairs(Contract.catalog) do
        local valid = false
        for _, value in ipairs(options) do
            if spec[key] == value then valid = true end
        end
        assert(valid, "Unknown contract field " .. key)
    end
    return {spec=spec, deadline=now + (spec.modifier=="Overtime" and 25 or 45), phase="search"}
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

return Contract
