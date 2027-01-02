--!strict
-- What stands on the cruise ship: the size of each model, and the boxes that stop people as { x, y, z, w, h, d, tilt around X, tilt
-- around Z } around the middle of its foot, looking along +Z. As in OpenPieces, whose rows replace these as soon as the models are made
-- and scripts/open_pieces.py has read them. Until then the boxes are what one sees, see standIn in Themes.
--   moving   pieces that are a model of their own and that clients turn: { name, x, y, z, quarter turns }, from the middle of the foot.
--            CruiseController moves them and says around which axis
--   built    only a place in the plan. Maps/ShipHall builds it
-- The anchor of every model is the middle of its foot, except ShipChandelier, which hangs from its top.
local Cruise = require(script.Parent.Cruise)

local pieces: { [string]: any } = {}

local function row(kind: string, w: number, d: number, h: number, class: string, made: string, color: string, solids: { { number } }?, moving: { { any } }?)
	pieces[kind] = { w = w, d = d, h = h, class = class, made = made, color = color, solids = solids or { { 0, h / 2, 0, w, h, d } }, moving = moving }
end

do -- two curved flights that rise towards the back and meet the gallery, in strips that all lie in one slope, and between them the way down into the hold, which ShipHall builds
	local solids: { { number } } = {}
	local tilt, strips = math.deg(math.atan(19 / 30)), 12
	local deep = 30 / strips
	for _, side in { -1, 1 } do
		for i = 1, strips do
			local far = (i - 0.5) * deep
			local middle, half = Cruise.flight(far)
			table.insert(solids, { side * middle, 19 - 19 * far / 30 - 0.59, far - 15, half * 2 + 0.6, 1, math.sqrt(1 + (19 / 30) ^ 2) * deep + 0.1, tilt })
		end
		for i = 1, strips / 2 do -- closed underneath, so that nobody gets stuck there
			local high, middle, half = 19 * (1 - i * 2 / strips), Cruise.flight((i * 2 - 1) * deep)
			if high > 1 then
				table.insert(solids, { side * middle, high / 2, (i * 2 - 1) * deep - 15, half * 2, high, deep * 2 })
			end
		end
		table.insert(solids, { side * 6.8, 1.9, 0, 1, 3.8, 28 }) -- the rail along the hatch
	end
	table.insert(solids, { 0, 1.9, -13.5, 14.6, 3.8, 1 })
	row("ShipStairs", 54, 30, 19, "Fixed", "Wood", "7A3A26", solids)
