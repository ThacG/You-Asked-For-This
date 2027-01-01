--!strict
-- The questions of the quiz. Each one is a row of signs, a line, and two answers. Simple enough for anybody who can count to ten, and
-- never decided by colour alone. Signs: every one of them is in the game's font.
local Quiz = {}

export type Question = { ask: string, show: string, right: { string }, wrong: { string } } -- each answer: a big sign and a word under it

local function row(ask: string, show: string, right: { string }, wrong: { string }): Question
	return { ask = ask, show = show, right = right, wrong = wrong }
end

Quiz.List = {
	-- counting
	row("How many stars?", "★ ★ ★", { "3", "three" }, { "4", "four" }),
	row("How many hearts?", "♥ ♥ ♥ ♥ ♥", { "5", "five" }, { "6", "six" }),
	row("How many triangles?", "▲ ● ▲ ● ▲ ▲", { "4", "four" }, { "2", "two" }),
	row("How many circles?", "● ■ ● ■ ■", { "2", "two" }, { "3", "three" }),
	row("How many notes?", "♪ ♪ ♪ ♪ ♪ ♪", { "6", "six" }, { "5", "five" }),
	row("How many squares?", "■ ▲ ★ ♥", { "1", "one" }, { "4", "four" }),
	row("How many signs in all?", "★ ♥ ● ▲ ■ ♪ ★", { "7", "seven" }, { "6", "six" }),
	-- more or less
	row("What is there more of?", "♥ ★ ♥ ★ ♥", { "♥", "hearts" }, { "★", "stars" }),
	row("What is there less of?", "● ● ● ■ ● ■", { "■", "squares" }, { "●", "circles" }),
	row("What is there more of?", "▲ ■ ▲ ■ ■ ■", { "■", "squares" }, { "▲", "triangles" }),
	row("Which number is bigger?", "4    9", { "9", "nine" }, { "4", "four" }),
	row("Which number is smaller?", "7    2", { "2", "two" }, { "7", "seven" }),
	-- what comes next
	row("What comes next?", "★ ♥ ★ ♥ ★", { "♥", "heart" }, { "★", "star" }),
	row("What comes next?", "● ● ■ ● ● ■ ●", { "●", "circle" }, { "■", "square" }),
	row("What comes next?", "1  2  3  4", { "5", "five" }, { "6", "six" }),
	row("What comes next?", "2  4  6  8", { "10", "ten" }, { "9", "nine" }),
	row("What comes next?", "▲ ▼ ▲ ▼", { "▲", "up" }, { "▼", "down" }),
	row("What comes next?", "5  4  3  2", { "1", "one" }, { "3", "three" }),
	-- shapes
	row("Which one has three corners?", "▲ ■", { "▲", "triangle" }, { "■", "square" }),
	row("Which one can roll?", "■ ●", { "●", "ball" }, { "■", "box" }),
	row("Which one has four corners?", "▲ ■", { "■", "square" }, { "▲", "triangle" }),
	row("Which one does not belong?", "★ ★ ● ★ ★", { "●", "circle" }, { "★", "star" }),
	row("Which one is missing?", "1  2  ?  4", { "3", "three" }, { "5", "five" }),
	row("Which one points up?", "▼ ▲", { "▲", "this one" }, { "▼", "that one" }),
	-- small sums
	row("How much is that?", "2 + 2", { "4", "four" }, { "5", "five" }),
	row("How much is that?", "★ ★ + ★", { "3", "three stars" }, { "2", "two stars" }),
	row("How much is that?", "5 - 1", { "4", "four" }, { "6", "six" }),
	row("How much is that?", "♥ ♥ ♥ + ♥ ♥ ♥", { "6", "six hearts" }, { "5", "five hearts" }),
	-- office life
	row("What plays music?", "♪", { "RADIO", "a radio" }, { "CHAIR", "a chair" }),
	row("Where do you carry the loot?", "★ → ?", { "CAPSULE", "to the capsule" }, { "MONSTER", "to the monster" }),
	row("What does a duck say?", "?", { "QUACK", "quack" }, { "MOO", "moo" }),
	row("What do you do when the doors close?", "▶ ◀", { "RUN", "run aboard" }, { "NAP", "take a nap" }),
} :: { Question }

-- Which question this is, and on which side its right answer stands. No question twice in one contract. The same for everybody.
function Quiz.pick(seed: number, index: number): (number, boolean) -- the second: is the right answer on the right?
	local order = {}
	for i = 1, #Quiz.List do
		order[i] = i
	end
	Random.new(seed * 7 + 5):Shuffle(order)
	return order[index % #order + 1], Random.new(seed * 13 + index * 31):NextNumber() < 0.5
end

return Quiz
