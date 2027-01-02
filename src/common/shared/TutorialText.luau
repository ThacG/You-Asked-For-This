--!strict
-- What the boss says about the training, where he talks, and what a key is called. The training itself has its words in run/shared/Training.
-- The boss is a big purple monster in a tie: gruff, warm and a little overwhelmed. He uses short sentences and easy words.
local Text = {}

-- Keys -------------------------------------------------------------------------------------------------------------------------------------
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

-- The strip, the card and the tag, wherever the boss talks ---------------------------------------------------------------------------------
Text.Talk = { Name = "THE BOSS", Skip = "SKIP" }
Text.Offer = { text = "New here? Try one small job. Two minutes!", mood = "Happy", yes = "SHOW ME", no = "LATER" }
Text.Setting = { name = "First day at work", go = "START", text = "One small real job with a few hints. It takes two minutes." }
Text.Lobby = { Going = "The boss is on the way...", Busy = "Step off the capsule first.", Trip = "The elevator is stuck. Please try again." } :: { [string]: string }

-- Every line the boss says, by its key. A list with the same keys can take the place of some of them, see Common.Talk on the server.
function Text.lines(): { [string]: string }
	return { Offer = Text.Offer.text }
end

-- A line of ours, or what stands in its place.
function Text.line(key: string, instead: { [string]: string }?): string
	return (instead and instead[key]) or Text.lines()[key] or ""
end

return Text
