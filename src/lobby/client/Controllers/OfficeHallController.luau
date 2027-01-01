--!strict
-- Draws what belongs to people in the hall with the sixteen offices: their best finds with name and price, the plates over the doors, and
-- the lifts. Only what is near the camera exists. Who owns what comes from the attributes that OfficeService sets, nothing is asked for.
local HttpService = game:GetService("HttpService")
local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local ProximityPromptService = game:GetService("ProximityPromptService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Common = ReplicatedStorage:WaitForChild("Common")
local Items = require(Common:WaitForChild("Items")) :: any
local Levels = require(Common:WaitForChild("Levels")) :: any
local MutationLook = require(Common:WaitForChild("Client"):WaitForChild("MutationLook")) :: any
local Mutations = require(Common:WaitForChild("Mutations")) :: any
local Lobby = ReplicatedStorage:WaitForChild("Lobby")
local OfficeText = require(Lobby:WaitForChild("OfficeText"))
local Offices = require(Lobby:WaitForChild("Offices"))
local LootArt = require(ReplicatedStorage:WaitForChild("Run"):WaitForChild("LootArt")) :: any
local Client = script.Parent.Parent
local Hall = require(Client:WaitForChild("Hall"))
local ItemCard = require(Client:WaitForChild("ItemCard"))
local Kit = require(Client:WaitForChild("Kit"))
local Sfx = require(Client:WaitForChild("Sfx")) :: any
local Ui = require(Client:WaitForChild("Ui"))

local OfficeHallController = {}
local me = Players.LocalPlayer
local WORDS, CUT = OfficeText.Hall, Kit.CUT
local STEP, BUILDS = 0.15, 3 -- seconds between two looks, and how many finds are built in one
local DRESSED, SPARKLE, LAMPS = 10, 40, 3 -- finds with moving effects at once, within how many studs, and how many of them may shine

type Exhibit = { key: string, stand: BasePart, box: Folder, body: BasePart, odd: { string }, stop: (() -> ())?, at: Vector3 }
type Plate = { part: BasePart, key: string }
type Office = { n: number, folder: Instance, list: string?, level: any, places: { [number]: Offices.Shown }, shown: { [number]: Exhibit }, plate: Plate? }

local function owner(office: Office): Player?
	local id = office.folder:GetAttribute("Owner")
	return if type(id) == "number" then Players:GetPlayerByUserId(id) else nil
end

-- A thin board of our own, with paper on its +Z side.
local function board(name: string, at: CFrame, w: number, h: number, parent: Instance): (BasePart, Frame)
	local part = Instance.new("Part")
	part.Name, part.Size, part.CFrame, part.Transparency = name, Vector3.new(w, h, 0.04), at, 1
	part.Anchored, part.CanCollide, part.CanTouch, part.CanQuery, part.CastShadow = true, false, false, false, false
	local gui = Instance.new("SurfaceGui")
	gui.Face, gui.SizingMode, gui.PixelsPerStud = Enum.NormalId.Back, Enum.SurfaceGuiSizingMode.PixelsPerStud, 64
	gui.LightInfluence, gui.MaxDistance = 0.35, Offices.Far
	local paper = Ui.make("Frame", { Name = "Paper", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1 }, gui)
	gui.Parent, part.Parent = part, parent
	return part, paper
end

local function words(parent: Instance, text: string, x: number, y: number, w: number, h: number, color: Color3, font: Font): TextLabel
	return Ui.make("TextLabel", {
		Position = UDim2.fromScale(x, y), Size = UDim2.fromScale(w, h), BackgroundTransparency = 1, Text = text, TextColor3 = color, FontFace = font, TextScaled = true,
	}, parent)
end

-- Finds -----------------------------------------------------------------------------------------------------------------------------------
local function build(office: Office, stand: BasePart, one: Offices.Shown, key: string, parent: Instance): Exhibit?
	local spot, sign = stand:FindFirstChild("Item") :: Attachment?, stand:FindFirstChild("Sign") :: Attachment?
	if not spot or not sign then
		return nil
	end
	local odd = Mutations.clean(one.m)
	local known = ItemCard.kind(one.k)
	local body = LootArt.make(known, odd) :: BasePart
	MutationLook.paint(body, odd)
	local box = Instance.new("Folder")
	box.Name = "Find" .. one.s
	local model = Instance.new("Model")
	body.Parent, model.PrimaryPart, model.Parent = model, body, box
	local small = Offices.fit(body.Size, one.s)
	if small < 1 then
		model:ScaleTo(small)
	end
	body.CFrame = spot.WorldCFrame * CFrame.new(0, body.Size.Y / 2 + 0.02, 0) * CFrame.Angles(0, math.rad(20), 0) * MutationLook.pose(odd)
	local _, paper = board("Sign", sign.WorldCFrame * CFrame.new(0, -0.08, 0.06), 2.5, 0.86, box)
	paper.BackgroundColor3, paper.BackgroundTransparency = Color3.fromHex("FBF5E8"), 0
	Ui.make("UIStroke", { Color = CUT.Ink, Thickness = 3, BorderStrokePosition = Enum.BorderStrokePosition.Inner }, paper)
	local row, rarity = Items.Rows[one.k], Items.rarity(one.k)
	local name = if row then row.name elseif string.sub(one.k, 1, 6) == "Trophy" then "Trophy" else OfficeText.Stuff.Old
	words(paper, Mutations.title(name, odd), 0.05, 0.08, 0.9, 0.42, if rarity then Items.ink(rarity.color) else CUT.Ink, Kit.COMIC)
	words(paper, Kit.money(one.v), 0.05, 0.54, 0.62, 0.38, CUT.Pine, Kit.COMIC)
	for i = 1, if rarity then rarity.rank else 0 do -- steps of rarity, so that nobody has to tell the colours apart
		local pip = Ui.make("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.95, -(i - 1) * 9, 0.73, 0), Size = UDim2.fromOffset(7, 7), Rotation = 45, BackgroundColor3 = rarity.color:Lerp(CUT.Ink, 0.25) }, paper)
		pip.Name = "Pip"
	end
	box.Parent = parent
	return { key = key, stand = stand, box = box, body = body, odd = odd, stop = nil, at = spot.WorldPosition }
end

local function clear(office: Office, s: number)
	local one = office.shown[s]
	if one then
		office.shown[s] = nil
		if one.stop then
			one.stop()
		end
		one.box:Destroy()
	end
end

-- What should stand in this office. Read again only when something has changed.
local function read(office: Office)
	local who = owner(office)
	local list = who and who:GetAttribute("Shown")
	local level = who and who:GetAttribute("Level")
	if office.list == list and office.level == level then
		return
	end
	office.list, office.level = list, level
	local ok, raw = false, nil :: any
	if type(list) == "string" then
		ok, raw = pcall(HttpService.JSONDecode, HttpService, list)
	end
	office.places = Offices.place(if ok then raw else nil, Offices.stands(level))
end

-- The plate over the door -----------------------------------------------------------------------------------------------------------------
local function plate(office: Office, far: (Vector3) -> number, parent: Instance)
	local holder = office.folder:FindFirstChild("Plate") :: BasePart?
	local spot = holder and holder:FindFirstChild("Text") :: Attachment?
	local now = office.plate
	local away = if spot then far(spot.WorldPosition) else math.huge
	if not spot or away > Offices.Far or (not now and away > Offices.Near) then
		if now then
			now.part:Destroy()
			office.plate = nil
		end
		return
	end
	local who, likes = owner(office), office.folder:GetAttribute("Likes")
	local level, stars = if who then who:GetAttribute("Level") or 1 else 0, if who then who:GetAttribute("Stars") or 0 else 0
	local key = `{if who then who.DisplayName else ""}|{level}|{stars}|{likes}`
	if now and now.key == key then
		return
	elseif now then
		now.part:Destroy()
	end
	local part, paper = board("PlateText", spot.WorldCFrame, 7.5, 1.3, parent)
	if who then
		local rank = Levels.Ranks[Levels.rank(level)]
		words(paper, who.DisplayName, 0.03, 0.04, 0.94, 0.52, CUT.Ink, Kit.COMIC)
		words(paper, `{rank.name:upper()}  ·  {WORDS.Level:format(level)}{if stars > 0 then " +" .. stars else ""}`, 0.03, 0.6, 0.6, 0.34, CUT.Red, Kit.COMIC)
		local loved = if not likes or likes == 0 then WORDS.LikesNone elseif likes == 1 then WORDS.LikesOne else WORDS.Likes:format(likes)
		words(paper, loved, 0.66, 0.6, 0.31, 0.34, CUT.Pine, Kit.COMIC)
	else
		words(paper, WORDS.Number:format(office.n), 0.05, 0.06, 0.9, 0.5, CUT.Ink, Kit.COMIC)
		words(paper, WORDS.Empty, 0.05, 0.6, 0.9, 0.34, CUT.Grey:Lerp(CUT.Ink, 0.4), Kit.COMIC)
	end
	office.plate = { part = part, key = key }
end

-- Nobody can like themselves or an empty room. The server checks it again.
local function stamp(office: Office)
	local spot = office.folder:FindFirstChild("LikeSpot")
	local prompt = spot and spot:FindFirstChild("Like", true)
	if prompt and prompt:IsA("ProximityPrompt") then
		local who = owner(office)
		prompt.Enabled = who ~= nil and who ~= me
		prompt.ObjectText = if who then WORDS.LikeAt:format(who.DisplayName) else WORDS.LikeEmpty
	end
end

-- Lifts ----------------------------------------------------------------------------------------------------------------------------------
-- Every device moves its own cars by the server's clock, and carries only its own character. So nobody jitters.
local function startLift(folder: Instance): () -> ()
	local height: number? = nil
	folder:GetAttributeChangedSignal("Since"):Connect(function()
		local car = folder:FindFirstChild("Car") :: BasePart?
		if not car or (folder:GetAttribute("Since") or 0) <= 0 then
			return
		end
		Sfx.at(car.Position, "DeeperLift", 0.25, 60)
		task.delay(Offices.Ride, function()
			if car.Parent then
				Sfx.at(car.Position, "LiftBell", 0.4, 60)
			end
		end)
	end)
	return function()
		local car, home = folder:FindFirstChild("Car") :: BasePart?, folder:GetAttribute("Home")
		if not car or typeof(home) ~= "CFrame" then
			height = nil
			return
		end
		local now = (folder:GetAttribute("Rise") or 0) * Offices.ride(folder:GetAttribute("Up") == true, folder:GetAttribute("Since") or 0, workspace:GetServerTimeNow())
		local by = now - (height or now)
		height = now
		if math.abs(car.Position.Y - (home.Position.Y + now)) < 0.001 and by == 0 then
			car.CanCollide = true
			return
		end
		local character = me.Character
		local root = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
		local top = car.Position.Y + car.Size.Y / 2
		car.CFrame = home + Vector3.yAxis * now
		car.CanCollide = true
		if root then
			local way = root.Position - car.Position
			if math.abs(way.X) < car.Size.X / 2 + 0.6 and math.abs(way.Z) < car.Size.Z / 2 + 0.6 then
				if root.Position.Y > top then
					if root.Position.Y < top + 5 and not root.Anchored then
						root.CFrame += Vector3.yAxis * by
					end
				else
					car.CanCollide = false -- somebody stands under it. It comes down around them instead of on them
				end
			end
		end
	end
end

-- The two buttons ------------------------------------------------------------------------------------------------------------------------
local function buttons(): (boolean) -> ()
	local gui = Hall.layer()
	local row = Ui.make("Frame", { Name = "Ways", AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -62), Size = UDim2.fromOffset(330, 54), BackgroundTransparency = 1, Visible = false }, gui)
	Ui.fit(gui, row, 420, 330, 8, 0)
	local home = Kit.press(row, WORDS.Home, 4, 2, 156, 48, CUT.Sun, CUT.Ink, 21, function()
		Hall.go("Home")
	end, nil, -1)
	local back = Kit.press(row, WORDS.Back, 170, 2, 156, 48, CUT.Leaf, CUT.Ink, 19, function()
		Hall.go("Leave")
	end, nil, 1)
	home.key.Name, back.key.Name = "Home", "Back"
	return function(on)
		row.Visible = on and me:GetAttribute("OfficeScreen") == nil and not me:GetAttribute("PartyForm")
	end
end

function OfficeHallController.Start()
	if not Hall.open() then
		return
	end
	local hall = workspace:WaitForChild("OfficeHall")
	local offices: { Office } = {}
	for n = 1, Offices.Count do
		offices[n] = { n = n, folder = hall:WaitForChild("Office" .. n), list = nil, level = nil, places = {}, shown = {}, plate = nil }
	end
	local drawn = Instance.new("Folder")
	drawn.Name, drawn.Parent = "OfficeFinds", workspace
	local lifts = {}
	for _, name in { "LiftL", "LiftR" } do
		local folder = hall:FindFirstChild(name)
		if folder then
			table.insert(lifts, startLift(folder))
		end
	end
	local ways = buttons()
	ProximityPromptService.PromptTriggered:Connect(function(prompt, who)
		if who ~= me then
			return
		elseif prompt.Name == "OfficeEnter" then
			Hall.go("Home")
		elseif prompt.Name == "OfficeExit" then
			Hall.go("Leave")
		end
	end);
	(ReplicatedStorage:WaitForChild("Office"):WaitForChild("News") :: RemoteEvent).OnClientEvent:Connect(function(what: string, which: string, more: any)
		if what ~= "Hall" then
			return
		elseif which == "Moved" or which == "Thanks" or which == "Got" then
			Hall.say((WORDS :: any)[which]:format(more), true)
			Sfx.play("OfferChime", 0.4)
		else
			Hall.say((OfficeText.Reasons :: any)[which] or OfficeText.Stuff.Failed, false)
		end
	end)

	local inside, outdoors = false, Lighting.Ambient
	RunService.PreSimulation:Connect(function()
		if inside then
			for _, move in lifts do
				move()
			end
		end
	end)
	while true do
		task.wait(STEP)
		local camera = workspace.CurrentCamera
		local eye = if camera then camera.CFrame.Position else Vector3.zero
		local now = camera ~= nil and Offices.inside(eye)
		if now ~= inside then
			inside = now
			if inside then
				outdoors, Lighting.Ambient = Lighting.Ambient, Offices.Ambient
			else
				Lighting.Ambient = outdoors
				for _, office in offices do
					for s in table.clone(office.shown) do
						clear(office, s)
					end
					if office.plate then
						office.plate.part:Destroy()
						office.plate = nil
					end
				end
			end
		end
		ways(inside)
		if not inside then
			continue
		end
		local function far(at: Vector3): number
			return (at - eye).Magnitude
		end
		local wanted: { { office: Office, stand: BasePart, one: Offices.Shown, key: string, far: number } } = {}
		local odd: { { one: Exhibit, far: number } } = {}
		for _, office in offices do
			read(office)
			stamp(office)
			plate(office, far, drawn)
			for s in table.clone(office.shown) do
				local one = office.shown[s]
				local place = office.places[s]
				local key = if place then `{place.k}|{place.v}|{table.concat(place.m or {}, ",")}` else ""
				if key ~= one.key or not one.stand:IsDescendantOf(workspace) or far(one.at) > Offices.Far then
					clear(office, s)
				elseif #one.odd > 0 then
					table.insert(odd, { one = one, far = far(one.at) })
				end
			end
			for s, place in office.places do
				if not office.shown[s] then
					local stand = office.folder:FindFirstChild("Stand" .. s) :: BasePart?
					local away = if stand then far(stand.Position) else math.huge
					if stand and away < Offices.Near then
						table.insert(wanted, { office = office, stand = stand, one = place, key = `{place.k}|{place.v}|{table.concat(place.m or {}, ",")}`, far = away })
					end
				end
			end
		end
		table.sort(wanted, function(a, b)
			return a.far < b.far
		end)
		for i = 1, math.min(BUILDS, #wanted) do
			local w = wanted[i]
			local ok, new = pcall(build, w.office, w.stand, w.one, w.key, drawn)
			if ok and new then
				w.office.shown[w.one.s] = new
			elseif not ok then
				warn("[OfficeHallController]", w.one.k, "cannot be shown:", new)
				w.office.places[w.one.s] = nil -- not again until the list changes
			end
		end
		-- Effects only on the nearest ones. A stretch in between, so that nothing flickers on and off on the border.
		table.sort(odd, function(a, b)
			return a.far < b.far
		end)
		local lit = 0
		for i, entry in odd do
			local one = entry.one
			if one.stop and (i > DRESSED + 3 or entry.far > SPARKLE + 8) then
				one.stop()
				one.stop = nil
			elseif not one.stop and i <= DRESSED and entry.far < SPARKLE then
				one.stop = MutationLook.dress(one.body, one.odd, { light = lit < LAMPS, glow = 0.3, float = true })
			end
			if one.stop then
				lit += 1
			end
		end
	end
end

return OfficeHallController
