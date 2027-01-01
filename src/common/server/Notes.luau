--!strict
-- Shows or plays something at the moment it is needed: a line with its name under it, a sheet of paper to read, a sound. What it says always
-- comes from here, clients only draw it, see NoteController. Nothing waits for an answer.
--   { kind = "Line", name, text, seconds }                a line somebody says, always as text
--   { kind = "Paper", title, text, back, seconds }        a sheet to read, back: what is written on its other side
--   { kind = "Sound", sound, loud, at, far }              at and far: somewhere in the world
--   { kind = "Pass", models, people, from, to, seconds }  copies of these fly by, only on screens
-- A part with the tag "Humming" and the attributes Sound, Loud and Far sounds for as long as it is there, also for somebody who comes late.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Notes = {}

export type Note = { kind: string, [string]: any }

local remote: RemoteEvent? = nil

local function open(): RemoteEvent
	local new = remote or Instance.new("RemoteEvent")
	if not remote then
		new.Name, new.Parent = "Notes", ReplicatedStorage
		remote = new
	end
	return new
end

function Notes.start()
	open()
end

function Notes.send(player: Player, note: Note)
	if player.Parent then
		open():FireClient(player, note)
	end
end

function Notes.all(note: Note, list: { Player }?)
	for _, player in list or Players:GetPlayers() do
		Notes.send(player, note)
	end
end

return Notes
