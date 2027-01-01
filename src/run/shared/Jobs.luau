--!strict
local Jobs = {}
Jobs.Order = { "Evidence", "Intern", "Maintenance", "Safe", "Fragile", "Inventory", "Delivery", "Clean", "Early", "Feeding" }
Jobs.List = {
	Evidence = { title = "Photo • angry hunter", pay = 4 },
	Intern = { title = "Escort the intern", pay = 4 },
	Maintenance = { title = "Fix machines", pay = 3 },
	Safe = { title = "Crack the safe", pay = 4 },
	Fragile = { title = "Walk the parcel", pay = 4 },
	Inventory = { title = "Find the ducks", pay = 3 },
	Delivery = { title = "Plant the flag", pay = 3 },
	Clean = { title = "No crew down", pay = 3 },
	Early = { title = "All aboard • 1m left", pay = 3 },
	Feeding = { title = "Feed the hunter", pay = 4 },
} :: { [string]: { title: string, pay: number } }
Jobs.Most = 3 -- lines on the small print
Jobs.Share = 1 / 30 -- what one point of pay is worth: this much of the contract. So a side job is a tenth of it or a little more.
-- Jobs.Bonus: for doing all of them, if there are two or more.
Jobs.Bonus, Jobs.Panic, Jobs.Walk, Jobs.Photo, Jobs.Early = 3, 28, 9, 22, 60
Jobs.Nose = 150 -- studs the nosy compass from the shop can smell a side job
Jobs.Symbols = { "Star", "Moon", "Sun" }
Jobs.Snacks = {
	Dinosaur = "Steak",
	Zombie = "Brain flakes",
	Ghost = "Air biscuit",
	Statue = "Rock cake",
	Clown = "Custard pie",
	Spider = "Fly pudding",
	Shark = "Fish stick",
	Robot = "Microchips",
	Slime = "Jelly",
	Skeleton = "Spare rib",
	Vampire = "Red juice",
	Alien = "Space bar",
	Werewolf = "Moon cake",
	Mummy = "Wrap",
	Witch = "Toad toast",
	Pirate = "Sea biscuit",
	Ninja = "Silent chips",
	Dragon = "Hot wings",
	Bear = "Honey",
	Gorilla = "Banana",
	Snake = "Whole egg",
	Bees = "Nectar",
	Wizard = "Magic beans",
	Devil = "Chilli",
	Yeti = "Snow cone",
	Brainrot = "Butter",
	Goose = "Bread crusts",
	Doppelganger = "Your own lunch",
	Teacher = "Shiny apple",
	Scarecrow = "Birdseed",
	Snowman = "Ice pop",
	Loafer = "Watermelon",
	Tiger = "Fish sticks",
	Gingerbread = "Warm milk",
	Gnome = "Acorn soup",
	Tornado = "Paper kite",
	Octopus = "Fish cracker",
	Frog = "Gummy fly",
	Grandma = "Ball of wool",
	Crocodile = "Rubber duck",
	Santa = "Mince pie",
	Rat = "Cheese rind",
	Baby = "Carrot mash",
	Elephant = "Bag of peanuts",
	Troll = "Moss biscuit",
	GiantCrab = "Pickled onion",
	Bat = "Mango slice",
	Nutcracker = "Salted walnut",
	Noob = "Packed lunch",
	Sandworm = "Sand cake",
	Cyclops = "One fried egg",
	HauntedHouse = "Gingerbread roof tile",
	Colossus = "Gravel muesli",
	Flytrap = "Bottled flies",
	Hydra = "One very long hot dog",
	Jellyfish = "Spare light bulb",
	SkyWhale = "One roof tile with butter",
	WalkingVolcano = "Peppermint tea, one bathtub",
	Centipede = "A hundred tiny socks of sugar",
} :: { [string]: string }
-- The job is what the crew does anyway, or too close to it.
Jobs.Same = { Evidence = "Photo", Intern = "Escort", Feeding = "Feed", Fragile = "Deliver", Inventory = "Collect" } :: { [string]: string }

function Jobs.count(id: string, crew: number): number
	if id == "Inventory" then
		return math.min(5, crew + 2)
	end
	if id == "Maintenance" or id == "Safe" then
		return if crew == 1 then 2 else 3
	end
	return 1
end
return Jobs
