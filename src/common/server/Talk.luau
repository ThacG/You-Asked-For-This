--!strict
-- Lines of the boss that take the place of those in TutorialText. They come from an optional module, ServerScriptService.Extras.Talk, which
-- returns a table with the same keys. Without it, or when it is broken, every line stays as it is.
local ServerScriptService = game:GetService("ServerScriptService")
local TutorialText = require(game:GetService("ReplicatedStorage").Common.TutorialText)

local Talk = {}
Talk.Longest = 300

local loaded: { [string]: string }? = nil

-- Only lines we have, and only text that can be shown.
function Talk.clean(raw: any): { [string]: string }
	local good: { [string]: string } = {}
	if type(raw) == "table" then
		for key in TutorialText.lines() do
			local text = rawget(raw, key)
			if type(text) == "string" and #text <= Talk.Longest and utf8.len(text) and string.find(text, "%S") then
				good[key] = text
			end
		end
	end
	return good
end

-- find: gives back what the module returns. Anything may go wrong in there.
function Talk.read(find: () -> any): { [string]: string }
	local ok, result = pcall(function()
		return Talk.clean(find())
	end)
	if not ok then
		warn("[Talk] the other lines could not be read:", result)
	end
	return if ok then result else {}
end

local function all(): { [string]: string }
	if not loaded then
		loaded = Talk.read(function()
			local extras = ServerScriptService:FindFirstChild("Extras")
			local module = extras and extras:FindFirstChild("Talk")
			return if module and module:IsA("ModuleScript") then (require :: any)(module) else nil
		end)
	end
	return loaded :: { [string]: string }
end

-- Those for these parts of the lesson: "Walk" gives Walk.1, Walk.2 and Walk.hint. A client only gets what it is about to show.
function Talk.of(groups: { string }): { [string]: string }?
	local list, any_ = {}, false
	for key, text in all() do
		if table.find(groups, string.match(key, "^[^%.]+")) then
			list[key], any_ = text, true
		end
	end
	return if any_ then list else nil
end

return Talk
