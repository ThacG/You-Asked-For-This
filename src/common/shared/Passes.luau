--!strict
-- What Robux buy: help and good looks for the whole crew. Nothing here wins a run, and nothing is random.
-- The five passes were made on 31 December 2026, not for sale yet. They go on sale when lobby and run are published. number 0 would show COMING SOON.
-- A pass is never saved as owned. The game asks Roblox again and again, so free trials and refunds end by themselves.
export type Pass = {
	id: string, -- our name, also the attribute "Pass" .. id on the player
	number: number, -- the pass ID on Roblox
	robux: number, -- the price to enter there. The screen shows the price Roblox gives.
	name: string, text: string, -- to paste on the Creator page
	perk: string?, by: number?, -- for everybody aboard
	supply: string?, -- comes along on every run without being bought, for its owner
	icon: string, -- what the picture shows
}

local Passes = {}

Passes.List = {
	{
		id = "CrewCoffee", number = 2135374163, robux = 149, name = "Coffee for the Crew", perk = "PerkRefill", by = 0.2,
		text = "You bring the good coffee. Everybody in your capsule catches their breath 20% faster after a sprint, on every run. Two coffee pots do not add up.",
		icon = "A steaming coffee pot with four company mugs",
	},
	{
		id = "NightShift", number = 2135454215, robux = 99, name = "Night Shift Lamps", perk = "PerkTorch", by = 0.15,
		text = "Better bulbs for everyone. The headlamps of your whole crew shine 15% further, on every run. Two boxes of bulbs do not add up.",
		icon = "A bright headlamp with a wide warm beam",
	},
	{
		id = "FirstAid", number = 2135621798, robux = 129, name = "First Aid Course", perk = "PerkWake", by = -0.15,
		text = "You paid attention in the course. Whoever goes down in your crew is back on their feet 15% sooner, on every run. Two certificates do not add up.",
		icon = "A mint first aid case with a plaster on it",
	},
	{
		id = "PackedLunch", number = 2135611527, robux = 199, name = "Packed Lunch", supply = "Biscuit",
		text = "There is always a biscuit in your lunchbox. Once per run it makes you feel better when you are badly bruised, and you never have to buy one again.",
		icon = "An open lunchbox with a smiling biscuit",
	},
	{
		id = "GoldBadge", number = 2135910662, robux = 249, name = "Golden Badge",
		text = "Looks only, and it looks great: the title Golden Employee, a golden trail and golden lamps for your capsule. It does not make you better at your job.",
		icon = "A shiny golden name badge with a star",
	},
} :: { Pass }

function Passes.get(id: any): Pass?
	for _, pass in Passes.List do
		if pass.id == id then
			return pass
		end
	end
	return nil
end

function Passes.byNumber(number: any): Pass?
	for _, pass in Passes.List do
		if pass.number ~= 0 and pass.number == number then
			return pass
		end
	end
	return nil
end

return Passes
