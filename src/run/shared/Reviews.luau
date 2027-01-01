--!strict
-- The review after a contract that was won: an opening for the stars, the best or the worst moment, and a sentence of its own. All of them
-- are ours, nothing is made up by an AI. They tease the company and the job, never the players. Pure rules.
local Wishes = require(script.Parent.Wishes)

local Reviews = {}

-- What the server has counted: see Care for most of them. left: share of the time that was left. mates: size of the crew.
export type Facts = { drops: number, throws: number, hits: number, wet: number, loud: number, hands: number, held: number, danger: number, jumps: number, hurry: number, still: number, walk: number, rest: number, water: number, left: number, broken: number, downs: number, mates: number }

Reviews.Openings = {
	{ "One star. I counted twice.", "One star, and I kept the change.", "One star for finding the door.", "One star. It was lonely up there.", "One star. My lawyer is a pillow.", "One star. I had hoped for a taxi.", "One star. I want to speak to gravity." },
	{ "Two stars. Both are wobbling.", "Two stars, and one is for the capsule.", "Two stars. I have had softer parcels.", "Two stars. I will walk next time.", "Two stars. It was an experience.", "Two stars. I asked for a blanket.", "Two stars. We still speak." },
	{ "Three stars. Exactly average.", "Three stars. I have no questions.", "Three stars. It was a trip.", "Three stars, like the stapler I know.", "Three stars. I arrived, and so did my legs.", "Three stars. Fine is a word.", "Three stars. My aunt would say four." },
	{ "Four stars. I was nearly impressed.", "Four stars. Please tell your boss.", "Four stars. I hardly noticed the danger.", "Four stars. The fifth one is in the post.", "Four stars. I would be lost again.", "Four stars. Very decent arms.", "Four stars. I have told my friends." },
	{ "Five stars. I cried a little.", "Five stars. Promote these people.", "Five stars! I am moving in.", "Five stars, and I never give five.", "Five stars. Better than my holiday.", "Five stars. I want to be lost every week.", "Five stars. Frame this." },
} :: { { string } }

type Moment = { weight: number, when: (Facts) -> boolean, lines: { string } }
local function moment(weight: number, when: (Facts) -> boolean, ...: string): Moment
	return { weight = weight, when = when, lines = { ... } }
end

