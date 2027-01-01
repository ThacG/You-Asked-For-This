--!strict
-- Reads the room attributes, keeps the form choices and sends requests. PartyView decides how it looks.
local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local Lobby = ReplicatedStorage:WaitForChild("Lobby")
local OfficeText = require(Lobby:WaitForChild("OfficeText"))
local PartyText = require(Lobby:WaitForChild("PartyText"))
local RoomConfig = require(Lobby:WaitForChild("RoomConfig"))
local Client = script.Parent.Parent
local Kit = require(Client:WaitForChild("Kit"))
local Ui = require(Client:WaitForChild("Ui"))

local Modes = require(ReplicatedStorage:WaitForChild("Common"):WaitForChild("Modes"))
local studio = game:GetService("RunService"):IsStudio()
local PartyController = {}
local me = Players.LocalPlayer

local states: Instance
local view: Ui.View?
local screen: ScreenGui?
local invited: { [number]: { state: string, again: number? } } = {} -- what the server said about those we asked, again: server time
local form = { room = 0, max = RoomConfig.MaxPlayers, access = "Public", mode = "Endless", daily = false, chapter = 0 }
local chapters: { any }? = nil -- the chapters of the story I have opened. The server never names any other
local shown, wait = "", 0

local function myRoom(): (number?, Instance?)
	for id in RoomConfig.Names do
		local value = states:FindFirstChild(RoomConfig.tag(id))
		if value and table.find(string.split(value:GetAttribute("Members") or "", ","), tostring(me.UserId)) then
			return id, value
		end
	end
	return nil, nil
end

local function read(): Ui.Model
	local id, value = myRoom()
	if not id or not value then
		return { kind = "none", roomName = "", phase = "Open", isHost = false, max = 0, access = "Public", mode = "Endless", daily = false, members = {}, guests = {}, seconds = 0 }
	end
	local phase, hostId = value:GetAttribute("State"), value:GetAttribute("HostId")
	local members: { Ui.Member } = {}
	for _, text in string.split(value:GetAttribute("Members"), ",") do
		local userId = tonumber(text) or 0
		local player = Players:GetPlayerByUserId(userId)
		table.insert(members, { id = userId, name = if player then player.DisplayName else "…", host = userId == hostId, you = userId == me.UserId, level = if player then player:GetAttribute("Level") else nil })
	end
	if form.room ~= id then
		form = { room = id, max = RoomConfig.MaxPlayers, access = "Public", mode = "Endless", daily = me:GetAttribute("WantDaily") == true, chapter = 0 } -- they came from the screen of the day
		me:SetAttribute("WantDaily", nil)
		invited, chapters = {}, nil
	end
	local guests: { Ui.Guest } = {}
	local busy = {} -- in this party or any other
	for other in RoomConfig.Names do
		local room = states:FindFirstChild(RoomConfig.tag(other))
		for _, text in string.split(room and room:GetAttribute("Members") or "", ",") do
			busy[text] = true
		end
	end
	for _, player in Players:GetPlayers() do
		if not busy[tostring(player.UserId)] then
			local asked = invited[player.UserId]
			local again = if asked and asked.again then math.ceil(asked.again - workspace:GetServerTimeNow()) else nil
			if again and again <= 0 then
				asked, again, invited[player.UserId] = nil, nil, nil
			end
			table.insert(guests, { id = player.UserId, name = player.DisplayName, state = if player:GetAttribute("SetInvites") == "Nobody" then "Off" elseif asked then asked.state else nil, again = again })
		end
	end
	table.sort(guests, function(a, b)
		return a.name < b.name
	end)
	local isForm = phase == "Setup"
	return {
		kind = if isForm then "form" else "party",
		roomName = RoomConfig.Names[id],
		phase = phase,
		isHost = hostId == me.UserId,
		max = if isForm then form.max else value:GetAttribute("Max"),
		access = if isForm then form.access else value:GetAttribute("Access"),
		mode = if isForm then form.mode else value:GetAttribute("Mode"),
		chapter = if isForm and form.mode == "Story" and chapters then chapters[form.chapter] else nil,
		daily = if isForm then form.daily else value:GetAttribute("Daily") == true,
		members = members,
		guests = guests,
		seconds = math.max(0, math.ceil((value:GetAttribute("EndsAt") or 0) - workspace:GetServerTimeNow())),
	}
end

local function refresh()
	if not view then
		return
	end
	local model = read()
	if model.kind == "none" then
		form.room = 0
	end
	view.render(model)
	if model.kind ~= shown then
		shown = model.kind
		me:SetAttribute("PartyForm", if shown == "form" then true else nil) -- the menu steps aside
		me:SetAttribute("Party", if shown == "none" then nil else shown)
		if shown == "form" then
			Kit.open(nil)
		end
		local selected = GuiService.SelectedObject
		if model.kind ~= "none" and UserInputService.PreferredInput == Enum.PreferredInput.Gamepad then
			GuiService.SelectedObject = view.focus()
		elseif selected and screen and selected:IsDescendantOf(screen) then
			GuiService.SelectedObject = nil
		end
	end
