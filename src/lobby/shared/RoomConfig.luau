--!strict
-- Settings both sides agree on. Room n owns every instance tagged "Room<n>".
local RoomConfig = {
	Names = { "STAPLE EXPRESS", "LATE AGAIN", "PACKED LUNCH", "STICKY SITUATION", "SNOW DAY" },
	MaxPlayers = 4, -- the largest party in the whole game
	DeckReach = 16, -- studs above the deck that still count as standing on it, and how high its invisible walls are
	SetupTime = 30, -- the host's time to fill in the form
	BoardTime = 30, -- countdown after the form is done
	FullTime = 8, -- a full capsule waits no longer than this
	SealTime = 1.2,
	LaunchTime = 11.6, -- the replacement capsule has settled by now
}

-- Neon draws lighter and stronger than its colour, so glowing trim uses calmer tones than the text.
RoomConfig.GlowColors = {
	Open = Color3.fromRGB(58, 146, 106),
	Setup = Color3.fromRGB(60, 96, 176),
	Filling = Color3.fromRGB(180, 124, 60),
	Sealing = Color3.fromRGB(176, 56, 50),
	Launching = Color3.fromRGB(62, 122, 164),
}

export type RoomState = "Open" | "Setup" | "Filling" | "Sealing" | "Launching"

RoomConfig.StateColors = {
	Open = Color3.fromRGB(101, 245, 190),
	Setup = Color3.fromRGB(122, 172, 255),
	Filling = Color3.fromRGB(255, 202, 56),
	Sealing = Color3.fromRGB(255, 73, 73),
	Launching = Color3.fromRGB(95, 200, 255),
}

function RoomConfig.tag(id: number): string
	return "Room" .. id
end

return RoomConfig
