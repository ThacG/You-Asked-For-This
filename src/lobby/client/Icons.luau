--!strict
-- Small pictures for the office screens. Plain signs are put together from Frames, so they need no upload. Goods and gamepasses are drawn,
-- as cells of two sheets that scripts/art/lobby_parts.py writes.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Common = ReplicatedStorage:WaitForChild("Common")
local Art = require(Common:WaitForChild("Art"))
local Flair = require(Common:WaitForChild("Flair"))
local Items = require(Common:WaitForChild("Items"))
local Shop = require(Common:WaitForChild("Shop"))
local Faces = require(script.Parent:WaitForChild("Faces")) :: { string }
local Kit = require(script.Parent:WaitForChild("Kit"))
local Ui = require(script.Parent:WaitForChild("Ui"))

local Icons = {}
local make = Ui.make
local HOLE = -1

-- x and y of the middle, width and height as shares of the size, turn, and how round the ends are. A seventh number makes a ring that
-- thick, or a HOLE that shows the colour behind the sign.
local SIGNS: { [string]: { { number } } } = {
	Bag = { { 0.5, 0.64, 0.8, 0.64, 0, 0.12 }, { 0.5, 0.3, 0.38, 0.44, 0, 0.5, 0.09 } },
	Cup = { { 0.5, 0.27, 0.84, 0.32, 0, 0.5, 0.09 }, { 0.5, 0.22, 0.56, 0.36, 0, 0.1 }, { 0.5, 0.38, 0.56, 0.44, 0, 0.5 }, { 0.5, 0.68, 0.15, 0.3, 0, 0 }, { 0.5, 0.87, 0.56, 0.16, 0, 0.3 } },
	Gear = { { 0.5, 0.5, 1, 0.24, 0, 0.2 }, { 0.5, 0.5, 1, 0.24, 45, 0.2 }, { 0.5, 0.5, 1, 0.24, 90, 0.2 }, { 0.5, 0.5, 1, 0.24, 135, 0.2 }, { 0.5, 0.5, 0.74, 0.74, 0, 0.5 }, { 0.5, 0.5, 0.32, 0.32, 0, 0.5, HOLE } },
	Tick = { { 0.3, 0.64, 0.4, 0.17, 45, 0.5 }, { 0.62, 0.5, 0.72, 0.17, -50, 0.5 } },
	Cross = { { 0.5, 0.5, 1, 0.2, 45, 0.4 }, { 0.5, 0.5, 1, 0.2, -45, 0.4 } },
	Lock = { { 0.5, 0.34, 0.5, 0.56, 0, 0.5, 0.12 }, { 0.5, 0.68, 0.8, 0.56, 0, 0.16 }, { 0.5, 0.66, 0.14, 0.24, 0, 0.5, HOLE } },
	More = { { 0.5, 0.5, 0.9, 0.2, 0, 0.4 }, { 0.5, 0.5, 0.2, 0.9, 0, 0.4 } },
	-- Box, lid, the ribbon down the middle, and the two loops of the bow.
	Gift = { { 0.5, 0.73, 0.8, 0.5, 0, 0.1 }, { 0.5, 0.42, 0.98, 0.21, 0, 0.2 }, { 0.5, 0.65, 0.13, 0.66, 0, 0, HOLE }, { 0.5, 0.55, 0.8, 0.05, 0, 0, HOLE }, { 0.32, 0.18, 0.28, 0.17, 24, 0.5, 0.09 }, { 0.68, 0.18, 0.28, 0.17, -24, 0.5, 0.09 } },
	Back = { { 0.56, 0.5, 0.84, 0.19, 0, 0.4 }, { 0.3, 0.33, 0.56, 0.19, -45, 0.4 }, { 0.3, 0.67, 0.56, 0.19, 45, 0.4 } }, -- turned by 180 it points forward
}

