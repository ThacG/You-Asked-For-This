--!strict
-- Settings both sides agree on. Room n owns every instance tagged "Room<n>".
local RoomConfig = {
	Names = { "TROLLEY", "S.S. PROBABLY", "SNACKS-ISH", "TOASTIES", "EGGSPRESS" },
	MaxPlayers = 6,
	DeckReach = 9, -- studs above the deck that still count as standing on it
	SealTime = 1.2,
	LaunchTime = 11.6, -- the replacement capsule has settled by now
}

-- Neon draws lighter and bluer than its colour, so rims use deeper tones than the text.
RoomConfig.RimColors = {
	Open = Color3.fromRGB(38, 190, 96),
	Filling = Color3.fromRGB(240, 160, 20),
	Sealing = Color3.fromRGB(230, 40, 40),
	Launching = Color3.fromRGB(40, 130, 240),
}

export type RoomState = "Open" | "Filling" | "Sealing" | "Launching"

RoomConfig.StateColors = {
	Open = Color3.fromRGB(101, 245, 190),
	Filling = Color3.fromRGB(255, 202, 56),
	Sealing = Color3.fromRGB(255, 73, 73),
	Launching = Color3.fromRGB(95, 200, 255),
}

function RoomConfig.tag(id: number): string
	return "Room" .. id
end

return RoomConfig
