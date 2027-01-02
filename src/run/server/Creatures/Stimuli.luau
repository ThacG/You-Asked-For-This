--!strict
-- The one list of noises in a contract. Loudness is how many studs away it can still be heard. Every creature reads the same list.
local Stimuli = {}

export type Noise = { x: number, z: number, loud: number, kind: string, by: any?, at: number, id: number, sprint: boolean?, up: number? }
export type List = { noises: { Noise }, count: number, echo: number?, hush: ((number, number) -> boolean)? } -- echo: every noise carries this many times as far. hush: here nothing carries

local KEEP = 3

function Stimuli.new(): List
	return { noises = {}, count = 0 }
end

function Stimuli.add(list: List, now: number, kind: string, x: number, z: number, loud: number, by: any?, sprint: boolean?, up: number?, wetBoots: boolean?)
	if not (kind == "Steps" and wetBoots) and list.hush and list.hush(x, z) then
		return
	end
	while list.noises[1] and now - list.noises[1].at > KEEP do
		table.remove(list.noises, 1)
	end
	list.count += 1
	table.insert(list.noises, { x = x, z = z, loud = loud * (list.echo or 1), kind = kind, by = by, at = now, id = list.count, sprint = sprint, up = up })
end

-- Everything new that reaches this spot. Returns the last id looked at, to pass in next time.
function Stimuli.heard(list: List, x: number, z: number, after: number): ({ Noise }, number)
	local found = {}
	for _, noise in list.noises do
		if noise.id > after and (noise.x - x) ^ 2 + (noise.z - z) ^ 2 <= noise.loud ^ 2 then
			table.insert(found, noise)
		end
	end
	return found, list.count
end

return Stimuli
