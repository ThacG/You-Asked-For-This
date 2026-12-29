--!strict
-- Counts words the game does not know and packs them for the trip to the studio. Pure rules, WordService does the sending.
-- Only a blank, a word and a number: never who wrote it.
local Words = {}

export type Batch = { batch: string, words: { { blank: string, word: string, n: number } } }
export type Box = { [string]: { [string]: number } }

Words.Most = 40 -- different words in one batch
Words.Keep = 50 -- batches that may wait when nobody answers. The oldest go first.

function Words.add(box: Box, blank: string, word: string)
	local list = box[blank] or {}
	word = string.lower(word)
	list[word] = math.min((list[word] or 0) + 1, 50)
	box[blank] = list
end

-- Empties the box at the end of the queue. Each batch has its own name, so one that arrives twice counts once.
function Words.pack(box: Box, queue: { Batch }, name: () -> string)
	local open: Batch? = nil
	for blank, list in box do
		for word, n in list do
			if not open or #open.words >= Words.Most then
				open = { batch = name(), words = {} }
				table.insert(queue, open :: Batch)
			end
			table.insert((open :: Batch).words, { blank = blank, word = word, n = n })
		end
	end
	table.clear(box)
	while #queue > Words.Keep do
		table.remove(queue, 1)
	end
end

-- What to do after an answer: "done", "drop" when the studio will never take it, or "keep" to try again later.
function Words.after(answered: boolean, status: number): string
	if not answered or status == 401 or status >= 500 or status == 429 or status == 408 then
		return "keep"
	end
	return if status >= 200 and status < 300 then "done" elseif status == 400 or status == 413 then "drop" else "keep"
end

return Words
