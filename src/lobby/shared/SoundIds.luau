--!strict
-- Every lobby sound, made with ElevenLabs. The paths are local copies that only work in Studio on the computer that staged
-- them. Replace each one with its Roblox asset ID after the uploads are approved.
local BASE = "rbxasset://textures/doubleg_bossdesk/"

return {
	Music = BASE .. "Music.mp3",
	Room = BASE .. "Room.mp3",
	Waterfall = BASE .. "Waterfall.mp3",
	PadStep = BASE .. "PadStep.mp3",
	Blast = BASE .. "Blast.mp3",
	-- one short performance per capsule, in room order
	Acts = { BASE .. "Stapler.mp3", BASE .. "Clock.mp3", BASE .. "Lunchbox.mp3", BASE .. "Tape.mp3", BASE .. "Globe.mp3" },
}
