--!strict
-- Finds the other places of this experience by name, so no numbers have to be copied between them.
local AssetService = game:GetService("AssetService")

local Atlas = {}

Atlas.Run = "Capsule Run" -- exactly these names, see docs/TESTER_RELEASE.md
Atlas.Tutorial = "Tutorial"

local known: { [string]: number }?

local function places(): { [string]: number }
	if game.GameId == 0 then
		return {} -- this file was never published
	end
	local list = known
	if not list then
		local found: { [string]: number } = {}
		local ok, problem = pcall(function()
			local pages: any = AssetService:GetGamePlacesAsync()
			while true do
				for _, place in pages:GetCurrentPage() do
					found[string.lower(place.Name)] = place.PlaceId
				end
				if pages.IsFinished then
					break
				end
				pages:AdvanceToNextPageAsync()
			end
		end)
		if not ok then
			warn("[Atlas] the places could not be listed:", problem)
			return {}
		end
		known, list = found, found
	end
	return list :: { [string]: number }
end

-- Yields. nil when there is no such place.
function Atlas.find(name: string): number?
	return places()[string.lower(name)]
end

-- The lobby, for somebody who did not come from it: the place of that name, or the one that is none of the others.
function Atlas.lobby(): number?
	local other
	for name, id in places() do
		if name == "lobby" then
			return id
		elseif id ~= game.PlaceId and name ~= string.lower(Atlas.Run) and name ~= string.lower(Atlas.Tutorial) then
			other = id
		end
	end
	return other
end

return Atlas
