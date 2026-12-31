--!strict
-- The two problems that tie the crew together. Friendship: a ribbon between two and two, and for somebody left over between them and the
-- thing they carry. Tag: one of them is "it". Pure rules, the caller supplies the clock and says where everybody is.
local Bonds = {}

Bonds.Long = 20 -- studs of ribbon before it pulls
Bonds.Full = 10 -- this much further and it pulls with all it has
Bonds.Strong = 0.85 -- of your own legs. Never more, or two people with a wall between them could not get round it
Bonds.Snap = 60 -- further than this and it lets go, until they are close again. Only a tiger or a teacher gets anybody that far
Bonds.Stays = 10 -- seconds a thing that was put down still holds its ribbon
Bonds.Touch = 5 -- this close passes "it" on
Bonds.Safe = 3 -- seconds before whoever got it may pass it on, so that nobody gets it straight back
Bonds.Free, Bonds.Mine = 18, 12 -- alone "it" comes and goes: seconds without it, and seconds with it

-- Two and two, always the same way for the same people. Whoever is left over stands alone.
function Bonds.pairs(ids: { number }): ({ [number]: number }, number?)
	local order = table.clone(ids)
	table.sort(order)
	local with: { [number]: number } = {}
	for i = 1, #order - 1, 2 do
		with[order[i]], with[order[i + 1]] = order[i + 1], order[i]
	end
	return with, if #order % 2 == 1 then order[#order] else nil
end

export type Pact = { with: { [number]: number }, alone: number? }

-- Who is tied to whom is settled once and stays. Whoever loses their partner walks alone.
function Bonds.pact(ids: { number }): Pact
	local with, alone = Bonds.pairs(ids)
	return { with = with, alone = alone }
end

-- How hard the ribbon pulls at this distance, next to your own legs: nothing while it is slack, and nothing once it has let go.
function Bonds.pull(gap: number): number
	return if gap > Bonds.Snap then 0 else math.clamp((gap - Bonds.Long) / Bonds.Full, 0, 1) * Bonds.Strong
end

-- Does it hold? loose: it had let go before.
function Bonds.holds(loose: boolean, gap: number): boolean
	return gap <= (if loose then Bonds.Long else Bonds.Snap)
end

export type Tie = { x: number, y: number, z: number, held: boolean, until_: number }

-- Alone the ribbon goes to the thing you carry. at: where you are while you carry something, else nil. Gives the spot it is tied to
-- once the thing is put down, for a while.
function Bonds.tie(tie: Tie?, at: { x: number, y: number, z: number }?, now: number): Tie?
	if at then
		return { x = at.x, y = at.y, z = at.z, held = true, until_ = 0 }
	elseif not tie then
		return nil
	elseif tie.held then
		tie.held, tie.until_ = false, now + Bonds.Stays
	end
	return if now < tie.until_ then tie else nil
end

export type Tag = { it: number?, safe: number, next: number }
export type Place = { id: number, x: number, y: number, z: number }

function Bonds.tag(now: number): Tag
	return { it = nil, safe = 0, next = now + Bonds.Free * 0.5 }
end

-- people: everybody who is up and about. choose: a number from 1 to n. True when "it" changed.
function Bonds.step(tag: Tag, now: number, people: { Place }, choose: (number) -> number): boolean
	local before = tag.it
	if #people == 0 then
		tag.it = nil
	elseif #people == 1 then -- alone it comes and goes
		local only = people[1].id
		if tag.it and tag.it ~= only then
			tag.it, tag.next = nil, now + Bonds.Free
		end
		if now >= tag.next then
			tag.it = if tag.it then nil else only
			tag.next = now + (if tag.it then Bonds.Mine else Bonds.Free)
		end
	else
		local mine: Place? = nil
		for _, one in people do
			if one.id == tag.it then
				mine = one
			end
		end
		if not mine then -- the first time, or "it" is down or gone
			tag.it, tag.safe = people[choose(#people)].id, now + Bonds.Safe
		elseif now >= tag.safe then
			for _, one in people do
				local me = mine :: Place
				if one.id ~= me.id and (one.x - me.x) ^ 2 + (one.y - me.y) ^ 2 + (one.z - me.z) ^ 2 <= Bonds.Touch ^ 2 then
					tag.it, tag.safe = one.id, now + Bonds.Safe
					break
				end
			end
		end
	end
	return tag.it ~= before
end

return Bonds
