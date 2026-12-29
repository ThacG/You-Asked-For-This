--!strict
-- A word nobody put on our list: Roblox's AI says which of our things is closest. It only ever picks from our list, and nothing it
-- writes is shown to anyone. Words get here after the text filter. No answer in time means the word is replaced, as before.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Blanks = require(ReplicatedStorage.Run.Blanks)

local GuessService = {}

local minds: { [string]: any } = {} -- one for every blank
local memory: { [string]: string } = {} -- blank and word to what it was. "" when there is nothing close.

local function ask(blank: string, word: string): string?
	local key = `{blank}/{string.lower(word)}`
	if memory[key] then
		return if memory[key] ~= "" then memory[key] else nil
	end
	local mind = minds[blank]
	if not mind then
		mind = Instance.new("TextGenerator") :: any
		mind.Name, mind.SystemPrompt, mind.Temperature, mind.TopP, mind.Seed = blank .. "Guess", Blanks.brief(blank), 0.4, 0.5, 7
		mind.Parent = script
		minds[blank] = mind
	end
	local ok, answer = pcall(function()
		return mind:GenerateTextAsync({ UserPrompt = `Word: {word}`, MaxTokens = 40 }).GeneratedText
	end)
	if not ok or type(answer) ~= "string" then
		return nil -- it may work next time
	end
	memory[key] = Blanks.sorted(blank, answer) or ""
	return if memory[key] ~= "" then memory[key] else nil
end

-- Fills in what is closest, for every word without an id. Yields, but never longer than this.
function GuessService.Near(words: { [string]: any }, seconds: number)
	local open, stop = 0, os.clock() + seconds
	local late = false
	for blank, word in words do
		if not word.id then
			open += 1
			task.spawn(function()
				local id = ask(blank, word.word)
				if id and not late then
					word.id, word.near = id, true
				end
				open -= 1
			end)
		end
	end
	while open > 0 and os.clock() < stop do
		task.wait(0.05)
	end
	late = true
end

return GuessService
