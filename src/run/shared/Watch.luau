--!strict
-- Whom somebody who is down may watch. The screen and the server both go by this, so nobody can look anywhere else.
local Watch = {}

export type Mate = { id: number, seat: number, here: boolean, down: boolean, name: string, aboard: boolean }

-- Everybody else who is here and still up, by their seats.
local function up(crew: { any }, me: number): { any }
	local list = {}
	for _, mate in crew do
		if mate.id ~= me and mate.here and not mate.down then
			table.insert(list, mate)
		end
	end
	table.sort(list, function(a, b)
		return a.seat < b.seat
	end)
	return list
end

function Watch.count(crew: { any }, me: number): number
	return #up(crew, me)
end

-- The one watched so far while they stay up, otherwise whoever sits next to them, and nil when nobody is left.
function Watch.keep(crew: { any }, me: number, now: number?): any?
	local list = up(crew, me)
	for _, mate in list do
		if mate.id == now then
			return mate
		end
	end
	local seat = 0
	for _, mate in crew do
		if mate.id == now then
			seat = mate.seat
		end
	end
	for _, mate in list do
		if mate.seat > seat then
			return mate
		end
	end
	return list[1]
end

-- The next one, or the one before with -1. It goes round.
function Watch.after(crew: { any }, me: number, now: number?, by: number): number?
	local list = up(crew, me)
	for i, mate in list do
		if mate.id == now then
			return list[(i - 1 + by) % #list + 1].id
		end
	end
	return if list[1] then list[1].id else nil
end

return Watch
