--!strict
local Nerve = {}
Nerve.Window, Nerve.Peace, Nerve.Down, Nerve.Help = 2.5, 12, 14, 3
Nerve.Warn, Nerve.Pace = 0.8, 1.08
Nerve.Loss = {
	Trip = 18,
	Furniture = 24,
	Taxi = 38,
	Tractor = 38,
	Gate = 22,
	Cannon = 36,
	Catapult = 32,
	Fire = 14,
	Slip = 14,
	Laser = 19,
	Whale = 48,
	Hunter = 20,
	Flash = 16,
	Horn = 16,
	Rover = 38,
	Net = 24,
	Glove = 21,
	Trap = 27,
	Crackers = 25,
	Stamp = 24,
	Staple = 12,
	Bubble = 10,
} :: { [string]: number }

local function row(nerve: number, weak: string, laughs: string, name: string, value: number, line: string, joke: string)
	return { nerve = nerve, weak = weak, laughs = laughs, trophy = { name = name, value = value, line = line }, joke = joke }
end

Nerve.List = {
	Dinosaur = row(110, "Trap", "Glove", "Tiny armrest", 111, "Both elbows fit with room to spare.", "Reach for the stars, short arms."),
	Zombie = row(50, "Glove", "Flash", "Spare thinking cap", 112, "Still sealed for freshness.", "Already dead in the eyes."),
	Ghost = row(76, "Flash", "Trap", "Unclaimed bedsheet", 113, "Laundry refuses to sign for it.", "My feet are on permanent leave."),
	Statue = row(95, "Glove", "Net", "Employee of the millennia", 114, "The plaque came with its own pigeon.", "I already stand still."),
	Clown = row(62, "Net", "Crackers", "Emergency second nose", 115, "Press only in the event of a joke.", "That was my opening act."),
	Spider = row(75, "Crackers", "Net", "Eight matching socks", 116, "Accounts paid for four pairs of shoes too.", "You call that a web?"),
	Shark = row(84, "Crackers", "Trap", "Pool noodle licence", 117, "Valid in every aisle except seafood.", "The floor is my lunch break."),
	Robot = row(90, "Net", "Flash", "Certified off switch", 118, "Management kept this under glass.", "Exposure set to automatic."),
	Slime = row(65, "Flash", "Glove", "Jar of yesterday", 119, "Nobody remembers putting the lid on.", "Thanks for the massage."),
	Skeleton = row(63, "Trap", "Net", "Spare funny bone", 120, "It rattles whenever payroll opens.", "It went straight through my ribs."),
	Vampire = row(82, "Flash", "Net", "Day shift waiver", 121, "Signed in suspicious red ink.", "Count the holes in that thing."),
	Alien = row(88, "Net", "Trap", "Earth visitor sticker", 122, "Reception spelled the planet wrong.", "We hover in this department."),
	Werewolf = row(92, "Trap", "Flash", "Full moon timecard", 123, "Every night is marked overtime.", "Excellent profile picture."),
	Mummy = row(72, "Crackers", "Flash", "Last roll of gauze", 124, "It took three dynasties to find the end.", "My eyes are double wrapped."),
	Witch = row(80, "Flash", "Crackers", "Union broom permit", 125, "The parking fine was stapled to it.", "I make bigger bangs before tea."),
	Pirate = row(86, "Net", "Cannon", "Receipt for buried cash", 126, "The map was printed on the back.", "Finally, a proper salute!"),
	Ninja = row(70, "Trap", "Crackers", "Audible slipper", 127, "The squeak voided its warranty.", "I left before the bang."),
	Dragon = row(108, "Net", "Fire", "Flameproof sick note", 128, "Only the signature survived.", "That is room temperature."),
	Bear = row(100, "Crackers", "Glove", "Honey expense claim", 129, "The entire pot was a business lunch.", "Is that a back scratcher?"),
	Gorilla = row(98, "Flash", "Furniture", "Executive banana peel", 130, "Management slipped it into the budget.", "I ordered flat pack."),
	Snake = row(74, "Glove", "Trap", "Single trouser leg", 131, "The tailor charged for two.", "Which ankle were you aiming at?"),
	Bees = row(52, "Net", "Glove", "Queen-sized payslip", 132, "One salary is split six thousand ways.", "We voted to dodge."),
	Wizard = row(84, "Glove", "Crackers", "Spellcheck diploma", 133, "The name is still wrong.", "That spell is in the first chapter."),
	Devil = row(96, "Trap", "Fire", "Carbon copy of a soul", 134, "The original is with legal.", "Feels like home."),
	Yeti = row(103, "Fire", "Slip", "Defrosted lunchbox", 135, "Tuesday finally thawed out.", "I commute on ice."),
	Brainrot = row(78, "Net", "Slip", "Left shoe of a croissant", 137, "It still hums at night.", "Butter makes me faster."),
	Goose = row(66, "Glove", "Slip", "Stolen name tag", 138, "It reads: GOOSE, HEAD OF EVERYTHING.", "I was born on a wet floor."),
	Teacher = row(74, "Crackers", "Tractor", "Unused detention slip", 139, "Your name is already on it.", "I saw that."),
	Scarecrow = row(70, "Fire", "Net", "Retirement hat", 140, "A crow signed the card.", "Nothing in here but straw."),
	Snowman = row(80, "Fire", "Furniture", "Frozen carrot", 141, "Best kept in the staff freezer.", "Snow problem at all."),
	Loafer = row(120, "Furniture", "Laser", "Executive cushion", 142, "Still warm from the last nap.", "I was not doing anything."),
	Tiger = row(92, "Net", "Furniture", "Ball of company string", 143, "Nobody has found the other end.", "Again! Again!"),
	Gingerbread = row(70, "Furniture", "Fire", "Gumdrop button", 144, "Slightly chewed. Not by us.", "You cannot bake me twice."),
	Gnome = row(62, "Flash", "Fire", "Very long shoelace", 145, "It is tied to nothing. Probably.", "Look down. Too late."),
	Tornado = row(90, "Cannon", "Fire", "Jar of wind", 146, "Do not open indoors.", "I am just passing through."),
	Octopus = row(84, "Glove", "Fire", "Spare sucker", 147, "Still grips the desk.", "Eight arms and nothing in them."),
	Frog = row(66, "Slip", "Fire", "Lily pad coaster", 148, "Damp. Signed for anyway.", "Ribbit. I mean it."),
	Grandma = row(75, "Furniture", "Net", "Half a scarf", 149, "The other half is on order.", "Nobody ever visits."),
	Crocodile = row(96, "Trap", "Slip", "Very small toothbrush", 150, "Only one tooth fits at a time.", "I am a log. Carry on."),
	Santa = row(90, "Crackers", "Slip", "Crumpled wish list", 151, "Most of it is crossed out.", "I am checking that twice."),
	Rat = row(50, "Trap", "Furniture", "Tiny cheese voucher", 9, "Expired on Tuesday.", "Squeak to my manager."),
	Baby = row(78, "Glove", "Furniture", "Spare dummy", 152, "Boiled twice. Still sticky.", "Again! I was nearly asleep."),
	Elephant = row(125, "Crackers", "Fire", "Peanut on a cushion", 153, "It remembers who ate the others.", "I will remember that."),
	Troll = row(105, "Slip", "Net", "Toll ticket", 154, "Valid one way. Nobody knows which.", "That will be two things."),
	GiantCrab = row(94, "Slip", "Trap", "Left sock", 155, "It lived in the second drawer.", "Come round the side and say that."),
	Bat = row(58, "Horn", "Flash", "Tiny headphones", 156, "Noise cancelling. Ironically.", "I cannot see what you mean."),
	Nutcracker = row(98, "Furniture", "Glove", "Brass drum key", 157, "Wind until it salutes.", "At ease. I insist."),
	-- Nobody knocks these out. They leave their trophy when somebody has outwitted them, see HugeService.
	Sandworm = row(100, "Horn", "Glove", "Worm napkin ring", 159, "Fits a napkin, or a small car.", "Do I look like I have knees?"),
	Cyclops = row(100, "Flash", "Glove", "Single contact lens", 160, "Sold alone, naturally.", "I saw that. Half of it."),
	HauntedHouse = row(90, "Furniture", "Trap", "Front door key", 161, "Still warm. The door is somewhere else now.", "Come in, I insist."),
	Colossus = row(110, "Crackers", "Glove", "Pocket hill", 162, "Water twice a week. It hums.", "I was furniture a minute ago."),
	Flytrap = row(95, "Slip", "Fire", "Toothbrush for plants", 163, "The instructions were eaten.", "You look well watered."),
	Hydra = row(115, "Crackers", "Slip", "Five-way name tag", 164, "Every head signed it. Over each other.", "We did not laugh. Well, one of us."),
	Jellyfish = row(90, "Net", "Flash", "Lamp with opinions", 165, "It switches itself off when you lie.", "I am feeling a little light."),
	Centipede = row(95, "Trap", "Slip", "Odd shoe, left", 166, "The other ninety-nine are still looking for it.", "I am not late. I am long."),
	SkyWhale = row(100, "Horn", "Net", "Pepper mill, half full", 167, "It still tickles.", "You may keep the net. I ate the boat."),
	WalkingVolcano = row(120, "Slip", "Fire", "Warm stomach pill", 168, "Take one after every mountain.", "You call that hot?"),
	Noob = row(40, "Horn", "Crackers", "First day badge", 158, "The name is spelled wrong twice.", "Was that the right button?"),
	Doppelganger = row(68, "Flash", "Slip", "Badge with your photo", 136, "Nobody at the front desk noticed.", "I was about to do that myself."),
} :: { [string]: typeof(row(0, "", "", "", 0, "", "")) }

