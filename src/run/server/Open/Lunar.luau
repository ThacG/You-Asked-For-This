--!strict
-- What the moon adds to its plan, in map space: where there is air, what is a roof, where no print stays, the walk plates, where the
-- rover waits and where the flag stands. Pure, see shared/Moon for the rules that use it.
local Lunar = {}

export type Rect = { x: number, z: number, w: number, d: number }
export type Ground = { air: { Rect }, roofs: { Rect }, hard: { Rect }, plates: { Rect }, park: { x: number, z: number, yaw: number }, flag: { x: number, z: number }? }

-- A rectangle on a model, given in its own coordinates, as a rectangle on the land.
function Lunar.on(x: number, z: number, angle: number, lx: number, lz: number, w: number, d: number): Rect
	local sin, cos = math.sin(angle), math.cos(angle)
	return {
		x = x - lx * cos + lz * sin, z = z + lx * sin + lz * cos,
		w = math.abs(w * cos) + math.abs(d * sin), d = math.abs(w * sin) + math.abs(d * cos),
	}
end

-- Models with air inside, as { lx, lz, w, d }.
local AIR = { BaseDome = { 0, 0, 32, 30 }, GlassTunnel = { 0, 0, 8.4, 24 }, AirLock = { 0, 0, 8, 8 } }
-- And those one can only stand under.
local ROOF = { SolarPanel = { 0, 0, 12, 6 }, RadarDish = { 0, 0, 24, 24 }, FreightRocket = { 0, 2.5, 12, 15 } }
local STONE: { [string]: boolean } = { MoonRockA = true, MoonRockB = true, CraterRim = true }

function Lunar.finish(plan: any)
	local ground: Ground = { air = {}, roofs = {}, hard = {}, plates = {}, park = { x = 0, z = 60, yaw = math.pi } }
	local function inside(kind: string, x: number, z: number, angle: number)
		local air, roof = (AIR :: any)[kind], (ROOF :: any)[kind]
		if air then
			local rect = Lunar.on(x, z, angle, air[1], air[2], air[3], air[4])
			table.insert(ground.air, rect)
			table.insert(ground.roofs, rect)
			table.insert(ground.hard, rect) -- a floor
		elseif roof then
			table.insert(ground.roofs, Lunar.on(x, z, angle, roof[1], roof[2], roof[3], roof[4]))
		end
	end
	for _, home in plan.homes do
		inside(home.kind, home.x, home.z, math.atan2(home.outX, home.outZ))
	end
	for _, piece in plan.pieces do
		inside(piece.kind, piece.x, piece.z, -piece.turn)
		if piece.kind == "FreightRocket" then -- its ramp
			local ramp = Lunar.on(piece.x, piece.z, -piece.turn, 0, 15, 12, 12)
			table.insert(ground.hard, ramp)
			table.insert(ground.hard, Lunar.on(piece.x, piece.z, -piece.turn, 0, 2.5, 12, 15))
		elseif piece.kind == "BlankFlag" then
			ground.flag = { x = piece.x, z = piece.z }
		end
	end
	for _, thing in plan.things do
		if STONE[thing.kind] then
			table.insert(ground.hard, { x = thing.x, z = thing.z, w = thing.w, d = thing.d })
		end
	end
	-- Plates from the capsule out, so that the first steps give nobody away.
	for i = 0, 4 do
		local plate = { x = 0, z = 6 + i * 8, w = 8, d = 8 }
		table.insert(ground.plates, plate)
		table.insert(ground.hard, plate)
	end
	for _, room in plan.rooms do
		if room.kind == "Garage" then
			ground.park = { x = room.box.x, z = room.box.z, yaw = math.pi }
		end
	end
	-- Nothing lies under the rover.
	for _, spots in { plan.loot, plan.hides, plan.food } do
		for i = #spots, 1, -1 do
			if math.abs(spots[i].x - ground.park.x) < 9 and math.abs(spots[i].z - ground.park.z) < 9 then
				table.remove(spots, i)
			end
		end
	end
	plan.moon = ground
end

return Lunar
