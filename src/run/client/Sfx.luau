--!strict
-- Sounds without a place in the world: a heartbeat, the shop's loudspeakers. Animals bring their own voices, see CreatureController.
-- The files are local copies that only play in Studio on the computer that staged them, until uploads are approved.
local SoundService = game:GetService("SoundService")

local Sfx = {}
local Art = require(game:GetService("ReplicatedStorage"):WaitForChild("Common"):WaitForChild("Art"))
local Settings = require(game:GetService("ReplicatedStorage"):WaitForChild("Common"):WaitForChild("Settings"))
local out: AudioDeviceOutput?

-- How loud this player wants a kind of sound, 0 to 1. Music and creatures have their own slider, everything else is an effect.
function Sfx.share(channel: string?): number
	local me = game:GetService("Players").LocalPlayer
	return if me then Settings.of(me, channel or "Effects") / 100 else 1
end

-- One fader per slider in front of the speakers, so that a sound that changes its own volume still obeys.
local faders: { [string]: AudioFader } = {}
local levels: { () -> () } = {}
local muffle = 1 -- how much of the world is heard, see Sfx.quiet
local function fader(channel: string): AudioFader
	local known = faders[channel]
	if known then
		return known
	end
	local output = out or Instance.new("AudioDeviceOutput")
	if not out then
		output.Name, output.Parent = "RunSpeakers", SoundService
		out = output
	end
	local new, wire = Instance.new("AudioFader"), Instance.new("Wire")
	new.Name = channel
	wire.SourceInstance, wire.TargetInstance, wire.Parent = new, output, new
	new.Parent = SoundService
	local me = game:GetService("Players").LocalPlayer
	local function level()
		new.Volume = if channel == "Music" then 1 else Sfx.share(channel) * muffle -- the music is turned down where it is played
	end
	me:GetAttributeChangedSignal("Set" .. channel):Connect(level)
	level()
	table.insert(levels, level)
	faders[channel] = new
	return new
end

-- Everything but the music is heard only this much, where there is no air to carry it. 1 is normal.
function Sfx.quiet(share: number)
	if share ~= muffle then
		muffle = share
		for _, level in levels do
			level()
		end
	end
end

function Sfx.heard(): number -- how much is heard now, for voices that do not come through here
	return muffle
end

-- channel: "Effects" (when left out), "Creatures" or "Music".
function Sfx.make(file: string, volume: number, channel: string?): AudioPlayer
	local player, wire = Instance.new("AudioPlayer"), Instance.new("Wire")
	player.Name, player.Volume = file, volume
	Art.hear(player, file)
	wire.SourceInstance, wire.TargetInstance, wire.Parent = player, fader(channel or "Effects"), player
	player.Parent = SoundService
	return player
end

function Sfx.play(file: string, volume: number, speed: number?, channel: string?)
	local player = Sfx.make(file, volume, channel)
	player.PlaybackSpeed = speed or 1
	player.Ended:Once(function()
		player:Destroy()
	end)
	player:Play()
end

-- One sound somewhere in the world. far: how many studs away it falls silent.
function Sfx.at(at: Vector3, file: string, volume: number, far: number, speed: number?, channel: string?)
	local stand, voice = Instance.new("Attachment"), Instance.new("AudioEmitter")
	stand.Name, stand.Parent = "Sound", workspace.Terrain
	stand.WorldPosition = at
	voice:SetDistanceAttenuation({ [0] = 1, [far * 0.2] = 0.75, [far] = 0 })
	voice.Parent = stand
	local player, wire = Instance.new("AudioPlayer"), Instance.new("Wire")
	player.Volume, player.PlaybackSpeed = volume * Sfx.share(channel) * muffle, speed or 1
	Art.hear(player, file)
	wire.SourceInstance, wire.TargetInstance, wire.Parent = player, voice, player
	player.Parent = stand
	player.Ended:Once(function()
		stand:Destroy()
	end)
	player:Play()
	task.delay(12, stand.Destroy, stand) -- also when the file is missing
end

return Sfx
