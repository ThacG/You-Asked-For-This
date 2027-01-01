--!strict
-- Music follows the situation: one theme for flying, one for every place, and others for a chase, a giant, the way back and the end.
-- It stays quiet while you search, because hearing the animals is part of the game. The film brings its own score.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Client = script.Parent.Parent
local HugeController = require(script.Parent:WaitForChild("HugeController"))
local KaijuController = require(script.Parent:WaitForChild("KaijuController"))
local MoodController = require(script.Parent:WaitForChild("MoodController"))
local RunConfig = require(ReplicatedStorage:WaitForChild("Run"):WaitForChild("RunConfig"))
local Sfx = require(Client:WaitForChild("Sfx"))
local State = require(Client:WaitForChild("State"))

local MusicController = {}
local STEP = 0.05
local OVERLAP = 2.5 -- seconds in which the end of a track lies over its new beginning
local HOLD = 7 -- a chase theme stays this long after the last fright, so it does not flicker

type Song = { volume: number, fade: number, once: boolean? } -- fade: seconds to come in, and for the song before it to leave
local SONGS: { [string]: Song } = {
	Capsule = { volume = 0.34, fade = 2 },
	Return = { volume = 0.4, fade = 1.5 },
	Chase = { volume = 0.55, fade = 0.35 },
	Giant = { volume = 0.6, fade = 0.5 },
	Win = { volume = 0.6, fade = 0.1, once = true },
	Lose = { volume = 0.6, fade = 0.1, once = true },
}
local PLACE: Song = { volume = 0.24, fade = 3 }
local GOOD = { Returned = true, Closed = true }

type Voice = { player: AudioPlayer, level: number, goal: number, fade: number }
local voices: { Voice } = {}
local current: string?
local lead: Voice?
local scaredAt, giantAt = -math.huge, -math.huge

-- What should play right now. Nothing at all is an answer too.
local function pick(): string?
	local phase, sheet = State.get("Phase"), State.list("Sheet")
	if Players.LocalPlayer:GetAttribute("InCinematic") or not Players.LocalPlayer:GetAttribute("Loaded") then
		return nil
	elseif phase == "Ended" then
		local ending = State.list("Ending")
		return if not ending then nil elseif GOOD[ending.kind] then "Win" else "Lose"
	elseif phase ~= "Contract" or not sheet then
		return "Capsule"
	elseif sheet.story and os.clock() - scaredAt < HOLD then
		return "Chase"
	elseif sheet.extra then -- its map says what plays, if anything
		local map = workspace:FindFirstChild("ContractMap")
		return map and map:GetAttribute("Tune") :: string?
	elseif table.find(sheet.twists, "Freeze") then
		return nil -- in this one the music is the problem, and nobody may mistake another song for it
	elseif os.clock() - giantAt < HOLD then
		return "Giant"
	elseif os.clock() - scaredAt < HOLD then
		return "Chase"
	elseif State.get("Job") == "returning" then
		return "Return"
	end
	local place = sheet.spec.location
	return if RunConfig.SoloTime[place] then RunConfig.BorrowedSong[place] or place else nil
end

local function start(name: string, fade: number)
	local song = SONGS[name] or PLACE
	local player = Sfx.make(name, 0, "Music")
	player:Play()
	local voice = { player = player, level = 0, goal = song.volume, fade = fade }
	table.insert(voices, voice)
	lead = voice
end

local function change(name: string?)
	current = name
	local song = if name then SONGS[name] or PLACE else nil
	for _, voice in voices do
		voice.goal, voice.fade = 0, if song then math.max(song.fade, 0.3) else 1.5
	end
	lead = nil
	if name and song then
		start(name, song.fade)
	end
end

local function step(dt: number)
	if (MoodController.Fear or 0) > 0.6 then
		scaredAt = os.clock()
	end
	if KaijuController.Near or HugeController.Near then
		giantAt = os.clock()
	end
	local name = pick()
	if name ~= current then
		change(name)
	end
	local now = lead
	if now and current and not (SONGS[current] or PLACE).once then
		local long = now.player.TimeLength
		if long > OVERLAP * 2 and now.player.TimePosition > long - OVERLAP then
			now.goal, now.fade = 0, OVERLAP
			start(current, OVERLAP)
		end
	end
	for i = #voices, 1, -1 do
		local voice = voices[i]
		local full = math.max(voice.goal, voice.level, 0.01)
		local by = math.max(full, 0.2) * dt / voice.fade
		voice.level += math.clamp(voice.goal - voice.level, -by, by)
		voice.player.Volume = voice.level * Sfx.share("Music")
		if voice.goal == 0 and voice.level <= 0.001 then
			voice.player:Destroy()
			table.remove(voices, i)
		end
	end
end

function MusicController.Playing(): string? -- for tests
	return current
end

function MusicController.Start()
	while true do
		step(task.wait(STEP))
	end
end

return MusicController
