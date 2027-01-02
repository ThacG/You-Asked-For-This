--!strict
-- What the server moves a little at a time glides on your screen: the doors of the capsule, platforms that sink, moving walls of the story.
-- The server writes 15 to 30 positions a second, and a part jumps from one to the next. Here every tagged part is drawn between the last
-- positions that arrived, a moment late. Both ends stay exactly what the server said. Tag a part with "Glide" and it is smooth.
-- What everybody can work out from a rule, such as a ride, does not belong here: its controller places it itself before the camera moves.
local CollectionService = game:GetService("CollectionService")
local RunService = game:GetService("RunService")

local LATE = 0.09 -- seconds behind the server. two or three positions have arrived by then
local JUMP = 14 -- studs. whoever moves that far at once is meant to be there at once
local KEPT = 8 -- positions of one part

type Word = { at: number, cframe: CFrame }
type One = { part: BasePart, words: { Word }, shown: CFrame }

local GlideController = {}
local all: { [BasePart]: One } = {}

-- Where it is drawn at that moment, between the words before and after it.
function GlideController.between(words: { { at: number, cframe: CFrame } }, moment: number): CFrame
	local last = words[#words]
	if moment >= last.at then
		return last.cframe
	end
	for i = #words - 1, 1, -1 do
		local a, b = words[i], words[i + 1]
		if moment >= a.at then
			return a.cframe:Lerp(b.cframe, (moment - a.at) / math.max(b.at - a.at, 1e-4))
		end
	end
	return words[1].cframe
end

local function step()
	local now = os.clock()
	for part, one in all do
		local words = one.words
		local said = part.CFrame
		if said ~= one.shown then -- not from here, so the server has spoken
			if (said.Position - one.shown.Position).Magnitude > JUMP then
				table.clear(words)
			elseif #words == 0 then
				table.insert(words, { at = now - LATE, cframe = one.shown })
			end
			table.insert(words, { at = now, cframe = said })
			if #words > KEPT then
				table.remove(words, 1)
			end
		end
		if #words == 0 then
			continue
		end
		local at = GlideController.between(words, now - LATE)
		if part.CFrame ~= at then
			part.CFrame = at
		end
		one.shown = part.CFrame
		if now - LATE >= words[#words].at then -- it rests
			table.clear(words)
		end
	end
end

function GlideController.Start()
	local function meet(item: Instance)
		if item:IsA("BasePart") and not all[item] then
			all[item] = { part = item, words = {}, shown = item.CFrame }
		end
	end
	CollectionService:GetInstanceAddedSignal("Glide"):Connect(meet)
	CollectionService:GetInstanceRemovedSignal("Glide"):Connect(function(item)
		all[item :: any] = nil
	end)
	for _, item in CollectionService:GetTagged("Glide") do
		meet(item)
	end
	RunService:BindToRenderStep("Glide", Enum.RenderPriority.Camera.Value - 6, step) -- before whoever rides on it, and before the camera
	RunService.Stepped:Connect(step) -- and before physics, so that nobody stands on a place it has already left
end

return GlideController