-- The heavier one is told. Each holds for things that were carried, unless it stands under Service.
Reviews.Bad = {
	moment(10, function(f) return f.wet >= 2 end, "I was dropped in water. Twice. I did not pack for that.", "Dropped in the water again and again. I have gills now."),
	moment(9, function(f) return f.wet == 1 end, "I was dropped in water. I had asked for a tour, not a bath.", "There was a bath. Nobody had announced a bath."),
	moment(8, function(f) return f.drops >= 5 end, "I met the floor so often that we are friends now.", "I was dropped five times. I know every tile by name."),
	moment(7, function(f) return f.drops >= 3 end, "Dropped three times. The floor says hello.", "They have six hands and not one grip."),
	moment(6, function(f) return f.throws >= 3 end, "I was thrown around. I have no licence to fly.", "So much flying, and not one tray of peanuts."),
	moment(5, function(f) return f.hits >= 3 end, "Everything out there hit us. Everything.", "We were hit so often that I started a list."),
	moment(4, function(f) return f.hits >= 1 end, "Something hit us on the way. It was not on the map.", "We had a small crash with something with teeth."),
	moment(3, function(f) return f.drops >= 1 end, "I was dropped. Only once, but I noticed.", "There was a short flight down to the floor."),
	moment(2, function(f) return f.left < 0.06 end, "We made it with a second left. My heart did not.", "The doors nearly closed on my good side."),
	moment(2, function(f) return f.loud >= 6 end, "It was louder than the office party.", "I could not hear my own thoughts on the way."),
	moment(1, function(f) return f.still >= 30 end, "We stood around a lot. I know that corner by heart."),
	moment(1, function(f) return f.danger >= 20 end, "The monster came along for most of the way."),
	moment(0, function() return true end, "It was a ride. I have been on rides.", "Nothing broke that cannot be glued."),
} :: { Moment }
Reviews.Good = {
	moment(9, function(f) return f.drops + f.throws == 0 and f.hits == 0 and f.danger >= 15 end, "A monster behind us, and not one shaky hand.", "We were hunted, and I never even wobbled."),
	moment(8, function(f) return f.left >= 0.6 end, "Home so early that the kettle was still cold.", "So quick that I have not aged at all."),
	moment(7, function(f) return f.hands >= 3 and f.drops == 0 end, "Handed from arm to arm like the office kettle. Lovely.", "So many arms, and all of them gentle."),
	moment(6, function(f) return f.walk >= 500 end, "Carried halfway around the world. Nobody complained.", "A very long walk, and the arms never got shorter."),
	moment(6, function(f) return f.water >= 5 and f.wet == 0 end, "We crossed water and I stayed dry. Sailors!", "Through the water, and only the shoes got wet."),
	moment(5, function(f) return f.jumps >= 8 end, "So much jumping. I saw over every shelf."),
	moment(4, function(f) return f.drops + f.throws == 0 and f.hits == 0 end, "Not a bump, not a scratch. Was I ever lost?", "Carried like a full cup of tea."),
	moment(3, function(f) return f.rest >= 8 and f.drops == 0 end, "I was set down gently and picked up again. Manners!"),
	moment(2, function(f) return f.loud == 0 end, "So quiet that I could hear my own thoughts.", "Nobody shouted. I had prepared for shouting."),
	moment(2, function(f) return f.mates == 1 end, "One person, two arms, no complaints."),
	moment(1, function(f) return f.left < 0.06 end, "We slid in at the last second, like in a film."),
	moment(0, function() return true end, "Warm arms and a steady walk.", "They knew the way. Or they hid it well."),
} :: { Moment }
Reviews.Service = {
	Bad = {
		moment(9, function(f) return f.broken >= 10 end, "They did the job. The building did not survive it.", "I ordered a service. I got a demolition."),
		moment(8, function(f) return f.downs >= 3 end, "They kept lying down. I do not pay for naps.", "Half of them slept on the floor. In shifts."),
		moment(7, function(f) return f.loud >= 25 end, "The whole street heard them work.", "So loud that my plants moved out."),
		moment(5, function(f) return f.broken >= 3 end, "A few things are in more pieces than before."),
		moment(4, function(f) return f.downs >= 1 end, "Somebody took a nap on the job."),
		moment(3, function(f) return f.left < 0.1 end, "Done in the very last moment. I had my coat on."),
		moment(0, function() return true end, "They came, they did it, they left crumbs.", "The form was filled in. Mostly."),
	} :: { Moment },
	Good = {
		moment(6, function(f) return f.left >= 0.6 end, "Done before I had found my glasses.", "So quick that I checked whether they had come at all."),
		moment(5, function(f) return f.broken == 0 and f.downs == 0 end, "Nothing broken, nobody lost. Are they new?", "They even left the walls standing."),
		moment(4, function(f) return f.loud <= 3 end, "Quiet as carpet.", "I hardly heard them. My cat was disappointed."),
		moment(0, function() return true end, "Polite people with a strange capsule.", "They wiped their feet. All of them."),
	} :: { Moment },
}

-- What a customer says about the task itself: done well, or just done.
Reviews.Tasks = {
	Photo = { "The %s looks better in the pictures than I do.", "The %s is in the pictures. So is a thumb." },
	Feed = { "The %s is full and has asked for them by name.", "The %s is full. The floor ate, too." },
	Collect = { "Every %s is back. I had only missed half of them.", "Every %s is back. Some look surprised." },
	Deliver = { "The %s signed with a smile.", "The %s signed. With a sigh." },
	Guard = { "The %s has never felt so safe.", "The %s was guarded. Mostly by luck." },
	Pinata = { "The %s calls it the best party of the year.", "The %s liked the sweets. The rest, less." },
	Rainbow = { "The %s has changed its wallpaper to your rainbow.", "The %s says one colour was missing." },
} :: { [string]: { string } }

local function pick(list: { string }, seed: number): string
	return list[seed % #list + 1]
end

local function tell(list: { Moment }, facts: Facts, seed: number): string
	local best: Moment? = nil
	for _, one in list do
		if one.when(facts) and (not best or one.weight > best.weight) then
			best = one
		end
	end
	return pick((best :: Moment).lines, seed)
end

-- From the thing itself. fulfilled: its wish, see Care.
function Reviews.write(target: string, stars: number, fulfilled: boolean, facts: Facts, seed: number): { text: string, own: string }
	local wish = Wishes.of(target)
	local own = if not wish then "" elseif fulfilled then wish.good else wish.bad
	return { text = `{pick(Reviews.Openings[stars], seed)} {tell(if stars <= 3 then Reviews.Bad else Reviews.Good, facts, seed // 7)}`, own = own }
end

-- From the customer. name: of the thing it was about.
function Reviews.serve(task: string, name: string, stars: number, facts: Facts, seed: number): { text: string, own: string }
	local lines = Reviews.Tasks[task] or { "It is done.", "It is done. Somehow." }
	return {
		text = `{pick(Reviews.Openings[stars], seed)} {tell(if stars <= 3 then Reviews.Service.Bad else Reviews.Service.Good, facts, seed // 7)}`,
		own = (string.gsub(lines[if stars >= 4 then 1 else 2], "%%s", string.lower(name))),
	}
end

return Reviews
