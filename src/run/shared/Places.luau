--!strict
-- What makes every place its own. Numbers only: PlaceService does it, PlaceController shows it, Gadgets finds the spots. Every place needs
-- something that no other one has, and the tests insist on it.
local Places = {}

export type Place = { only: string, [string]: any }

Places.List = {
	Supermarket = { only = "Offers", first = 25, every = 45, lasts = 25, times = 2 }, -- a loudspeaker doubles the price of one kind of loot
	Backrooms = { only = "Shifts" }, -- walls move while nobody looks, see Shifts
	School = { only = "Hides", least = 8, lasts = 14, rest = 8, near = 18, drag = 0.9, hurts = 20 }, -- step into a locker and nothing sees you
	Hospital = { only = "Calls", count = 12, apart = 36, rings = 4, every = 1.3, loud = 150, rest = 14 }, -- a button here rings a bell far away
	Prison = { only = "Gates", rest = 3, loud = 55, reach = 9, stun = 8 }, -- levers drop cell doors, also onto monsters
	Mansion = { only = "Passages", count = 8, apart = 34, rest = 6, warns = 48 }, -- paintings lead to other paintings
	Station = { only = "Weightless", first = 12, warn = 3, lasts = 15, every = 24, share = 0.34, pull = 40, drag = 0.45 }, -- rooms lose their gravity
	Forest = { only = "Fires", least = 8, lasts = 20, rest = 18, wide = 14 }, -- campfires to light. Nothing that hunts comes closer than wide
	City = { only = "Traffic", least = 6, first = 14, every = 8, warn = 2.4, quick = 1.1, rest = 12, speed = 80, hurts = 35, stun = 4, near = 45, loud = 60 }, -- cars, and a button for a taxi
} :: { [string]: Place }

return Places
