--!strict
-- Obeys the settings that belong to no screen, in the lobby and in runs: brightness, mouse speed, bloom, trails of others. It also writes the
-- titles from the shop over the heads and starts the footprints and confetti. Works when an attribute, a head or an effect is missing. Start it once: Obey.start("Run").
-- For everything else: Obey.look().particles, and Obey.follow({ "Graphics" }, update).
local CollectionService = game:GetService("CollectionService")
local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local Common = ReplicatedStorage:WaitForChild("Common")
local DecorShow = require(Common:WaitForChild("Client"):WaitForChild("DecorShow"))
local FlairShow = require(Common:WaitForChild("Client"):WaitForChild("FlairShow"))
local Settings = require(Common:WaitForChild("Settings"))
local Levels = require(Common:WaitForChild("Levels"))
local Shop = require(Common:WaitForChild("Shop"))
local Ui = require(script.Parent:WaitForChild("Ui"))

local Obey = {}
local me = Players.LocalPlayer
local REACH = 45 -- how far away a title can be read, in studs

-- What the graphics level switches on this device, and its name. See Settings.Graphics.
local looked: { any } = { -math.huge } -- asked for often, so the answer is kept for a second
function Obey.look(): (Settings.Look, string)
	local chosen = if me then Settings.of(me, "Graphics") else "Auto"
	if os.clock() - looked[1] < 1 and looked[2] == chosen then
		return looked[3], looked[4]
	end
	local saved = 0
	pcall(function()
		saved = (UserSettings() :: any):GetService("UserGameSettings").SavedQualityLevel.Value
	end)
	local look, name = Settings.look(chosen, UserInputService.TouchEnabled, saved)
	looked = { os.clock(), chosen, look, name }
	return look, name
end

-- Runs update now and whenever one of these settings changes.
function Obey.follow(ids: { string }, update: () -> ())
	for _, id in ids do
		me:GetAttributeChangedSignal("Set" .. id):Connect(update)
	end
	update()
end

local function brightness()
	local own = Instance.new("ColorCorrectionEffect")
	own.Name, own.Parent = "OwnBrightness", Lighting
	Obey.follow({ "Bright" }, function()
		own.Brightness = (Settings.of(me, "Bright") - 100) / 100 * 0.12
	end)
end

-- Only effects that cost time and tell nothing. Colours stay, because the game speaks with them.
local function effects()
	local wanted: { [PostEffect]: boolean } = {}
	local allowed = true
	local function add(item: Instance)
		if wanted[item :: any] ~= nil or not (item:IsA("BloomEffect") or item:IsA("DepthOfFieldEffect") or item:IsA("SunRaysEffect")) then
			return
		end
		wanted[item] = item.Enabled
		item:GetPropertyChangedSignal("Enabled"):Connect(function()
			if allowed then
				wanted[item] = item.Enabled
			elseif item.Enabled then
				wanted[item], item.Enabled = true, false
			end
		end)
		item.Enabled = allowed and item.Enabled
	end
	Lighting.ChildAdded:Connect(add)
	Lighting.ChildRemoved:Connect(function(item)
		wanted[item :: any] = nil
	end)
	for _, item in Lighting:GetChildren() do
		add(item)
	end
	Obey.follow({ "Graphics" }, function()
		local post = Obey.look().post
		if post == allowed then
			return
		end
		if post then
			allowed = true
			for item, on in wanted do
				item.Enabled = on
			end
		else
			local before = table.clone(wanted)
			allowed = false
			for item in before do
				item.Enabled = false
			end
		end
	end)
end

local function trails()
	local function one(item: Instance)
		if item:IsA("Trail") then
			item.Enabled = item:GetAttribute("Owner") == me.UserId or Settings.of(me, "Trails")
		end
	end
	CollectionService:GetInstanceAddedSignal("StyleTrail"):Connect(function(item)
		task.defer(one, item) -- the owner arrives together with it
	end)
	Obey.follow({ "Trails" }, function()
		for _, item in CollectionService:GetTagged("StyleTrail") do
			one(item)
		end
	end)
