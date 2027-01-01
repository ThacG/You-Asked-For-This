--!strict
-- Draws what the server sends at the moment it is needed, see Common.Notes on the server: lines somebody says, sheets to read, sounds, and
-- things that fly past the window. It knows no words of its own beyond its buttons. Runs and the lobby both use it.
local CollectionService = game:GetService("CollectionService")
local ContentProvider = game:GetService("ContentProvider")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Client = script.Parent.Parent
local Art = require(ReplicatedStorage:WaitForChild("Common"):WaitForChild("Art"))
local Rows = require(ReplicatedStorage:WaitForChild("Common"):WaitForChild("Rows"))
local Kit = require(Client:WaitForChild("Kit")) :: any
local Sfx = require(Client:WaitForChild("Sfx")) :: any
local Ui = require(Client:WaitForChild("Ui")) :: any

local NoteController = {}

local make, CUT = Ui.make, Kit.CUT
local CENTER = Enum.TextXAlignment.Center
local WAITING = 6 -- lines and sheets that may wait for their turn

-- Lines -----------------------------------------------------------------------------------------------------------------------------------
-- One after the other at the lower edge, whoever says them and wherever they come from.
local function speech(): (any) -> ()
	local gui = Kit.gui("NoteLines", 28)
	local home = UDim2.new(0.5, 0, 1, -110) -- above the pockets, and above the buttons of a phone
	local strip = make("Frame", { Name = "Line", AnchorPoint = Vector2.new(0.5, 1), Position = home, Size = UDim2.fromOffset(520, 62), BackgroundTransparency = 1, Visible = false }, gui)
	Kit.fit(gui, strip)
	Kit.piece(strip, "Paper", 0, 0, 520, 62, CUT.White, 0, 2, 4)
	local sign = Kit.piece(strip, "Scrap", 14, -14, 150, 26, CUT.Plum, -2, 2, 3)
	local name = Kit.text(sign.face, "", 0, 0, 150, 26, 15, CUT.White, CENTER, Kit.COMIC)
	local words = Kit.text(strip, "", 18, 12, 484, 44, 20, CUT.Ink, CENTER, Kit.PLAIN)
	words.TextWrapped, words.TextTruncate = true, Enum.TextTruncate.None
	local queue, running = {}, false
	return function(note)
		if #queue >= WAITING then
			return
		end
		table.insert(queue, note)
		if running then
			return
		end
		running = true
		task.spawn(function()
			while queue[1] do
				local now = table.remove(queue, 1)
				local text = tostring(now.text or "")
				words.Text, words.TextSize = text, Kit.size(text, 480, 21, 2)
				sign.base.Visible = now.name ~= nil
				name.Text = tostring(now.name or ""):upper()
				name.TextSize = Kit.size(name.Text, 140, 16)
				Ui.show(strip, home, true, Vector2.new(0, 12))
				task.wait(math.clamp(tonumber(now.seconds) or 1.6 + #text * 0.06, 1, 12))
				Ui.show(strip, home, false, Vector2.zero)
				task.wait(0.15)
			end
			running = false
		end)
	end
end

-- Sheets ----------------------------------------------------------------------------------------------------------------------------------
-- A piece of paper in the middle. It closes with its button, with B, and by itself after a while, because somebody may be running away.
local function sheets(): (any) -> ()
	local gui = Kit.gui("NoteSheet", 27)
	local home, beside = UDim2.fromScale(0.5, 0.46), UDim2.fromScale(0.17, 0.52) -- note.beside: something in the middle has to stay free
	local sheet = make("Frame", { Name = "Sheet", AnchorPoint = Vector2.new(0.5, 0.5), Position = home, Size = UDim2.fromOffset(440, 292), BackgroundTransparency = 1, Visible = false }, gui)
	local scale = make("UIScale", {}, sheet)
	Kit.piece(sheet, "Paper", 0, 0, 440, 228, CUT.White, -1, 3, 6)
	local title = Kit.marker(sheet, "", 110, -12, 220, 34, 20)
	local words = Kit.text(sheet, "", 30, 32, 380, 176, 24, CUT.Ink, CENTER, Kit.HAND)
	words.TextWrapped, words.TextTruncate, words.RichText = true, Enum.TextTruncate.None, true
	local drawn = make("ImageLabel", { Name = "Drawn", Position = UDim2.fromOffset(24, 20), Size = UDim2.fromOffset(188, 188), BackgroundTransparency = 1, Rotation = -2, ZIndex = words.ZIndex, Visible = false }, sheet) -- note.picture: its words stand beside it
	local queue: { any } = {}
	local now: any, turned, place = nil, false, home
	local turn: any
	local draw: () -> ()
	-- On a phone a sheet beside the middle goes between the clock and the pockets, in full and a little smaller.
	local function fit()
		local room = gui.AbsoluteSize
		scale.Scale = math.max(0.4, math.min(room.X / 830, room.Y / 345, math.clamp(room.Y / 660, 1, 1.5) * Ui.text()))
		place = if now and now.beside then beside else home
		if now and now.beside and room.Y < 440 then
			scale.Scale = math.min(scale.Scale, room.Y * 0.63 / 292)
			place = UDim2.fromOffset(10 + 220 * scale.Scale, 76 + 146 * scale.Scale)
		elseif now and now.beside then
			place = UDim2.new(0, math.max(beside.X.Scale * room.X, 14 + 220 * scale.Scale), beside.Y.Scale, 0)
		end
		if sheet.Visible then
			sheet.Position = place
		end
	end
	local function nextOne()
		now, turned = table.remove(queue, 1), false
		draw()
		if now then
			local mine = now
			task.delay(math.clamp(tonumber(now.seconds) or 14, 3, 60), function()
				if now == mine then
					nextOne()
				end
			end)
		end
	end
	local shut = Kit.press(sheet, "GOT IT", 232, 238, 190, 48, CUT.Leaf, CUT.Ink, 22, function()
		nextOne()
	end)
	turn = Kit.press(sheet, "TURN OVER", 18, 238, 190, 48, CUT.Sun, CUT.Ink, 20, function()
		turned = not turned
		draw()
	end)
	draw = function()
		if now then
			local text = tostring(if turned then now.back else now.text or "")
			local art = if type(now.picture) == "string" and not turned then now.picture else nil
			drawn.Image, drawn.Visible = art or "", art ~= nil
			words.Position, words.Size = UDim2.fromOffset(if art then 222 else 30, 32), UDim2.fromOffset(if art then 196 else 380, 176)
			words.Text, words.TextSize = text, Kit.size((string.gsub(text, "<[^>]+>", "")), if art then 190 else 370, 26, 5)
			title.Text = tostring(now.title or "")
			;(title.Parent :: GuiObject).Visible = now.title ~= nil
			turn.base.Visible = now.back ~= nil
			fit()
		end
		if sheet.Visible ~= (now ~= nil) then
			Ui.show(sheet, place, now ~= nil, Vector2.new(0, 16))
		end
	end
	Kit.keys(gui, sheet, { [Enum.KeyCode.ButtonB] = nextOne }, 2400)
	Ui.sized(gui, fit)
	local whole = make("TextButton", { Name = "Whole", Size = UDim2.fromOffset(440, 228), BackgroundTransparency = 1, Text = "", AutoButtonColor = false, Selectable = false, ZIndex = 20 }, sheet)
	whole.Activated:Connect(function(input: InputObject) -- a thumb may hit the paper anywhere, its buttons are small on a phone
		if input.UserInputType ~= Enum.UserInputType.Touch then
			return
		elseif now and now.back and not turned then
			turned = true
			draw()
		else
			nextOne()
		end
	end)
	task.spawn(function() -- or the words of the first one stand there without their paper
		ContentProvider:PreloadAsync({ gui })
	end)
	Ui.focus(sheet, function()
		return shut.key
	end)
	Ui.freeMouse("NoteSheetPointer", function()
		return sheet.Visible
	end)
	return function(note)
		if #queue < WAITING then
			table.insert(queue, note)
			if not now then
				nextOne()
			end
		end
	end
end

-- Sounds ----------------------------------------------------------------------------------------------------------------------------------
local humming: { [Instance]: { Instance } } = {}

local function quiet(part: Instance)
	for _, item in humming[part] or {} do
		item:Destroy()
	end
	humming[part] = nil
end

local function hum(part: Instance)
	local sound = part:GetAttribute("Sound")
	if humming[part] or type(sound) ~= "string" or not part:IsA("BasePart") then
		return
	end
	local voice, player, wire = Instance.new("AudioEmitter"), Instance.new("AudioPlayer"), Instance.new("Wire")
	local far = (part:GetAttribute("Far") or 60) :: number
	voice:SetDistanceAttenuation({ [0] = 1, [far * 0.2] = 0.75, [far] = 0 })
	player.Volume, player.Looping = ((part:GetAttribute("Loud") or 0.5) :: number) * Sfx.share("Effects"), true
	Art.hear(player, sound)
	wire.SourceInstance, wire.TargetInstance, wire.Parent = player, voice, player
	voice.Parent, player.Parent = part, part
	player:Play()
	local since = part:GetAttribute("Since") -- several loops of one length that have to keep time with each other
	if type(since) == "number" then
		task.spawn(function()
			while not player.IsReady and player.Parent do
				task.wait(0.1)
			end
			if player.TimeLength > 0 then
				player.TimePosition = (workspace:GetServerTimeNow() - since) % player.TimeLength
			end
		end)
	end
	humming[part] = { voice, player }
end

-- Doors that stand open for some players only -----------------------------------------------------------------------------------------------
-- Every device turns its own copy. The server's stays shut, and so does everybody else's.
local hinged: { [Instance]: RBXScriptConnection } = {}

local function unhinge(door: Instance) -- also when it is too far away to be there
	if hinged[door] then
		hinged[door]:Disconnect()
		hinged[door] = nil
	end
end

local function hinge(door: Instance)
	local key, me = door:GetAttribute("Key"), Players.LocalPlayer
	if type(key) ~= "string" or not door:IsA("PVInstance") or not me or hinged[door] then
		return
	end
	local shut, open = door:GetPivot(), false
	local function look()
		if (me:GetAttribute(key) ~= nil) ~= open and door.Parent then
			open = not open
			door:PivotTo(if open then shut * CFrame.Angles(0, math.rad((door:GetAttribute("Swing") or 100) :: number), 0) else shut)
			for _, item in door:GetDescendants() do -- nobody knocks at an open door
				if item:IsA("ProximityPrompt") then
					item.Enabled = not open
				end
			end
		end
	end
	hinged[door] = me:GetAttributeChangedSignal(key):Connect(look)
	look()
end

-- What flies past ---------------------------------------------------------------------------------------------------------------------------
local function pass(note: any)
	local from, to = note.from, note.to
	if typeof(from) ~= "CFrame" or typeof(to) ~= "CFrame" then
		return
	end
	local home = Instance.new("Model")
	home.Name = "Passing"
	local arms: { { part: BasePart, at: CFrame, shoulder: CFrame } } = {}
	local pivot = if typeof(note.pivot) == "CFrame" then note.pivot else nil
	for _, list in { note.models or {}, note.people or {} } do
		for _, original in list do
			if typeof(original) ~= "Instance" or not original:IsA("Model") then
				continue
			end
			local could = original.Archivable
			original.Archivable = true
			local copy = original:Clone()
			original.Archivable = could
			pivot = pivot or original:GetPivot()
			for _, item in copy:GetDescendants() do
				if item:IsA("BasePart") then
					item.Anchored, item.CanCollide, item.CanTouch, item.CanQuery, item.CastShadow = true, false, false, false, false
				elseif item:IsA("LuaSourceContainer") or item:IsA("ProximityPrompt") or item:IsA("AudioPlayer") or item:IsA("Humanoid") or item:IsA("Light") or item:IsA("BillboardGui") then
					item:Destroy()
				end
			end
			copy.Parent = home
			local upper = if list == note.people then copy:FindFirstChild("RightUpperArm") :: BasePart? else nil
			for _, name in if upper then { "RightUpperArm", "RightLowerArm", "RightHand" } else {} do
				local part = copy:FindFirstChild(name) :: BasePart?
				if part then
					table.insert(arms, { part = part, at = part.CFrame, shoulder = (upper :: BasePart).CFrame * CFrame.new(0, (upper :: BasePart).Size.Y / 2, 0) })
				end
			end
		end
	end
	if not pivot then
		home:Destroy()
		return
	end
	home.WorldPivot = pivot
	home.Parent = workspace
	local lasts, began = math.clamp(tonumber(note.seconds) or 5, 1, 15), os.clock()
	local link: RBXScriptConnection
	link = RunService.PreRender:Connect(function()
		local t = (os.clock() - began) / lasts
		if t >= 1 or not home.Parent then
			link:Disconnect()
			home:Destroy()
			return
		end
		local at = from:Lerp(to, t)
		home:PivotTo(at)
		local moved = at * pivot:Inverse()
		local swing = CFrame.Angles(0, 0, math.rad(150) + math.sin(os.clock() * 9) * 0.35)
		for _, arm in arms do
			arm.part.CFrame = moved * arm.shoulder * swing * arm.shoulder:Inverse() * arm.at
		end
	end)
end

function NoteController.Start()
	Rows.watch()
	CollectionService:GetInstanceAddedSignal("Humming"):Connect(hum)
	CollectionService:GetInstanceRemovedSignal("Humming"):Connect(quiet)
	for _, part in CollectionService:GetTagged("Humming") do
		hum(part)
	end
	CollectionService:GetInstanceAddedSignal("OwnDoor"):Connect(hinge)
	CollectionService:GetInstanceRemovedSignal("OwnDoor"):Connect(unhinge)
	for _, door in CollectionService:GetTagged("OwnDoor") do
		hinge(door)
	end
	local line, paper = speech(), sheets()
	local acts: { [string]: (any) -> () } = {
		Line = line, Paper = paper, Pass = pass,
		Sound = function(note)
			if type(note.sound) ~= "string" then
				return
			elseif typeof(note.at) == "Vector3" then
				Sfx.at(note.at, note.sound, tonumber(note.loud) or 0.5, tonumber(note.far) or 60, tonumber(note.speed))
			else
				Sfx.play(note.sound, tonumber(note.loud) or 0.5, tonumber(note.speed))
			end
		end,
	}
	local remote = ReplicatedStorage:WaitForChild("Notes") :: RemoteEvent
	remote.OnClientEvent:Connect(function(note: any)
		local act = if type(note) == "table" then acts[note.kind] else nil
		if act then
			act(note)
		end
	end)
end

return NoteController