end

local function send(...: any)
	if os.clock() < wait then -- one press, one request
		return
	end
	wait = os.clock() + 0.35;
	(states:WaitForChild("Request") :: RemoteEvent):FireServer(...)
end

local actions: Ui.Actions = {
	pickMax = function(n)
		form.max = n
		refresh()
	end,
	pickAccess = function(access)
		form.access = access
		refresh()
	end,
	pickMode = function()
		local index = table.find(Modes.List, Modes.find(form.mode, true) or Modes.Endless) or 1
		local nextMode
		repeat -- what cannot be played here is not offered
			index = index % #Modes.List + 1
			nextMode = Modes.List[index]
		until not nextMode.unfinished or (if nextMode.id == "Story" then states:GetAttribute("Story") == true else studio)
		if studio then form.max = math.max(form.max, nextMode.from) end
		form.mode = nextMode.id
		if form.mode == "Story" and not chapters then
			(states:WaitForChild("Chapters") :: RemoteEvent):FireServer()
		end
		form.daily = false
		refresh()
	end,
	pickChapter = function()
		if chapters and #chapters > 0 then
			form.chapter = form.chapter % #chapters + 1
			refresh()
		end
	end,
	pickDaily = function()
		form.mode = "Endless"
		form.daily = not form.daily
		refresh()
	end,
	create = function()
		local picked = if form.mode == "Story" and chapters then chapters[form.chapter] else nil
		if Modes.find(form.mode, (studio and form.mode == "Monster") or picked ~= nil) then
			send("Create", form.max, form.access, form.daily, form.mode, if picked then picked.n else nil)
		end
	end,
	start = function()
		send("Start")
	end,
	leave = function()
		send("Leave")
	end,
	invite = function(id)
		if os.clock() >= wait then
			invited[id] = { state = "Open" }
			send("Invite", id)
			refresh()
		end
	end,
}

function PartyController.Start()
	states = ReplicatedStorage:WaitForChild("RoomState")
	local gui: ScreenGui = Ui.make("ScreenGui", { Name = "PartyUI", ResetOnSpawn = false, ZIndexBehavior = Enum.ZIndexBehavior.Sibling, ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets, DisplayOrder = 5 }, me:WaitForChild("PlayerGui"))
	screen, view = gui, require(Client:WaitForChild("PartyView")).new(gui, actions)
	for id in RoomConfig.Names do
		task.spawn(function()
			states:WaitForChild(RoomConfig.tag(id)).AttributeChanged:Connect(refresh)
			refresh()
		end)
	end
	(states:WaitForChild("Chapters") :: RemoteEvent).OnClientEvent:Connect(function(list: { any }, newest: number)
		chapters, form.chapter = list, 1
		for i, one in list do
			form.chapter = if one.n == newest then i else form.chapter
		end
		refresh()
	end);
	(states:WaitForChild("Notice") :: RemoteEvent).OnClientEvent:Connect(function(reason: string, room: number, host: string?)
		local text = PartyText.Notices[reason]
		if text and view then
			local line = text.line:gsub("%%s", function()
				return host or "The host"
			end):gsub("%%r", RoomConfig.Names[room] or "a capsule")
			view.notice(text.title, line, text.tone)
		end
	end);
	(states:WaitForChild("Invite") :: RemoteEvent).OnClientEvent:Connect(function(what: string, id: number, state: string, extra: any)
		if what ~= "State" or not view then
			return -- the rest is for InviteController
		end
		local reason = if state == "Refused" then extra else state
		if state == "Refused" then -- nothing was sent
			invited[id] = if extra == "Open" then { state = "Open" } elseif extra == "Off" then { state = "Off" } else nil
		else
			invited[id] = { state = state, again = if type(extra) == "number" then extra else nil }
		end
		local guest, words = Players:GetPlayerByUserId(id), OfficeText.Asked[reason]
		if words and reason ~= "Open" then
			view.notice(if reason == "Joined" then "GOOD NEWS" else "NO ANSWER YOU WANTED", (words:gsub("%%s", function()
				return if guest then guest.DisplayName else "They"
			end)), if reason == "Joined" then "Info" else "Refused")
		end
		refresh()
	end)
	Ui.freeMouse("PartyPointer", function()
		return shown ~= "none"
	end)
	while true do -- the clocks
		task.wait(0.25)
		if shown ~= "none" then
			refresh()
		end
	end
end

return PartyController
