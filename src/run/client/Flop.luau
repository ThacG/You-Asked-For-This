--!strict
-- Whatever trips really goes down: over backwards with a bounce, a long animal onto its side, a giant only staggers. The server says from
-- when until when with FlatFrom and FlatUntil, see CreatureService.Trip. Here is only how that looks.
local Flop = {}

export type Shape = { top: number, back: number, side: number, rolls: boolean, most: number } -- rolls: onto its side. most: how far it goes over

Flop.Tall = 17 -- studs. Whoever is taller keeps their feet and only sways
Flop.Falls, Flop.Bounce, Flop.Rises = 0.26, 0.22, 0.45 -- seconds

-- How far down it is, from 0 to 1. Short falls are quicker in everything.
function Flop.down(from: number?, till: number?, now: number, calm: boolean?): number
	if not from or not till or now <= from or now >= till then
		return 0
	end
	local lasts, since = till - from, now - from
	local quick = math.min(1, lasts / 1.4)
	local falls, rises = Flop.Falls * quick, Flop.Rises * quick
	if since < falls then
		return (since / falls) ^ 2
	elseif till - now < rises then
		local u = (till - now) / rises
		return u * u * (3 - 2 * u)
	end
	local hop = (since - falls) / (Flop.Bounce * quick)
	return if hop < 1 and not calm then 1 - 0.13 * math.sin(hop * math.pi) else 1
end

-- Its shape when it stands: every part with its place above the feet, and its size. Forward is +Z here.
function Flop.shape(parts: { { at: CFrame, size: Vector3 } }, scale: number): Shape
	local top, back, side = 0, 0, 0
	for _, one in parts do
		local at, half = one.at, one.size / 2
		local x = math.abs(at.RightVector.X) * half.X + math.abs(at.UpVector.X) * half.Y + math.abs(at.LookVector.X) * half.Z
		local y = math.abs(at.RightVector.Y) * half.X + math.abs(at.UpVector.Y) * half.Y + math.abs(at.LookVector.Y) * half.Z
		local z = math.abs(at.RightVector.Z) * half.X + math.abs(at.UpVector.Z) * half.Y + math.abs(at.LookVector.Z) * half.Z
		top, back, side = math.max(top, at.Position.Y + y), math.max(back, z - at.Position.Z), math.max(side, math.abs(at.Position.X) + x)
	end
	local rolls = back > top * 0.55 -- a tail or a long body is in the way
	return { top = top, back = math.min(back, top * 0.5), side = math.min(side, top * 0.42), rolls = rolls, most = if top * scale > Flop.Tall then 0.26 elseif rolls then 1.36 else 1.5 }
end

-- The frame of its feet, gone over that far. It stays on the floor and does not slide away.
function Flop.lay(feet: CFrame, shape: Shape, down: number, scale: number, sways: number): CFrame
	local angle = shape.most * down
	if shape.most < 1 then
		return feet * CFrame.Angles(-angle, 0, math.sin(sways * 7) * 0.1 * down)
	elseif shape.rolls then
		return feet * CFrame.new(0, shape.side * scale * math.sin(angle), 0) * CFrame.Angles(0, 0, angle)
	end
	return feet * CFrame.new(0, shape.back * scale * math.sin(angle), shape.top * scale * 0.25 * down) * CFrame.Angles(-angle, 0, 0)
end

return Flop
