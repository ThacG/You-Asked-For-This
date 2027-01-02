--!strict
-- Holds a character in a pose, on top of whatever animation is playing. Call it every frame from RunService.Stepped.
local Poses = {}

export type Pose = { [string]: CFrame }
local known: { [Model]: { { any } } } = {}

-- Curled up like a ball, for flights.
local BALL = math.rad(105)
Poses.Ball = {
	Root = CFrame.Angles(-0.5, 0, 0), Waist = CFrame.Angles(-0.5, 0, 0), Neck = CFrame.Angles(0.5, 0, 0),
	LeftHip = CFrame.Angles(BALL, 0, 0), RightHip = CFrame.Angles(BALL, 0, 0), LeftKnee = CFrame.Angles(-BALL * 1.1, 0, 0), RightKnee = CFrame.Angles(-BALL * 1.1, 0, 0),
	LeftShoulder = CFrame.Angles(1, 0, 0.2), RightShoulder = CFrame.Angles(1, 0, -0.2), LeftElbow = CFrame.Angles(0.8, 0, 0), RightElbow = CFrame.Angles(0.8, 0, 0),
	LeftAnkle = CFrame.identity, RightAnkle = CFrame.identity,
} :: Pose
-- Arms out, for the way through the air.
Poses.Hero = {
	Root = CFrame.Angles(-1.25, 0, 0), Waist = CFrame.Angles(0.12, 0, 0), Neck = CFrame.Angles(0.75, 0, 0),
	LeftHip = CFrame.Angles(-0.15, 0, -0.08), RightHip = CFrame.Angles(0.5, 0, 0.08), LeftKnee = CFrame.Angles(-0.15, 0, 0), RightKnee = CFrame.Angles(-1.1, 0, 0),
	LeftShoulder = CFrame.Angles(0.5, 0, -0.9), RightShoulder = CFrame.Angles(2.9, 0, 0.1), LeftElbow = CFrame.Angles(0.2, 0, 0), RightElbow = CFrame.Angles(0.05, 0, 0),
	LeftAnkle = CFrame.Angles(-0.5, 0, 0), RightAnkle = CFrame.Angles(-0.4, 0, 0),
} :: Pose
-- Sideways on a board, knees bent, arms out to keep the balance.
Poses.Surf = {
	Root = CFrame.new(0, -0.45, 0) * CFrame.Angles(0, 1.15, 0), Waist = CFrame.Angles(-0.3, -0.35, 0), Neck = CFrame.Angles(0.1, -0.75, 0),
	LeftHip = CFrame.Angles(0.65, 0, -0.42), RightHip = CFrame.Angles(0.65, 0, 0.42), LeftKnee = CFrame.Angles(-1.05, 0, 0), RightKnee = CFrame.Angles(-1.05, 0, 0),
	LeftShoulder = CFrame.Angles(0.2, 0, -1.25), RightShoulder = CFrame.Angles(0.2, 0, 1.25), LeftElbow = CFrame.Angles(0.35, 0, 0), RightElbow = CFrame.Angles(0.35, 0, 0),
	LeftAnkle = CFrame.Angles(0.4, 0, 0.35), RightAnkle = CFrame.Angles(0.4, 0, -0.35),
} :: Pose

-- Both arms up, legs together and a little behind.
Poses.Hang = {
	Root = CFrame.identity, Waist = CFrame.Angles(0.08, 0, 0), Neck = CFrame.Angles(0.2, 0, 0),
	LeftHip = CFrame.Angles(-0.25, 0, 0.04), RightHip = CFrame.Angles(0.15, 0, -0.04), LeftKnee = CFrame.Angles(-0.7, 0, 0), RightKnee = CFrame.Angles(-0.4, 0, 0),
	LeftShoulder = CFrame.Angles(2.95, 0, 0.12), RightShoulder = CFrame.Angles(3.05, 0, -0.12), LeftElbow = CFrame.Angles(0.15, 0, 0), RightElbow = CFrame.Angles(0.1, 0, 0),
	LeftAnkle = CFrame.Angles(-0.4, 0, 0), RightAnkle = CFrame.Angles(-0.4, 0, 0),
} :: Pose
-- On a bench, hands on the knees.
Poses.Bench = {
	Root = CFrame.identity, Waist = CFrame.Angles(0.06, 0, 0), Neck = CFrame.Angles(0.05, 0, 0),
	LeftHip = CFrame.Angles(1.5, 0, -0.06), RightHip = CFrame.Angles(1.5, 0, 0.06), LeftKnee = CFrame.Angles(-1.35, 0, 0), RightKnee = CFrame.Angles(-1.35, 0, 0),
	LeftShoulder = CFrame.Angles(0.6, 0, -0.05), RightShoulder = CFrame.Angles(0.6, 0, 0.05), LeftElbow = CFrame.Angles(0.45, 0, 0), RightElbow = CFrame.Angles(0.45, 0, 0),
	LeftAnkle = CFrame.Angles(-0.1, 0, 0), RightAnkle = CFrame.Angles(-0.1, 0, 0),
} :: Pose

local function jointsOf(character: Model): { { any } }
	local list = known[character]
	if not list or #list < 13 then -- parts may still arrive
		list = {}
		for _, item in character:GetDescendants() do
			if (Poses.Ball[item.Name] or item.Name == "RightWrist") and (item:IsA("Motor6D") or item:IsA("AnimationConstraint")) then
				table.insert(list, { item, item.Name })
			end
		end
		known[character] = list
		character.Destroying:Once(function()
			known[character] = nil
		end)
	end
	return list
end

-- lift: how many studs the whole body is drawn above where it really stands.
function Poses.apply(character: Model, pose: Pose, share: number, from: Pose?, lift: number?)
	for _, joint in jointsOf(character) do
		local goal = pose[joint[2]]
		if goal then -- only some say what the wrist does
			local was = from and from[joint[2]] or joint[1].Transform
			joint[1].Transform = was:Lerp(if lift and joint[2] == "Root" then CFrame.new(0, lift, 0) * goal else goal, share)
		end
	end
end

return Poses
