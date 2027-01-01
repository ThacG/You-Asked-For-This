--!strict
-- The chicken of the lesson. It runs from people inside its painted circle and gets tired, so everybody catches it. x and z are measured from
-- the middle of the circle. Pure rules.
local Hen = {}

export type Hen = { x: number, z: number, way: number, run: number, pace: number, think: number } -- way: where it looks. run: seconds it has been chased

Hen.Radius = 13
Hen.Fear = 13 -- it runs from anybody this close
Hen.Fast, Hen.Least = 14, 6.5 -- studs a second, fresh and tired. Walking is 16
Hen.Tires = 0.45 -- slower by so much for every second of the chase
Hen.Stroll = 3

function Hen.new(): Hen
	return { x = 5, z = 0, way = 0, run = 0, pace = 0, think = 0 }
end

function Hen.speed(hen: Hen): number
	return math.max(Hen.Least, Hen.Fast - hen.run * Hen.Tires)
end

-- One step. who: x and z of the player, or nil. dice: 0 to 1, a new one each time.
function Hen.step(hen: Hen, dt: number, whoX: number?, whoZ: number?, dice: number)
	hen.think -= dt
	local far = math.huge
	if whoX and whoZ then
		far = math.sqrt((hen.x - whoX) ^ 2 + (hen.z - whoZ) ^ 2)
	end
	if whoX and whoZ and far < Hen.Fear then
		hen.run += dt
		hen.pace = Hen.speed(hen)
		-- Away from them, and more and more along the edge, the closer it is to it.
		local ax, az = if far > 0.01 then (hen.x - whoX) / far else 1, if far > 0.01 then (hen.z - whoZ) / far else 0
		local out = math.sqrt(hen.x * hen.x + hen.z * hen.z)
		local edge = math.clamp((out / Hen.Radius - 0.55) / 0.45, 0, 1)
		if out > 0.01 then
			local nx, nz = hen.x / out, hen.z / out
			local side = if -nz * ax + nx * az >= 0 then 1 else -1
			ax, az = ax * (1 - edge) + (-nz * side - nx * 0.35) * edge, az * (1 - edge) + (nx * side - nz * 0.35) * edge
		end
		hen.way = math.atan2(az, ax)
		hen.think = 0
	elseif hen.think <= 0 then -- a stroll, a stop, a stroll
		hen.think = 1 + dice * 2
		hen.pace = if hen.pace > 0 then 0 else Hen.Stroll
		hen.way = math.atan2(-hen.z, -hen.x) + (dice - 0.5) * 3
	end
	hen.x += math.cos(hen.way) * hen.pace * dt
	hen.z += math.sin(hen.way) * hen.pace * dt
	local out = math.sqrt(hen.x * hen.x + hen.z * hen.z)
	if out > Hen.Radius then
		hen.x, hen.z = hen.x / out * Hen.Radius, hen.z / out * Hen.Radius
	end
end

return Hen
