--!strict
-- Shows or plays something at the moment it is needed: a line with its name under it, a sheet of paper to read, a sound. What it says always
-- comes from here, clients only draw it, see NoteController. Nothing waits for an answer.
--   { kind = "Line", name, text, seconds }                a line somebody says, always as text
--   { kind = "Paper", title, text, back, picture, seconds }  a sheet to read, back: what is written on its other side, picture: drawn on it
--   { kind = "Sound", sound, loud, at, far }              at and far: somewhere in the world
--   { kind = "Pass", models, people, from, to, seconds }  copies of these fly by, only on screens
--   { kind = "Reel", id, film }                           a short film, see Notes.reel
-- A door with the tag "OwnDoor" and the attributes Key and Swing (degrees) stands open only for players who have an attribute of the name Key.
-- A part with the tag "Figure" is where somebody with a body of their own stands, see FigureController.
-- A part with the tag "Humming" and the attributes Sound, Loud and Far sounds for as long as it is there, also for somebody who comes late.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Notes = {}

export type Note = { kind: string, [string]: any }

local remote: RemoteEvent? = nil

-- Who is still watching what. over: runs once, when nobody is any more
type Show = { id: number, left: { [Player]: boolean }, over: (() -> ())?, crate: Instance? }
local shows: { [number]: Show } = {}
local count = 0
local GRACE = 6 -- seconds a device may take longer than the film

local function through(show: Show)
	if shows[show.id] == show then
		shows[show.id] = nil
		if show.crate then
			show.crate:Destroy()
		end
		if show.over then
			show.over()
		end
	end
end

local function watched(player: Player, id: any) -- anybody may send anything here. It can only ever end their own part of a film
	for _, show in table.clone(shows) do
		if (id == nil or show.id == id) and show.left[player] then
			show.left[player] = nil
			if next(show.left) == nil then
				through(show)
			end
		end
	end
end

local function open(): RemoteEvent
	local new = remote or Instance.new("RemoteEvent")
	if not remote then
		new.Name, new.Parent = "Notes", ReplicatedStorage
		remote = new
		new.OnServerEvent:Connect(function(player: Player, id: any)
			if type(id) == "number" then
				watched(player, id)
			end
		end)
		Players.PlayerRemoving:Connect(function(player)
			watched(player, nil)
		end)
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

-- A film for these players, see shared/Reel. Everybody can skip it for themselves. over: runs once everybody is through, has left, or the time
-- is up, whatever their devices say. models: things that only exist for this film, by their names.
function Notes.reel(list: { Player }, film: any, over: (() -> ())?, models: { Instance }?): number
	open()
	count += 1
	local show: Show = { id = count, left = {}, over = over, crate = nil }
	shows[count] = show
	if models and #models > 0 then
		local crate = Instance.new("Folder")
		crate.Name = `Reel{count}`
		for _, item in models do
			item.Parent = crate
		end
		crate.Parent = ReplicatedStorage
		show.crate, film = crate, table.clone(film)
		film.crate = crate.Name
	end
	for _, player in list do
		if player.Parent then
			show.left[player] = true
		end
	end
	for player in table.clone(show.left) do
		Notes.send(player, { kind = "Reel", id = show.id, film = film })
	end
	if next(show.left) == nil then
		through(show)
	else
		task.delay((tonumber(film.length) or 0) + GRACE, through, show)
	end
	return show.id
end

return Notes
