--!strict
-- One thing on a card of white paper: the model itself, its price on a strip in the colour of its rarity, a dot for every step of rarity and
-- every mutation, a padlock. Used by MY STUFF, the buyer and the index. After assets/previews/ui/Concept_Stuff_A.png.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Client = script.Parent
local Common = ReplicatedStorage:WaitForChild("Common")
local Items = require(Common:WaitForChild("Items")) :: any
local Mutations = require(Common:WaitForChild("Mutations")) :: any
local MutationLook = require(Common:WaitForChild("Client"):WaitForChild("MutationLook")) :: any
local Icons = require(Client:WaitForChild("Icons"))
local Kit = require(Client:WaitForChild("Kit"))
local Ui = require(Client:WaitForChild("Ui"))
local Run = ReplicatedStorage:WaitForChild("Run")
local LootArt = require(Run:WaitForChild("LootArt")) :: any
local RunConfig = require(Run:WaitForChild("RunConfig")) :: any

local ItemCard = {}
local make, CUT = Ui.make, Kit.CUT
local CENTER = Enum.TextXAlignment.Center

-- A kind from an older version of the game still has a price, but maybe no model any more.
function ItemCard.kind(kind: string): string
	return if RunConfig.Loot[kind] then kind else "Parcel"
end

-- The colour of a rarity as paper: strong enough for a strip, pale enough for dark words on it.
function ItemCard.paper(kind: string): Color3
	local rarity = Items.rarity(kind)
	return if rarity then rarity.color else CUT.Grey
end

-- $5.4M where there is no room for all of it.
function ItemCard.price(amount: number): string
	return if amount >= 1e6 then string.format("$%.1fM", amount / 1e6) elseif amount >= 1e5 then `${amount // 1000}K` else Kit.money(amount)
end

function ItemCard.window(parent: Instance, x: number, y: number, w: number, h: number): ViewportFrame
	return make("ViewportFrame", {
		Name = "Picture", Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(w, h), BackgroundTransparency = 1,
		Ambient = Color3.fromHex("D2D2D2"), LightColor = Color3.new(1, 1, 1), LightDirection = Vector3.new(-1, -1.4, -0.8),
	}, parent)
end

-- Puts the thing itself into a window. near: above 1 it fills more of it. dark: only its outline, for what nobody has found yet.
function ItemCard.fill(view: ViewportFrame, kind: string?, mutations: { string }?, near: number?, dark: boolean?)
	view:ClearAllChildren()
	if not kind then
		return
	end
	local known, odd = ItemCard.kind(kind), Mutations.clean(mutations)
	local item = LootArt.make(known, odd) :: BasePart
	MutationLook.paint(item, odd)
	item:PivotTo(CFrame.Angles(0, math.rad(35), 0) * MutationLook.pose(odd))
	item.Parent = view
	local room = view.Size.X.Offset / math.max(1, view.Size.Y.Offset)
	local large = math.clamp(LootArt.scale(known, odd), 0.7, 1.15)
	local far = item.Size.Magnitude * 1.62 / large / (near or 1) / math.min(1, math.max(0.7, room))
	local camera = Instance.new("Camera")
	camera.FieldOfView = 30
	camera.CFrame = CFrame.lookAt(Vector3.new(0, 0.45, 1) * far, Vector3.zero)
	camera.Parent, view.CurrentCamera = view, camera
	view.ImageColor3 = if dark then Color3.new() else Color3.new(1, 1, 1)
end

export type Look = { picked: boolean?, chosen: boolean?, locked: boolean?, shown: boolean?, dim: boolean? }
export type Card = {
	base: Frame, key: TextButton,
	bind: (kind: string, price: string, mutations: { string }?, look: Look) -> (), -- everything but the picture
	paint: (kind: string?, mutations: { string }?) -> (),
	tint: (color: Color3, rank: number) -> (), -- the strip and the steps of rarity, for something that is no item
}

function ItemCard.new(parent: Instance, w: number, h: number, act: () -> ()): Card
	local base = make("Frame", { Name = "Card", Size = UDim2.fromOffset(w, h), BackgroundTransparency = 1 }, parent)
	Kit.box(base, 2, 4, w - 2, h - 2, CUT.Ink, 6).BackgroundTransparency = 0.72
	local edge = Kit.box(base, 0, 0, w, h, CUT.White, 6)
	local face = Kit.box(edge, 3, 3, w - 6, h - 6, Color3.fromHex("FBF5E8"), 4)
	local key = make("TextButton", { Name = "Key", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, AutoButtonColor = false, Text = "", SelectionImageObject = Kit.halo(), ZIndex = 5 }, base)
	local view = ItemCard.window(face, 0, 1, w - 6, h - 27)
	local strip = Kit.box(face, 4, h - 28, w - 14, 19, CUT.Grey, 3)
	strip.Rotation = -1
	local price = Kit.text(strip, "", 0, 0, w - 14, 19, 16, CUT.Ink, CENTER, Kit.COMIC)
	price.TextTruncate = Enum.TextTruncate.None
	local dots = make("Frame", { Name = "Dots", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ZIndex = 3 }, face)
	local seal = Kit.box(base, w - 21, -5, 24, 24, CUT.Coral, 12)
	seal.ZIndex = 4
	make("UIStroke", { Color = CUT.White, Thickness = 2 }, seal)
	local lock = Icons.sign(seal, "Lock", UDim2.fromScale(0.5, 0.48), 13, CUT.White, CUT.Coral)
	local tick = Icons.sign(seal, "Tick", UDim2.fromScale(0.5, 0.5), 14, CUT.White, CUT.Pine)
	key.Activated:Connect(act)
	local function pips(color: Color3, rank: number) -- so that nobody has to tell the colours apart
		for i = 1, rank do
			Kit.box(dots, 3 + (i - 1) * 7, 4, 5, 5, color:Lerp(CUT.Ink, 0.25)).Rotation = 45
		end
	end
	return {
		base = base, key = key,
		tint = function(color, rank)
			strip.BackgroundColor3 = color
			pips(color, rank)
		end,
		bind = function(kind, words, mutations, look)
			strip.BackgroundColor3 = ItemCard.paper(kind)
			price.Text = words
			price.TextSize = Kit.size(words, w - 14, 16)
			edge.BackgroundColor3 = if look.picked then CUT.Pine elseif look.chosen then CUT.Mustard else CUT.White
			edge.Rotation = if look.chosen and not look.picked then -2 else 0
			face.BackgroundTransparency = if look.dim then 0.35 else 0
			view.ImageTransparency = if look.dim then 0.45 else 0
			seal.Visible = look.picked == true or look.locked == true or look.shown == true
			seal.BackgroundColor3 = if look.picked then CUT.Pine elseif look.locked then CUT.Coral else CUT.Sky
			lock.Visible, tick.Visible = not look.picked and look.locked == true, look.picked == true
			dots:ClearAllChildren()
			local rarity = Items.rarity(kind)
			if rarity then
				pips(rarity.color, rarity.rank)
			end
			for i, id in Mutations.clean(mutations) do
				if i <= 5 then
					local dot = Kit.box(dots, 3, 8 + i * 10, 8, 8, Mutations.Rows[id].color, 4)
					make("UIStroke", { Color = CUT.Ink, Thickness = 1 }, dot)
				end
			end
		end,
		paint = function(kind, mutations)
			ItemCard.fill(view, kind, mutations)
		end,
	}
end

return ItemCard