end
row("ShipChandelier", 20, 20, 18, "Fixed", "Glass", "F2D9A0", {})
row("BuffetTable", 26, 6, 8, "Firm", "Cloth", "F4EFE2", { { 0, 2, 0, 26, 4, 6 } }, { { "BuffetJelly", -9, 4, 0, 0 } })
row("ShowStage", 34, 16, 16, "Firm", "Wood", "8E2F33", { { 0, 1, 0, 34, 2, 16 }, { 0, 9, -7.4, 34, 14, 1.2 }, { -15.6, 9, -3.4, 2.8, 14, 7 }, { 15.6, 9, -3.4, 2.8, 14, 7 } }, { { "StageDrums", 0, 2, -3, 0 }, { "StageSax", 8, 2, 0, 0 }, { "StageBass", -8, 2, 0, 0 } })
row("ShipFunnel", 18, 18, 34, "Fixed", "Metal", "B23A34", { { 0, 17, 0, 15, 34, 15 } })
row("Lifeboat", 26, 9, 14, "Firm", "Metal", "E07B39", { { 0, 4.5, 0, 22, 5, 8 }, { -9, 1, 0, 2, 2, 8 }, { 9, 1, 0, 2, 2, 8 }, { -11.6, 7, -3, 1.4, 14, 1.4 }, { 11.6, 7, -3, 1.4, 14, 1.4 } })
row("ShipBridge", 20, 6, 9, "Firm", "Wood", "8A5A3A", { { 0, 2, 0, 20, 4, 5 }, { -7, 5, -1.5, 5, 2, 2 }, { 7, 5, -1.5, 5, 2, 2 } }, { { "ShipWheel", 0, 5.4, 2.8, 0 }, { "ShipLever", 6, 4, 1.6, 0 }, { "ShipLever", -6, 4, 1.6, 0 } })
row("ShipDeckChair", 4, 7, 5, "Light", "Cloth", "C8433C", { { 0, 1, 0.6, 3.6, 2, 5.6 }, { 0, 3, -2.8, 3.6, 3.4, 1 } })
row("ShipCabinDoor", 8, 1.2, 10, "Firm", "Wood", "6B3A26", nil, { { "CabinLeaf", -2.6, 0, 0.5, 0 } })
row("PortholePanel", 8, 0.8, 8, "Firm", "Glass", "C99B3A", nil, { { "PortholeGlass", 0, 4.6, 0.3, 0 } })
row("ShipEngine", 30, 14, 20, "Fixed", "Metal", "3F6B52", { { 0, 4, 0, 30, 8, 12 }, { 0, 13, 0, 24, 10, 8 } }, { { "EnginePiston", -8, 14, 0, 0 }, { "EnginePiston", 0, 14, 0, 0 }, { "EnginePiston", 8, 14, 0, 0 }, { "EngineCrank", 0, 5, 6.6, 0 } })
row("ShipGauges", 12, 3, 11, "Tall", "Metal", "B68A47")
row("ShipPump", 8, 4, 8, "Fixed", "Metal", "3F6B52", { { 0, 2.6, 0, 8, 5.2, 3.6 } }, { { "PumpHandle", 0, 5, 0, 0 } })
row("BrassRail", 12, 1, 4, "Firm", "Metal", "C99B3A", { { 0, 3.6, 0, 12, 0.5, 0.6 }, { -5.6, 1.7, 0, 0.6, 3.4, 0.6 }, { 0, 1.7, 0, 0.6, 3.4, 0.6 }, { 5.6, 1.7, 0, 0.6, 3.4, 0.6 } })
row("ShipCrate", 8, 8, 8, "Firm", "Wood", "A8743C")
row("SuitcasePair", 5, 3, 5, "Light", "Cloth", "7C4A32")
row("ShipWasher", 6, 5, 7, "Firm", "Metal", "DDE3E0")
row("TowelSwans", 6, 4, 6, "Light", "Cloth", "F7F4EA", { { 0, 1.4, 0, 6, 2.8, 4 }, { -1.5, 4.2, 0, 1.2, 3, 1.4 }, { 1.5, 4.2, 0, 1.2, 3, 1.4 } })
-- Pieces that are not on the sheet of models: plain ones, and they can stay like this.
row("ShipColumn", 3, 3, 18, "Fixed", "Wood", "DECDAA")
row("DumbWaiter", 6, 3, 9, "Fixed", "Metal", "B8BCC0")
row("SunPool", 26, 26, 2.4, "Fixed", "Stone", "D9D2BE", { { 0, 1.1, 12, 26, 2.2, 2 }, { 0, 1.1, -12, 26, 2.2, 2 }, { 12, 1.1, 0, 2, 2.2, 22 }, { -12, 1.1, 0, 2, 2.2, 22 } })
-- Models that nobody runs into: the safe and its parts move, the domes stand on the tables.
row("ShipSafe", 7, 6, 8, "Fixed", "Metal", "3E4A57", nil, { { "SafeDoor", -2.8, 1, 3, 0 } })
row("SilverDome", 3, 3, 2.4, "Light", "Metal", "DDE3E8", {}, { { "DomeLid", 0, 0.4, 0, 0 } })
for _, kind in { "ShipVoid", "ShipHatch" } do
	pieces[kind] = { w = if kind == "ShipVoid" then 60 else 15, d = if kind == "ShipVoid" then 60 else 28, h = 0.1, class = "Fixed", made = "Wood", color = "7A3A26", built = true }
end

return pieces
