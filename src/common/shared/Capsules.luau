--!strict
-- The five capsules. They differ only in name and look: the room inside, the seats and the storage are identical.
-- The position in this list is the room number of its pad in the lobby.
export type Capsule = { id: string, name: string, model: string, paint: Color3, trim: Color3 }

local Capsules = {}

Capsules.List = {
	{ id = "Stapler", name = "STAPLE EXPRESS", model = "CapsuleStapler", paint = Color3.fromHex("C93A32"), trim = Color3.fromHex("D9DCE0") },
	{ id = "Clock", name = "LATE AGAIN", model = "CapsuleClock", paint = Color3.fromHex("3E9C86"), trim = Color3.fromHex("F0C75A") },
	{ id = "Lunchbox", name = "PACKED LUNCH", model = "CapsuleLunchbox", paint = Color3.fromHex("3C6FB8"), trim = Color3.fromHex("E9E4D6") },
	{ id = "Tape", name = "STICKY SITUATION", model = "CapsuleTape", paint = Color3.fromHex("3A4250"), trim = Color3.fromHex("F2D27A") },
	{ id = "Globe", name = "SNOW DAY", model = "CapsuleGlobe", paint = Color3.fromHex("7A5236"), trim = Color3.fromHex("CFE9F7") },
} :: { Capsule }

function Capsules.get(id: any): Capsule?
	for _, capsule in Capsules.List do
		if capsule.id == id then
			return capsule
		end
	end
	return nil
end

-- The room every capsule shares, in studs. The origin is the middle of the floor and the door faces +Z.
-- Each spot is { x, z, width, depth }.
Capsules.Room = {
	Size = Vector3.new(22, 11, 14),
	Wall = 1,
	Door = Vector2.new(10, 9),
	Seats = { { -9.5, -5.5, 3, 3 }, { -9.5, 0.1, 3, 3 }, { 9.5, -5.5, 3, 3 }, { 9.5, 0.1, 3, 3 } },
	Lockers = { { -9.75, -2.8, 2.5, 2.4 }, { -9.75, 3, 2.5, 2.4 }, { 9.75, -2.8, 2.5, 2.4 }, { 9.75, 3, 2.5, 2.4 } },
	Cargo = { { -8.1, 5.9, 5.4, 2.2 }, { 8.1, 5.9, 5.4, 2.2 } },
	Control = { 0, -5.8, 7, 2.4 },
	Window = { Y = 6.9, Width = 7.4, Height = 5.6 }, -- in the middle of the back wall, Y is its centre
	Boards = { Contracts = { -6.35, 3.6 }, Status = { 6.35, 3.6 } },
}

return Capsules
