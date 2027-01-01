--!strict
-- What somebody has pointed out to the crew, for as long as it lasts. Whoever wants it on everybody's strip calls add, CompassService
-- passes it on. Known to nobody else, so that every service may use it.
local Pings = {}

export type Ping = { x: number, y: number, z: number, till: number }

Pings.Lasts = 8 -- seconds, unless told otherwise
Pings.Most = 4 -- at the same time. The oldest one makes room

local list: { { key: any, ping: Ping } } = {}

-- key: the same one again only moves it.
function Pings.add(key: any, at: { X: number, Y: number, Z: number }, till: number)
	for i, one in list do
		if one.key == key then
			table.remove(list, i)
			break
		end
	end
	table.insert(list, { key = key, ping = { x = at.X, y = at.Y, z = at.Z, till = till } })
	while #list > Pings.Most do
		table.remove(list, 1)
	end
end

-- Somebody pointed at one of the things that lie about. lying: all of them, see StorageService.Lying.
function Pings.thing(who: any, id: any, lying: { any }, now: number)
	for _, one in lying do
		if one.id == id then
			Pings.add(who, one.position, now + Pings.Lasts)
		end
	end
end

function Pings.live(now: number): { Ping }
	local all = {}
	for i = #list, 1, -1 do
		if list[i].ping.till <= now then
			table.remove(list, i)
		else
			table.insert(all, 1, list[i].ping)
		end
	end
	return all
end

function Pings.clear()
	table.clear(list)
end

return Pings
