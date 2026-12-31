--!strict
-- The floor of the carousel. It is a still part with a spin of its own, so whoever stands on it is carried round, and clients turn the
-- horses with the same clock, see FairController. When the carousel breaks, it stops.
local Fair = require(script.Parent.Open.Fair)

local Carousel = {}

export type Ride = { floor: Part, thing: number, turning: boolean }

local THICK = 0.28

function Carousel.Load(map: any, spin: number): { Ride }
	local rides: { Ride } = {}
	for _, piece in map.plan.pieces or {} do
		if piece.kind == "Carousel" then
			local level = map.plan.height(piece.x, piece.z)
			local floor = Instance.new("Part")
			floor.Name, floor.Shape = "CarouselFloor", Enum.PartType.Cylinder
			floor.Size = Vector3.new(THICK + 0.6, Fair.Round * 2, Fair.Round * 2)
			floor.CFrame = CFrame.new(map.place(Vector3.new(piece.x, level + THICK - floor.Size.X / 2 - 0.1, piece.z)).Position) * CFrame.Angles(0, 0, math.pi / 2)
			floor.Anchored, floor.CanQuery, floor.CastShadow = true, true, false
			floor.Material, floor.Color, floor.Transparency = Enum.Material.WoodPlanks, Color3.fromHex("9A6A40"), 0
			floor.CustomPhysicalProperties = PhysicalProperties.new(1, 1, 0)
			floor.AssemblyAngularVelocity = Vector3.new(0, spin, 0)
			floor.Parent = map.folder
			table.insert(rides, { floor = floor, thing = piece.things[1], turning = true })
		end
	end
	return rides
end

function Carousel.Step(rides: { Ride }, broken: { [number]: boolean })
	for _, ride in rides do
		if ride.turning and broken[ride.thing] then
			ride.turning = false
			ride.floor.AssemblyAngularVelocity = Vector3.zero
		end
	end
end

return Carousel