function Icons.sign(parent: Instance, name: string, at: UDim2, size: number, color: Color3, hole: Color3?): Frame
	local all = make("Frame", { Name = name, AnchorPoint = Vector2.new(0.5, 0.5), Position = at, Size = UDim2.fromOffset(size, size), BackgroundTransparency = 1 }, parent)
	for _, bar in SIGNS[name] do
		local ring = bar[7]
		local bit = make("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(bar[1], bar[2]), Size = UDim2.fromScale(bar[3], bar[4]), Rotation = bar[5], BackgroundColor3 = if ring == HOLE then hole or Kit.CUT.White else color }, all)
		if bar[6] > 0 then
			make("UICorner", { CornerRadius = UDim.new(bar[6], 0) }, bit)
		end
		if ring and ring > 0 then
			bit.BackgroundTransparency = 1
			make("UIStroke", { Color = color, Thickness = math.max(1.5, size * ring), ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, bit)
		end
	end
	return all
end

-- The cells of OfficeGoods.png from left to right, six in a row of 170 pixels each.
local GOODS = {
	"Trainers", "Soles", "Headlamp", "AlarmClock", "Gloves", "Manners",
	"Pocket", "Compass", "EnergyBar", "Batteries", "Biscuit", "WakeCall",
	"Doughnuts", "SpareTool", "Glow", "BobbleBoss", "BobbleDuck", "LavaLamp",
	"DeskPlant", "PosterDuck", "PosterCalm", "CuckooClock", "MugBoss", "MugDuck",
}
local GEAR = { "BubbleWrap", "GrapplingStapler", "Overtime", "Stamp", "GlueBottle", "PaperStorm", "DeskFan", "SwapShift", "InflatableBoss", "LetterOpener", "EmergencySlide", "RevolvingDoors", "LunchBreak", "PersonalSpace", "FirmHandshake", "GoingUp", "StickyNote", "TripleEspresso", "CtrlZ", "CompanyMagnet", "StaplerScroll", "StaffEntrance", "FireDrill", "HundredHits", "FinalDeadline", "Promotion", "ImmortalityClause", "Termination", "OutOfOffice", "ConflictOfInterest" } -- OfficeGear.png, the same size, from scripts/art/gear.py
local PASSES = { "CrewCoffee", "NightShift", "FirstAid", "PackedLunch", "GoldBadge", "Monster" } -- OfficePasses.png, three in a row of 340

-- OfficeIcons.png, six in a row of 170.
local PAPERS = {
	"Clock", "Contract", "Mountain", "Coins", "Lifebuoy", "Heart", "Monster", "Broken", "Camera", "Steps", "Cup", "Box",
	"Map", "Sparkles", "Paw", "Bag", "Flame", "Calendar", "Burger", "Run", "Wrench", "Spill", "Ghost", "Crown",
}

local function cell(parent: Instance, sheet: string, list: { string }, id: string, columns: number, wide: number, at: UDim2, size: number): ImageLabel
	local i = (table.find(list, id) or 1) - 1
	local item = Kit.art(parent, sheet, 0, 0, size, size)
	item.AnchorPoint, item.Position = Vector2.new(0.5, 0.5), at
	item.ImageRectOffset, item.ImageRectSize = Vector2.new(i % columns * wide, i // columns * wide), Vector2.new(wide, wide)
	return item
end

function Icons.pass(parent: Instance, id: string, at: UDim2, size: number): ImageLabel
	return cell(parent, "Passes", PASSES, id, 3, 340, at, size)
end

-- A small cut-out picture, for a number of the staff file, a page of the index or an award.
function Icons.paper(parent: Instance, id: string, at: UDim2, size: number): ImageLabel
	return cell(parent, "Icons", PAPERS, id, 6, 170, at, size)
end

-- The boss with one of six faces, see OfficeBoss.png. Three in a row of 340.
local FACES = { "Calm", "Talk", "Happy", "Angry", "Surprised", "Phone" }
function Icons.boss(parent: Instance, face: string, at: UDim2, size: number): ImageLabel
	return cell(parent, "Boss", FACES, face, 3, 340, at, size)
end
function Icons.face(picture: ImageLabel, face: string)
	local i = (table.find(FACES, face) or 1) - 1
	picture.ImageRectOffset = Vector2.new(i % 3 * 340, i // 3 * 340)
end

-- A monster or something to catch, cut out of paper. Nothing if it has no portrait yet.
function Icons.being(parent: Instance, id: string, at: UDim2, size: number): ImageLabel?
	local i = table.find(Faces, id)
	if not i then
		return nil
	end
	local item = Kit.art(parent, `Faces{(i - 1) // 64 + 1}`, 0, 0, size, size)
	item.AnchorPoint, item.Position, item.ZIndex = Vector2.new(0.5, 0.5), at, 2
	item.ImageRectSize, item.ImageRectOffset = Vector2.new(128, 128), Vector2.new((i - 1) % 8 * 128, (i - 1) % 64 // 8 * 128)
	return item
end

-- What each award shows in the middle of its rosette, and the colour of the ribbon.
local AWARDS: { [string]: { string } } = {
	Runner = { "Steps", "Blue" }, Rescuer = { "Lifebuoy", "Red" }, Napper = { "Heart", "Purple" }, Standing = { "Mountain", "Gold" }, Breaker = { "Broken", "Purple" }, Photographer = { "Camera", "Blue" },
	Gadgets = { "Wrench", "Gold" }, Collector = { "Box", "Red" }, Donor = { "Heart", "Red" }, Earner = { "Coins", "Gold" }, Eye = { "Sparkles", "Purple" }, Butter = { "Spill", "Blue" }, Snacker = { "Burger", "Red" },
	Jobs = { "Contract", "Gold" }, Mover = { "Box", "Blue" }, Courier = { "Bag", "Purple" }, Explorer = { "Map", "Blue" }, Homebody = { "Heart", "Gold" }, First = { "Run", "Purple" }, Last = { "Clock", "Red" },
	Jumper = { "Paw", "Gold" }, Statue = { "Clock", "Blue" }, Together = { "Lifebuoy", "Gold" }, Alone = { "Ghost", "Purple" }, Magnet = { "Monster", "Red" }, Untouched = { "Crown", "Blue" }, Bouncer = { "Heart", "Purple" },
	Sprinter = { "Run", "Red" }, Careful = { "Sparkles", "Gold" }, Saver = { "Calendar", "Blue" }, Swapper = { "Bag", "Gold" }, Finder = { "Map", "Purple" }, Lucky = { "Sparkles", "Red" },
}
function Icons.award(parent: Instance, id: string, at: UDim2, size: number): ImageLabel
	local look = AWARDS[id] or { "Cup", "Gold" }
	local rosette = Kit.art(parent, "Rosette" .. look[2], 0, 0, size * 0.835, size)
	rosette.AnchorPoint, rosette.Position = Vector2.new(0.5, 0.5), at
	cell(rosette, "Icons", PAPERS, look[1], 6, 170, UDim2.fromScale(0.5, 0.42), size * 0.42)
	return rosette
end

local RAINBOW = { "FF6A5C", "FFB04A", "FFE27A", "65F5BE", "5FC8FF", "B08CFF" }

function Icons.colors(item: Shop.Item): ColorSequence
	if item.color == "Rainbow" then
		local keys = {}
		for i, hex in RAINBOW do
			table.insert(keys, ColorSequenceKeypoint.new((i - 1) / (#RAINBOW - 1), Color3.fromHex(hex)))
		end
		return ColorSequence.new(keys)
	end
	local first = Color3.fromHex(item.color or "FFFFFF")
	return ColorSequence.new(first, if item.color2 then Color3.fromHex(item.color2) else first)
end

-- One thing of the shop, whatever it is: a drawn picture, a lamp in its colour, a trail as three brush strokes, or a title as a name badge.
function Icons.goods(parent: Instance, item: Shop.Item, at: UDim2, size: number): Frame
	local all = make("Frame", { Name = item.id, AnchorPoint = Vector2.new(0.5, 0.5), Position = at, Size = UDim2.fromOffset(size, size), BackgroundTransparency = 1 }, parent)
	local middle = UDim2.fromScale(0.5, 0.5)
	if item.slot == "Glow" or item.slot == "Torch" then
		local halo = make("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = middle, Size = UDim2.fromScale(0.96, 0.96), BackgroundColor3 = Color3.new(1, 1, 1) }, all)
		make("UICorner", { CornerRadius = UDim.new(0.5, 0) }, halo)
		make("UIGradient", { Color = Icons.colors(item) }, halo)
		cell(all, "Goods", GOODS, if item.slot == "Glow" then "Glow" else "Headlamp", 6, 170, middle, size * 0.78)
	elseif item.slot == "OfficeLamp" then
		local halo = make("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = middle, Size = UDim2.fromScale(0.96, 0.96), BackgroundColor3 = Color3.fromHex(item.color or "FFFFFF") }, all)
		make("UICorner", { CornerRadius = UDim.new(0.5, 0) }, halo)
		cell(all, "Goods", GOODS, "Glow", 6, 170, middle, size * 0.78)
	elseif item.slot == "OfficeWall" or item.slot == "OfficeFloor" or item.slot == "OfficeDesk" then -- a piece cut off the roll, a desk as a board on two legs
		local color, desk = Color3.fromHex(item.color or "FFFFFF"), item.slot == "OfficeDesk"
		for _, x in if desk then { 0.2, 0.8 } else {} do
			local leg = Kit.box(all, 0, 0, 1, 1, color:Lerp(Kit.CUT.Ink, 0.35))
			leg.AnchorPoint, leg.Position, leg.Size = Vector2.new(0.5, 0), UDim2.fromScale(x, 0.45), UDim2.fromScale(0.13, 0.42)
			make("UIStroke", { Color = Kit.CUT.Ink, Thickness = 2.5 }, leg)
		end
		local sheet = Kit.box(all, 0, 0, 1, 1, color, 4)
		sheet.AnchorPoint, sheet.Position = Vector2.new(0.5, 0.5), if desk then UDim2.fromScale(0.5, 0.42) else middle
		sheet.Size, sheet.Rotation = if desk then UDim2.fromScale(0.94, 0.22) else UDim2.fromScale(0.8, 0.8), if desk then 0 else -4
		make("UIStroke", { Color = Kit.CUT.Ink, Thickness = 2.5 }, sheet)
		if item.picture and Art.known(item.picture) then
			local print_ = make("ImageLabel", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Image = Art.of(item.picture), ScaleType = Enum.ScaleType.Crop }, sheet)
			make("UICorner", { CornerRadius = UDim.new(0, 4) }, print_)
		elseif not desk then -- the same stripes for every plain material, so that it reads as a sample
			for i = 1, 3 do
				local stripe = Kit.box(sheet, 0, 0, 1, 1, color:Lerp(Kit.CUT.White, 0.3))
				stripe.Position, stripe.Size = UDim2.fromScale(0, i * 0.25 - 0.02), UDim2.new(1, 0, 0, 2)
			end
		end
	elseif item.slot == "Trail" then
		for i, stroke in { { 0.52, 0.28, 0.8 }, { 0.48, 0.52, 0.94 }, { 0.54, 0.76, 0.7 } } do
			local brush = Kit.art(all, "Strip", 0, 0, 1, 1)
			brush.AnchorPoint, brush.Position, brush.Size, brush.Rotation = Vector2.new(0.5, 0.5), UDim2.fromScale(stroke[1], stroke[2]), UDim2.fromScale(stroke[3], 0.2), -8 + i * 2
			make("UIGradient", { Color = Icons.colors(item) }, brush)
		end
	elseif table.find(GEAR, item.id) and Art.known("OfficeGear.png") then
		cell(all, "Gear", GEAR, item.id, 6, 170, middle, size)
	elseif item.slot == "Steps" and Flair.Steps[item.id] then -- two prints on the way up the card, the same shapes as on the floor
		for i, foot in { { 0.3, 0.68 }, { 0.68, 0.32 } } do
			local print_ = make("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(foot[1], foot[2]), Size = UDim2.fromScale(0.44, 0.44), Rotation = if i == 1 then 8 else 16, BackgroundTransparency = 1 }, all)
			for _, bit in Flair.Steps[item.id] do -- 1.1 studs fill the frame
				local mark = make("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5 + bit[1] / 1.1, 0.5 - bit[2] / 1.1), Size = UDim2.fromScale(bit[3] / 1.1, bit[4] / 1.1), Rotation = bit[5] or 0, BackgroundColor3 = Color3.fromHex(item.color or "FFFFFF") }, print_)
				make("UICorner", { CornerRadius = UDim.new(if bit[6] then 0.5 else 0.2, 0) }, mark)
				if #Flair.Steps[item.id] == 1 then -- a yellow note on pale paper needs an edge
					make("UIStroke", { Color = Kit.CUT.Ink, Thickness = 1.5 }, mark)
				end
			end
		end
	elseif item.slot == "Cheer" and Flair.Cheers[item.id] then -- a fountain of its own bits, the moment after it went off
		local cheer, colors = Flair.Cheers[item.id], Flair.colors(item.id, item)
		for i = 1, 13 do
			local turn, far = math.rad(-78 + (i - 1) * 13), if i % 2 == 0 then 0.68 else 0.44
			local wide = if cheer.shape == "Block" then 0.1 else 0.15
			local bit = make("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5 + math.sin(turn) * far * 0.62, 0.86 - math.cos(turn) * far), Size = UDim2.fromScale(wide, if cheer.shape == "Block" then 0.15 else wide), Rotation = i * 37, BackgroundColor3 = Color3.fromHex(colors[(i - 1) % #colors + 1]), BackgroundTransparency = (cheer.clear or 0) * 0.5 }, all)
			make("UICorner", { CornerRadius = UDim.new(if cheer.shape == "Block" then 0.15 else 0.5, 0) }, bit)
			make("UIStroke", { Color = Kit.CUT.Ink, Thickness = 1.5 }, bit) -- white snow on white paper
		end
	elseif item.section == "Items" or item.section == "Abilities" then -- a stand-in with its initials, until each has a picture of its own
		local plate = Kit.box(all, 0, 0, 1, 1, Color3.fromHex(item.color or "FFFFFF"), 6)
		plate.AnchorPoint, plate.Position, plate.Size = Vector2.new(0.5, 0.5), middle, UDim2.fromScale(0.86, 0.86)
		if item.section == "Abilities" then
			(plate:FindFirstChildOfClass("UICorner") or make("UICorner", {}, plate)).CornerRadius = UDim.new(0.5, 0)
		end
		make("UIStroke", { Color = Kit.CUT.Ink, Thickness = 2.5 }, plate)
		local letters = ""
		for word in string.gmatch(item.name, "%a+") do
			letters ..= if #letters < 2 and #word > 2 then string.upper(string.sub(word, 1, 1)) else ""
		end
		make("TextLabel", { Position = UDim2.fromScale(0.1, 0.15), Size = UDim2.fromScale(0.8, 0.7), BackgroundTransparency = 1, Text = letters, TextColor3 = Kit.CUT.Ink, FontFace = Kit.HEAVY, TextScaled = true }, plate)
	elseif item.slot == "Title" then
		local badge = Kit.piece(all, "Scrap", 0, size * 0.24, size, size * 0.52, Kit.CUT.Ink, -3, 2, 3)
		make("TextLabel", { Position = UDim2.fromScale(0.05, 0.08), Size = UDim2.fromScale(0.9, 0.84), BackgroundTransparency = 1, Text = item.words or item.name, TextColor3 = Color3.fromHex(item.color or "FFFFFF"), FontFace = Kit.HEAVY, TextScaled = true, TextWrapped = true }, badge.face)
	else
		cell(all, "Goods", GOODS, item.id, 6, 170, middle, size)
	end
	return all
end

-- How rare an item or an ability is: a word on its colour, and as many points as on the cards of the index, so that nobody has to tell colours apart.
function Icons.rarity(parent: Instance, id: string, x: number, y: number): Frame?
	local row: Items.Rarity? = nil
	for _, one in Items.Rarities do
		row = if one.id == id then one else row
	end
	if not row then
		return nil
	end
	local wide = 74
	local tag = Kit.box(parent, x, y, wide, 29, Kit.CUT.Ink, 4)
	tag.Name, tag.Rotation, tag.ZIndex = "Rarity", -2, 3
	local face = Kit.box(tag, 2, 2, wide - 4, 25, row.color, 3)
	local word = Kit.text(face, id:upper(), 0, 2, wide - 4, 14, 12, Kit.CUT.Ink, Enum.TextXAlignment.Center, Kit.COMIC)
	word.TextSize = Kit.size(word.Text, wide - 8, 12)
	for i = 1, row.rank do
		Kit.box(face, (wide - 4) / 2 + (i - (row.rank + 1) / 2) * 9 - 2.5, 17, 5, 5, Kit.CUT.Ink).Rotation = 45
	end
	return tag
end

return Icons
