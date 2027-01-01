--!strict
-- The wind-up dinosaur. It rolls along its painted circle and can do nothing but bump somebody back to the flag. x and z are measured from
-- the middle of the circle, where a crate stands that hides people. Pure rules.
local Toy = {}

export type Toy = { turn: number, hot: number, tired: boolean, rest: number } -- turn: where on the circle. hot: seconds it still hurries
export type Person = { x: number, z: number, sneaks: boolean }

Toy.Radius = 10
Toy.Speed, Toy.Hurry, Toy.Slow = 7, 10.5, 4 -- studs a second. Everybody walks faster than that
Toy.Sight, Toy.Near, Toy.Angle = 16, 6, math.rad(42) -- how far it sees, how far when they sneak, and how wide to each side
Toy.Bump, Toy.Nose = 4.2, 1.2 -- how close is too close, measured from a point a little ahead of its middle
Toy.Crate = 2.6 -- half of the crate in the middle

function Toy.new(): Toy
	return { turn = math.pi / 2, hot = 0, tired = false, rest = 0 }
end

-- Where it is and where it looks, as x, z and the two parts of the direction.
function Toy.at(toy: Toy): (number, number, number, number)
	local c, s = math.cos(toy.turn), math.sin(toy.turn)
	return c * Toy.Radius, s * Toy.Radius, -s, c
end

-- Does the line between two points cross the crate?
function Toy.hidden(ax: number, az: number, bx: number, bz: number): boolean
	local from, to = 0, 1
	for _, axis in { { ax, bx }, { az, bz } } do
		local start, by = axis[1], axis[2] - axis[1]
		if math.abs(by) < 1e-6 then
			if math.abs(start) > Toy.Crate then
				return false
			end
		else
			local one, two = (-Toy.Crate - start) / by, (Toy.Crate - start) / by
			from, to = math.max(from, math.min(one, two)), math.min(to, math.max(one, two))
		end
	end
	return from <= to
end

function Toy.sees(toy: Toy, who: Person): boolean
	local x, z, lookX, lookZ = Toy.at(toy)
	local dx, dz = who.x - x, who.z - z
	local far = math.sqrt(dx * dx + dz * dz)
	if far > (if who.sneaks then Toy.Near else Toy.Sight) then
		return false
	end
	return far < 0.1 or ((dx * lookX + dz * lookZ) / far > math.cos(Toy.Angle) and not Toy.hidden(x, z, who.x, who.z))
end

-- One step. who: nil when there is nobody to notice. Returns "Bump", "Spot" when it has just noticed them, or nil.
function Toy.step(toy: Toy, dt: number, who: Person?): string?
	local speed = if toy.tired then Toy.Slow elseif toy.hot > 0 then Toy.Hurry else Toy.Speed
	toy.turn = (toy.turn + speed / Toy.Radius * dt) % (math.pi * 2)
	toy.hot, toy.rest = math.max(0, toy.hot - dt), math.max(0, toy.rest - dt)
	if not who or toy.rest > 0 then
		return nil
	end
	local x, z, lookX, lookZ = Toy.at(toy)
	local dx, dz = who.x - x - lookX * Toy.Nose, who.z - z - lookZ * Toy.Nose
	if dx * dx + dz * dz < Toy.Bump * Toy.Bump then
		toy.rest, toy.hot = 1.5, 0
		return "Bump"
	elseif Toy.sees(toy, who) then
		local new = toy.hot == 0
		toy.hot = 1.2
		return if new then "Spot" else nil
	end
	return nil
end

return Toy
