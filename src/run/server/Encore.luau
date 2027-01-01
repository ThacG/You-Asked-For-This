--!strict
-- Pure rules for what comes after a run, however it ended: everybody chooses another run with this crew or the lobby, and nobody is sent
-- anywhere at once. Nothing here knows about Roblox.
local Encore = {}

export type Choice = "Again" | "Lobby"
export type Encore = { endsAt: number, picks: { [any]: Choice } }

function Encore.new(now: number, seconds: number): Encore
	return { endsAt = now + seconds, picks = {} }
end

-- Whoever chose the lobby is on the way there, so only the other choice can be taken back.
function Encore.pick(state: Encore, id: any, choice: any): boolean
	if (choice ~= "Again" and choice ~= "Lobby") or state.picks[id] == "Lobby" then
		return false
	end
	state.picks[id] = choice
	return true
end

-- here: who is still in the capsule, in the order of their seats. Returns nil while somebody is thinking, and then once who goes on. Nobody
-- goes on when the list is empty. Whoever has not chosen when the time is up goes to the lobby.
function Encore.tick(state: Encore, here: { any }, now: number): { any }?
	local list, open = {}, false
	for _, id in here do
		if state.picks[id] == "Again" then
			table.insert(list, id)
		elseif state.picks[id] == nil then
			open = true
		end
	end
	return if open and now < state.endsAt then nil else list
end

return Encore
