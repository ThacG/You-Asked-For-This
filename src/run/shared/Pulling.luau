--!strict
-- The magnet: what counts as metal and how it comes closer. Loose loot slides towards whoever holds it and still has to be picked up.
-- Light metal furniture only creeps a little on every screen and rattles, so nobody is ever pushed or shut in. Pure rules without parts.
local Pulling = {}

Pulling.Reach = 22
Pulling.Stop = 3.2 -- loot comes to rest this far from the holder
Pulling.Speed = 9 -- studs per second
Pulling.Creep = 0.8 -- how far furniture shuffles
Pulling.Clear = 5 -- furniture this close to anybody stays where it is
Pulling.Every, Pulling.Loud = 1.5, 65 -- how often it rattles, and how far that is heard

-- Loot, by its kind in Items.
Pulling.Loot = {
	Stapler = true, Beans = true, Coffee = true, ReplyAll = true, Register = true, Printer = true,
	SupermarketLoud = true, SupermarketHeavy = true, SupermarketTreasure = true, BackroomsLoud = true, BackroomsHeavy = true, BackroomsTreasure = true,
	PrisonLoud = true, PrisonTreasure = true, MansionLoud = true, StationRoll = true, StationHeavy = true, SchoolTreasure = true, HospitalTreasure = true,
	LavaLamp = true, Suggestions = true, SupermarketGlow = true, CityRoll = true, CityLoud = true, CityHeavy = true, CircusLoud = true, DesertLoud = true,
	CastleRoll = true, CastleLoud = true, CastleHeavy = true, CastleGlow = true, CastleTreasure = true, ArcticLoud = true, VolcanoLoud = true, UnderwaterLoud = true, FarmLoud = true, GraveyardLoud = true,
	AirportLoud = true, AirportGlow = true, PoolLoud = true, PoolGlow = true, PoolHeavy = true,
} :: { [string]: boolean }

-- Who is made of iron: 1 through and through, less when they only carry some. For the company magnet, by the name of the kind.
Pulling.Iron = { Robot = 1, RobotDog = 1, ToyCar = 1, Train = 1, Magnet = 1, Pirate = 0.5, Ninja = 0.5, Phone = 0.5 } :: { [string]: number }
Pulling.Armour = { Armour = true, ArmourStand = true } :: { [string]: boolean } -- falls over towards it

-- Light furniture of the plain shop, which is not in the Furniture list.
Pulling.Plain = { Basket = true, Cooler = true } :: { [string]: boolean }

function Pulling.metal(kind: string): boolean
	return Pulling.Loot[kind] == true
end

function Pulling.iron(kind: string): number
	return Pulling.Iron[kind] or 0
end

-- class and made: from Smash.Class and the row in Furniture, if it has one.
function Pulling.furniture(kind: string, class: string?, made: string?): boolean
	return class == "Light" and (made == "Metal" or Pulling.Plain[kind] == true)
end

-- One step from x, z towards the holder. Nil when it is out of reach or already there.
function Pulling.slide(x: number, z: number, toX: number, toZ: number, dt: number): (number?, number?)
	local far = math.sqrt((toX - x) ^ 2 + (toZ - z) ^ 2)
	if far > Pulling.Reach or far <= Pulling.Stop then
		return nil, nil
	end
	local go = math.min(far - Pulling.Stop, Pulling.Speed * dt)
	return x + (toX - x) / far * go, z + (toZ - z) / far * go
end

return Pulling
