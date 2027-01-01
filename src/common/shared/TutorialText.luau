--!strict
-- Every word of the tutorial, in all three places. The boss is a big purple monster in a tie: gruff, warm and a little overwhelmed. He uses
-- short sentences and words a nine-year-old reads easily. {Jump} and the like become the right key of the device in use, see fill.
local Text = {}

export type Line = { text: string, mood: string?, sound: string? }
export type Task = { list: string, say: { Line }?, hint: string } -- list: on the checklist. say: spoken first. hint: stays while they do it
export type Device = "Keyboard" | "Gamepad" | "Touch"

-- What to press ---------------------------------------------------------------------------------------------------------------------------
-- %Name is a key, written the way this keyboard or controller calls it. The second words are for people whose key works by single presses.
type Way = { Keyboard: string, Gamepad: string, Touch: string, once: string? }
Text.Ways = {
	Walk = { Keyboard = "Use %W %A %S %D.", Gamepad = "Use the left stick.", Touch = "Slide your left thumb." },
	Look = { Keyboard = "Hold the right mouse button and move.", Gamepad = "Use the right stick.", Touch = "Slide your right thumb." },
	Use = { Keyboard = "Press %E.", Gamepad = "Press %ButtonX.", Touch = "Tap the tag." },
	Jump = { Keyboard = "Press %Space.", Gamepad = "Press %ButtonA.", Touch = "Tap the jump button." },
	Sprint = { Keyboard = "Hold %LeftShift.", Gamepad = "Press %ButtonL3.", Touch = "Tap SPRINT.", once = "Press %LeftShift." },
	Sneak = { Keyboard = "Hold %C.", Gamepad = "Press %ButtonB.", Touch = "Tap SNEAK.", once = "Press %C." },
	Pocket = { Keyboard = "Press %One.", Gamepad = "Press %ButtonR1.", Touch = "Tap the pocket." },
	Drop = { Keyboard = "Press %G.", Gamepad = "Press %DPadDown.", Touch = "Tap DROP." },
} :: { [string]: Way }

local NAMES = {
	Space = "SPACE", LeftShift = "SHIFT", LeftControl = "CTRL", One = "1", RightShift = "R SHIFT", RightControl = "R CTRL", LeftAlt = "ALT", RightAlt = "R ALT",
	Insert = "INS", Delete = "DEL", Home = "HOME", End = "END", PageUp = "PG UP", PageDown = "PG DN",
	DPadDown = "DOWN on the pad", DPadUp = "UP on the pad", DPadLeft = "LEFT on the pad", DPadRight = "RIGHT on the pad",
	ButtonA = "A", ButtonB = "B", ButtonX = "X", ButtonY = "Y", ButtonRB = "RB", ButtonLB = "LB", ButtonRT = "RT", ButtonLT = "LT", ButtonRS = "RIGHT STICK", ButtonLS = "LEFT STICK",
	ButtonR1 = "R1", ButtonL1 = "L1", ButtonR2 = "R2", ButtonL2 = "L2", ButtonR3 = "RIGHT STICK", ButtonL3 = "LEFT STICK", -- PlayStation from here
	ButtonCross = "CROSS", ButtonCircle = "CIRCLE", ButtonSquare = "SQUARE", ButtonTriangle = "TRIANGLE",
} :: { [string]: string }

