--!strict
-- What the tutorial may write down: that it was offered, begun and done, and its one reward. The tutorial is a place of its own, called
-- Tutorial (see Atlas), and nothing else in there touches a profile. Everything yields and may be repeated.
local Profile = require(script.Parent.Profile)
local Watcher = require(script.Parent.Watcher)

local Lesson = {}
Lesson.Reward = Profile.Lesson

export type State = { offered: boolean?, begun: boolean?, done: boolean?, paid: boolean?, room: number? } -- room: how many are finished

function Lesson.read(userId: number): State
	return Profile.read(userId).tutorial :: any
end

-- The lobby has asked whether they want to. Returns whether it was the first time.
function Lesson.offer(userId: number): boolean
	return (Profile.lesson(userId, "offered"))
end

function Lesson.begin(userId: number): boolean
	local new = Profile.lesson(userId, "begun")
	Watcher.join(userId, "TutorialBegun")
	return new
end

-- They have finished this room and go on behind it, also another day.
function Lesson.reach(userId: number, room: number)
	Profile.lessonRoom(userId, room)
end

-- Returns whether the reward came with it, which it does once.
function Lesson.finish(userId: number): boolean
	local new = Profile.lesson(userId, "done")
	Watcher.join(userId, "TutorialDone")
	return new
end

return Lesson