function Nerve.new(name: string)
	local kind = Nerve.List[name]
	return { kind = kind, left = kind.nerve, max = kind.nerve, falls = 0, wake = 0, missed = -1, hurt = -100, helper = 0, helped = -100, tick = 0 }
end
export type State = typeof(Nerve.new("Ghost"))

function Nerve.step(s: State, now: number): boolean
	local elapsed = now - math.max(s.tick, s.hurt + Nerve.Peace)
	s.tick = now
	if s.wake > 0 then
		if now < s.wake then
			return false
		end
		s.wake, s.max = 0, s.kind.nerve * 0.5
		s.left, s.hurt = s.max, now
		return true
	end
	s.left = math.min(s.max, s.left + math.max(0, elapsed) * 1.5)
	return false
end

function Nerve.miss(s: State, now: number)
	if s.wake == 0 then
		s.missed = now + Nerve.Window
	end
end

function Nerve.hit(s: State, now: number, source: string, by: number?): (number, number)
	if s.wake > 0 or source == s.kind.laughs then
		return 0, 0
	end
	local loss = (Nerve.Loss[source] or Nerve.Loss.Trip) * (if source == s.kind.weak then 2 else 1) * (if now < s.missed then 2 else 1)
	if by then
		if by ~= s.helper and now - s.helped <= Nerve.Help then
			loss *= 1.2
		end
		s.helper, s.helped = by, now
	end
	s.left, s.hurt = math.max(0, s.left - loss), now
	if s.left > 0 then
		return loss, 0
	end
	s.falls += 1
	s.wake = now + Nerve.Down
	return loss, math.round(s.kind.trophy.value * (if s.falls == 1 then 1 elseif s.falls == 2 then 0.4 else 0))
end
return Nerve
