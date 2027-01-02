--!strict
-- A found copy on the map: the thing itself, as it lies in a hand, turning slowly over the floor in a light of its rarity. What has no model
-- is a card with its picture. One in a locker is only a light behind its slits. GearFindService decides what lies where and who gets it. Nothing here changes the game.
local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Client = script.Parent.Parent
local Finds = require(ReplicatedStorage:WaitForChild("Run"):WaitForChild("GearFinds"))
local Gear = require(ReplicatedStorage:WaitForChild("Common"):WaitForChild("Gear"))
local GearShow = require(Client:WaitForChild("GearShow"))
local Icons = require(Client:WaitForChild("Icons"))
local Items = require(ReplicatedStorage.Common:WaitForChild("Items"))
local Kit = require(Client:WaitForChild("Kit"))
local Props = require(Client:WaitForChild("Props"))
local Sfx = require(Client:WaitForChild("Sfx"))
local Shop = require(ReplicatedStorage.Common:WaitForChild("Shop"))
local Ui = require(Client:WaitForChild("Ui"))

local GearFindController = {}

local SIZE, TURN, BOB = 1.7, 0.9, 0.18 -- of the model beside the one in a hand, radians a second, studs up and down

type Shown = { item: Props.Prop?, card: BillboardGui?, lamp: PointLight }
local shown: { [BasePart]: Shown } = {}

local function show(body: Instance)
	local row = Gear.get(body:GetAttribute("Copy"))
	if not body:IsA("BasePart") or not row or shown[body] then
		return
	end
	local color = Color3.new(1, 1, 1)
	for _, rarity in Items.Rarities do
		color = if rarity.id == row.rarity then rarity.color else color
	end
	local lamp = Ui.make("PointLight", { Name = "FindLamp", Color = color, Range = 13, Brightness = 1.6, Shadows = false }, body)
	local model, item, card = GearShow.Models[row.id], nil, nil
	if not body:GetAttribute("Stowed") and model and Props.has(model) then
		item = Props.make(model, SIZE, color)
		for _, piece in (item :: Props.Prop).pieces do
			piece.part.Parent = body -- it goes together with the find
		end
	elseif not body:GetAttribute("Stowed") then
		card = Ui.make("BillboardGui", { Name = "FindCard", Size = UDim2.fromScale(2.6, 2.6), LightInfluence = 0.3, MaxDistance = 140, AlwaysOnTop = false }, body)
		local plate = Ui.make("Frame", { Name = "Plate", Size = UDim2.fromScale(1, 1), BackgroundColor3 = Kit.IVORY, BorderSizePixel = 0 }, card)
		Ui.make("UICorner", { CornerRadius = UDim.new(0.12, 0) }, plate)
		Ui.make("UIStroke", { Color = color, Thickness = 4 }, plate)
		local thing = Shop.get(row.id)
		if thing then -- it was made for a screen, so the whole picture grows with the card
			local picture = Icons.goods(plate, thing, UDim2.fromScale(0.5, 0.5), 100)
			picture.Size = UDim2.fromScale(0.86, 0.86)
			for _, part in picture:GetDescendants() do
				if part:IsA("ImageLabel") and part.Size.X.Scale == 0 then
					part.Size = UDim2.fromScale(part.Size.X.Offset / 100, part.Size.Y.Offset / 100)
				end
			end
		end
	end
	shown[body] = { item = item, card = card, lamp = lamp }
end

local function hide(body: Instance)
	local one = shown[body :: BasePart]
	if not one then
		return
	end
	shown[body :: BasePart] = nil
	local row = Gear.get(body:GetAttribute("Copy"))
	if row and body:GetAttribute("By") then -- somebody took it
		Sfx.at((body :: BasePart).Position, Finds.Sounds[row.rarity], 0.7, 70)
	end
	for _, piece in if one.item then one.item.pieces else {} do
		piece.part:Destroy()
	end
	if one.card then
		one.card:Destroy()
	end
	one.lamp:Destroy()
end

local function step(now: number)
	local calm = Ui.calm()
	for body, one in shown do
		local up = if calm then 0 else math.sin(now * 1.6) * BOB
		if one.item then
			Props.put(one.item, CFrame.new(body.Position + Vector3.yAxis * up) * CFrame.Angles(0, if calm then 0 else now * TURN, 0))
		elseif one.card then
			one.card.StudsOffsetWorldSpace = Vector3.yAxis * up
		end
		one.lamp.Brightness = if calm then 1.6 else 1.6 + 0.7 * math.sin(now * 2.2)
	end
end

function GearFindController.Start()
	CollectionService:GetInstanceAddedSignal(Finds.Tag):Connect(show)
	CollectionService:GetInstanceRemovedSignal(Finds.Tag):Connect(hide)
	for _, body in CollectionService:GetTagged(Finds.Tag) do
		show(body)
	end
	while true do
		step(os.clock())
		task.wait(if next(shown) then 0.03 else 0.3)
	end
end

return GearFindController
