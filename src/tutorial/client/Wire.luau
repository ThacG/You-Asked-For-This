--!strict
-- The line to LessonService. The server sends everything it knows after every change, and the newest view is kept here.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Steps = require(ReplicatedStorage:WaitForChild("Tutorial"):WaitForChild("Steps"))

local Wire = {}

export type View = {
	origin: Vector3, room: number, task: string?, mug: Steps.Mug, mugAt: Vector3?, hen: Steps.Hen, word: string?, about: string?,
	ends: number?, extra: number, over: boolean, reward: { [string]: any }?, lines: { [string]: string }?,
}
Wire.view = nil :: View?
Wire.lines = {} :: { [string]: string } -- other lines for the boss that came so far, see Common.Talk on the server

local folder = ReplicatedStorage:WaitForChild("Lesson")
local said, act = folder:WaitForChild("Said") :: RemoteEvent, folder:WaitForChild("Act") :: RemoteEvent
local views: { (View, View?) -> () } = {}
local others: { (string, any) -> () } = {}
local started = false

-- Called with every new view and the one before. Somebody who asks late gets the newest at once.
function Wire.follow(act_: (View, View?) -> ())
	table.insert(views, act_)
	if Wire.view then
		task.spawn(act_, Wire.view, nil)
	end
end

-- Called with everything else: Notice, Bump, Spot, Deeper, Empty and Stay.
function Wire.hear(act_: (string, any) -> ())
	table.insert(others, act_)
end

function Wire.ask(what: string, value: any)
	act:FireServer(what, value)
end

-- The task as Steps sees it, so that both sides read the same rules.
function Wire.state(view: View): Steps.State
	local room = Steps.Rooms[view.room]
	return {
		room = view.room, task = if view.task then table.find(room.tasks, view.task) or 1 else #room.tasks, mug = view.mug, hen = view.hen, word = view.word, about = view.about,
		ends = view.ends, extra = view.extra, bumps = 0, over = view.over,
	}
end

function Wire.start()
	if started then
		return
	end
	started = true
	said.OnClientEvent:Connect(function(what: string, value: any)
		if what == "View" then
			local before = Wire.view
			Wire.view = value
			for key, text in value.lines or {} do
				Wire.lines[key] = text
			end
			for _, one in views do
				task.spawn(one, value, before)
			end
		else
			for _, one in others do
				task.spawn(one, what, value)
			end
		end
	end)
	task.spawn(function()
		while not Wire.view do -- the first one may come before the server knows us
			act:FireServer("Ready")
			task.wait(2)
		end
	end)
end

return Wire
