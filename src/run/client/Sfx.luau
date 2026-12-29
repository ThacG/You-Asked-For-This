--!strict
-- Sounds without a place in the world: a heartbeat, the shop's loudspeakers. Animals bring their own voices, see CreatureController.
-- The files are local copies that only play in Studio on the computer that staged them, until uploads are approved.
local SoundService = game:GetService("SoundService")

local Sfx = {}
local BASE = "rbxasset://textures/doubleg_run/"
local out: AudioDeviceOutput?

function Sfx.make(file: string, volume: number): AudioPlayer
	local output = out or Instance.new("AudioDeviceOutput")
	if not out then
		output.Name, output.Parent = "RunSpeakers", SoundService
		out = output
	end
	local player, wire = Instance.new("AudioPlayer"), Instance.new("Wire")
	player.Name, player.Asset, player.Volume = file, if string.find(file, "://", 1, true) then file else `{BASE}{file}.mp3`, volume
	wire.SourceInstance, wire.TargetInstance, wire.Parent = player, output, player
	player.Parent = SoundService
	return player
end

function Sfx.play(file: string, volume: number, speed: number?)
	local player = Sfx.make(file, volume)
	player.PlaybackSpeed = speed or 1
	player.Ended:Once(function()
		player:Destroy()
	end)
	player:Play()
end

return Sfx