end

-- Never through a wall. Your own only in the lobby (Thac, 1 January 2027): in a run it would float in front of your own eyes.
local function titles(own: boolean)
	local function put(player: Player)
		local head = player.Character and player.Character:FindFirstChild("Head")
		if not head then
			return
		end
		local old = head:FindFirstChild("StyleTitle")
		if old then
			old:Destroy()
		end
		local item = Shop.get(player:GetAttribute("EquipTitle"))
		local level = if own then player:GetAttribute("Level") else nil -- in a run only the title
		local words = item and item.words
		if not words and not level then
			return
		end
		local tag = Ui.make("BillboardGui", { Name = "StyleTitle", Adornee = head, Size = UDim2.fromScale(7, if level then 1.3 else 0.8), StudsOffsetWorldSpace = Vector3.new(0, 3, 0), MaxDistance = REACH, LightInfluence = 0, ResetOnSpawn = false }, head)
		local function line(text: string, color: string, y: number, high: number)
			local label = Ui.make("TextLabel", { Position = UDim2.fromScale(0, y), Size = UDim2.fromScale(1, high), BackgroundTransparency = 1, Text = text, TextScaled = true, TextColor3 = Color3.fromHex(color), FontFace = Font.new("rbxasset://fonts/families/FredokaOne.json") }, tag)
			Ui.make("UIStroke", { Color = Color3.fromHex("14181C"), Thickness = 2 }, label)
		end
		if item and words then
			line(words, item.color or "FFFFFF", 0, if level then 0.6 else 1)
		end
		if level then
			local stars = player:GetAttribute("Stars") or 0
			local color = "D9DCE0"
			for _, rank in Levels.Ranks do
				color = if rank.id == player:GetAttribute("Rank") then rank.color else color
			end
			line(if stars > 0 then `{level} + {stars} ★` else `LEVEL {level}`, color, 0.62, 0.38)
		end
	end
	local function meet(player: Player)
		if player == me and not own then
			return
		end
		local function body(character: Model)
			character.ChildAdded:Connect(function(child) -- also when it streams in again
				if child.Name == "Head" then
					task.defer(put, player)
				end
			end)
			put(player)
		end
		player.CharacterAdded:Connect(body)
		for _, name in { "EquipTitle", "Level", "Stars", "Rank" } do
			player:GetAttributeChangedSignal(name):Connect(function()
				put(player)
			end)
		end
		if player.Character then
			body(player.Character)
		end
	end
	Players.PlayerAdded:Connect(meet)
	for _, player in Players:GetPlayers() do
		meet(player)
	end
end

local started = false
-- Nothing hunts anybody in the lobby, so everybody walks as fast as they like. In a run the rules decide, see GaitController.
function Obey.pace()
	local function put()
		local humanoid = me.Character and me.Character:FindFirstChildOfClass("Humanoid")
		if humanoid then
			humanoid.WalkSpeed = Settings.of(me, "Pace")
		end
	end
	me.CharacterAdded:Connect(function(character)
		if character:WaitForChild("Humanoid", 10) then
			put()
		end
	end)
	Obey.follow({ "Pace" }, put)
end

function Obey.start(place: "Lobby" | "Run")
	if started then
		return
	end
	started = true
	brightness()
	effects()
	trails()
	titles(place == "Lobby")
	FlairShow.start(place, { share = function()
		return Obey.look().particles
	end, calm = Ui.calm })
	DecorShow.start(place, { calm = Ui.calm })
	Obey.follow({ "Mouse" }, function()
		UserInputService.MouseDeltaSensitivity = Settings.of(me, "Mouse") / 100
	end)
	if place == "Lobby" then -- in a run the sun would shine into every room without them
		Obey.follow({ "Graphics" }, function()
			Lighting.GlobalShadows = Obey.look().lamps ~= "None"
		end)
	end
end

return Obey