-- code: a key of ours. told: what Roblox calls it on this device, which may be empty or a space.
function Text.key(code: string, told: string?): string
	local name = if told and string.find(told, "%S") then told else code
	return NAMES[name] or (if #name <= 2 then string.upper(name) else NAMES[code] or string.upper(name))
end

-- Puts the right keys into a line. once: ways that work by single presses, from the settings. name: what Roblox calls a key.
function Text.fill(line: string, device: Device, once: { [string]: boolean }?, name: ((string) -> string)?): string
	return (string.gsub(line, "{(%a+)}", function(id)
		local way = Text.Ways[id]
		if not way then
			return nil
		end
		local words = if device == "Keyboard" and way.once and once and once[id] then way.once else (way :: any)[device]
		return (string.gsub(words, "%%(%w+)", function(code)
			return Text.key(code, if name then name(code) else nil)
		end))
	end))
end

-- The lesson ------------------------------------------------------------------------------------------------------------------------------
Text.Rooms = { Reception = "RECEPTION", Books = "THE LIBRARY", Shop = "THE SHOP", Dino = "THE TOY ROOM", Yard = "THE YARD", Capsule = "THE CAPSULE" } :: { [string]: string }

Text.Tasks = {
	Walk = {
		list = "WALK", hint = "Come in! {Walk}",
		say = {
			{ text = "Is that my phone? That is my phone!", mood = "Surprised", sound = "PhoneRing" },
			{ text = "Hello! You must be the new one. I am the boss.", mood = "Phone", sound = "PhonePick" },
			{ text = "I have nine phones and no help. So you start today!", mood = "Phone" },
			{ text = "Come in, come in. Show me how you walk.", mood = "Happy", sound = "PhoneHang" },
		},
	},
	Look = { list = "LOOK AROUND", hint = "Good legs! Now look around. {Look}" },
	Bell = {
		list = "RING THE BELL", hint = "Ring the bell on the desk. {Use}",
		say = { { text = "Two eyes, two legs. You are perfect for this job.", mood = "Happy" }, { text = "Ring the bell on the desk. Then it is official." } },
	},
	Jump = {
		list = "JUMP", hint = "Jump over the books. {Jump}",
		say = { { text = "Ding! You are hired. Welcome to the company!", mood = "Happy" }, { text = "Next door we keep the books. Nobody reads them. We jump over them." } },
	},
	Sprint = { list = "RUN", hint = "Nice! Now run to the door. {Sprint}" },
	Take = {
		list = "PICK UP THE MUG", hint = "Pick up the mug. {Use}",
		say = {
			{ text = "Wow! You just ran past two years of paperwork.", mood = "Surprised" },
			{ text = "This is our shop. It is made of cardboard. So is my chair." },
			{ text = "That mug is company property. Pick it up. Gently!", mood = "Happy" },
		},
	},
	Pocket = { list = "PUT IT AWAY", hint = "Now put it into your pocket. {Pocket}" },
	Draw = { list = "TAKE IT OUT", hint = "It is safe in there. Take it out again. {Pocket}" },
	Drop = { list = "DROP IT", hint = "Need a free hand? Drop it. {Drop}" },
	Counter = {
		list = "GO TO THE COUNTER", hint = "Pick up the mug again. {Use}",
		say = { { text = "MY MUG! ON THE FLOOR!", mood = "Angry" }, { text = "Ha! I am joking. Mugs bounce. Bring it to the counter, please.", mood = "Happy" } },
	},
	Write = {
		list = "WRITE ONE WORD", hint = "Write any one word you like.",
		say = {
			{ text = "Beep! Ten dollars for one mug. What you bring home is worth money.", mood = "Surprised" },
			{ text = "Keep it. I put it back into your pocket." },
			{ text = "Now the best part. Every job starts with a form, and YOU fill it in!", mood = "Happy" },
		},
	},
	Sneak = {
		list = "SNEAK", hint = "Move without a sound. {Sneak}",
		say = { -- the first line is about their word, see Word
			{ text = "The form also says: hunted by a dinosaur. That is our wind-up toy." },
			{ text = "It cannot hurt you. It only bumps into people. It is very sorry about it." },
			{ text = "Sneak, and it will not notice you.", mood = "Happy" },
		},
	},
	Pass = { list = "GET PAST THE TOY", hint = "Get to the flag. Hide behind the crate when it looks at you." },
	Catch = {
		list = "CATCH IT", hint = "Run after it, then grab it! {Use}",
		say = {
			{ text = "You made it! The toy did not even say hello.", mood = "Happy" },
			{ text = "There is your %s! Some people say it is a chicken with a sign." },
			{ text = "Every job has one thing to catch. Go on! It gets tired before you do." },
		},
	},
	Carry = {
		list = "CARRY IT HOME", hint = "Carry it to the blue capsule.",
		say = {
			{ text = "Got it! Hold it with both hands. No running with a chicken.", mood = "Happy" },
			{ text = "Oh! The capsule leaves soon. Watch the clock and bring it home!", mood = "Surprised" },
		},
	},
	Home = { list = "PUT IT IN", hint = "Set it down on the pad. {Use}" },
	Choose = {
		list = "HOME OR DEEPER", hint = "Choose HOME.",
		say = {
			{ text = "Everybody is back and nobody is late! Your pockets came along, too.", mood = "Happy" },
			{ text = "After every job you choose. HOME means you keep everything." },
			{ text = "DEEPER pays more, but the next job is harder. If that goes wrong, your finds stay out there." },
		},
	},
} :: { [string]: Task }

-- Instead of the hint of a task, when something else has to be done first.
Text.First = {
	CounterHand = "Now put it on the counter. {Use}",
	MugPocket = "The mug is in your pocket. Take it out first. {Pocket}",
} :: { [string]: string }

-- What the boss thinks of their word. %s is the word.
Text.Word = {
	Chicken = { text = "A CHICKEN! What luck. We have exactly one of those.", mood = "Surprised" },
	Known = { text = "%s! Great idea. We are all out. So I put a sign on a chicken.", mood = "Happy" },
	New = { text = "%s? I have never seen one. So I put a sign on a chicken.", mood = "Surprised" },
	Refused = { text = "I spilled coffee on your word. So I wrote CHICKEN. Nobody will notice.", mood = "Surprised" },
} :: { [string]: Line }

Text.More = { -- the clock has run out. The last one comes again and again
	{ text = "Time is up! Oh, wait. I found another minute in my drawer.", mood = "Surprised" },
	{ text = "Here, one more minute. I have a very big drawer.", mood = "Happy" },
} :: { Line }
Text.Bumps = { "Boing! Back to the door. Try again!", "Boing! The toy says sorry.", "Its spring is getting tired. Now it is slow." }
Text.Deeper = { text = "Brave! I like that. But the first day ends at home. Press HOME.", mood = "Surprised" } :: Line

Text.Notices = {
	Later = "Not yet. One thing at a time!",
	Keep = "Better keep that. It is yours now.",
	Hands = "Both hands are full of chicken.",
	NoHand = "There is nothing in your hand.",
	Far = "A little closer, please.",
	Fallen = "Careful! The desk ends there.",
	Empty = "One word, please. Any word!",
	Trip = "The elevator is stuck. Please try again.",
	NoLobby = "This is only a test. The lobby is not here.",
} :: { [string]: string }

Text.Form = {
	Title = "JOB FORM", Lines = { "CATCH A", "IN A", "HUNTED BY A", "TODAY'S PROBLEM:" }, Given = { "CHICKEN YARD", "WIND-UP DINOSAUR", "CARDBOARD" },
	Ask = "one word", Yours = "THIS ONE IS YOURS", Dice = "ROLL ONE", Hand = "HAND IT IN", Wait = "READING...",
}
Text.Choice = {
	Title = "WHAT NOW?",
	Home = "HOME", HomeLines = "Keep everything.\nFly back to the lobby.",
	Deeper = "DEEPER", DeeperLines = "More money. A harder job.\nYou could lose your finds.",
}
Text.Clock = "CAPSULE LEAVES"
Text.Banner = "YOUR FIRST DAY!" -- hangs over the whole course

-- The end
Text.Diploma = {
	Title = "YOU PASSED!", Name = "This paper says that", Line = "is a real employee and may ring the bell.",
	Next = "WHAT NOW?",
	Rows = { -- a picture of Icons.paper, and what it is about
		{ "Coins", "Sell your finds to the raccoon at the stall." },
		{ "Box", "ITEMS shows all your things and the best of them." },
		{ "Monster", "INDEX is a book of everything you have found." },
		{ "Contract", "DAILY is one odd job, new every day." },
		{ "Clock", "TIME CLOCK has a stamp and parcels for you." },
	},
	Reward = "FIRST PAY: %s", Again = "Good as new! The first pay comes only once.", Late = "The printer is stuck. Your pay comes next time.",
	Go = "TO THE LOBBY", Going = "ON THE WAY...",
	Bye = { text = "I am so proud. I think there is dust in my eyes. All nine of them. No, two.", mood = "Happy" } :: Line,
}

-- The strip, the card and the tag, wherever the boss talks ---------------------------------------------------------------------------------
Text.Talk = { Name = "THE BOSS", Skip = "SKIP" }
Text.Skip = { text = "Leave already? The tour stays in the settings, and your first pay waits for you.", mood = "Surprised", yes = "SKIP THE TOUR", no = "STAY" }
Text.Offer = { text = "New here? I can show you around!", mood = "Happy", yes = "SHOW ME", no = "LATER" }
Text.Setting = { name = "Tour with the boss", go = "START", text = "The boss shows you around again. It takes five minutes." }
Text.Lobby = { Going = "The boss is on the way...", Busy = "Step off the capsule first.", Trip = "The elevator is stuck. Please try again." } :: { [string]: string }

-- Every line the boss says, by a key such as Walk.1 or Walk.hint. A list with the same keys can take the place of some of them, see
-- Common.Talk on the server.
function Text.lines(): { [string]: string }
	local list: { [string]: string } = { Deeper = Text.Deeper.text, Bye = Text.Diploma.Bye.text, Skip = Text.Skip.text, Offer = Text.Offer.text }
	for id, task in Text.Tasks do
		for i, line in task.say or {} do
			list[`{id}.{i}`] = line.text
		end
		list[`{id}.hint`] = task.hint
	end
	for id, text in Text.First do
		list[`First.{id}`] = text
	end
	for id, line in Text.Word do
		list[`Word.{id}`] = line.text
	end
	for i, line in Text.More do
		list[`More.{i}`] = line.text
	end
	for i, text in Text.Bumps do
		list[`Bump.{i}`] = text
	end
	return list
end

-- A line of ours, or what stands in its place. word: for the %s in it.
function Text.line(key: string, instead: { [string]: string }?, word: string?): string
	local text = (instead and instead[key]) or Text.lines()[key] or ""
	return if word then (string.gsub(text, "%%s", function()
		return word
	end)) else text
end

return Text
