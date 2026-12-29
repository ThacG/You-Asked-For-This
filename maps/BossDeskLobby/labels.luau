-- Review labels for the plain layout. Run in Edit mode after the map import. Not part of the game.
local map = workspace:FindFirstChild("Draft_BossDeskLobby")
assert(map, "Import the map first")
local old = workspace:FindFirstChild("ReviewLabels")
if old then
	old:Destroy()
end
local folder = Instance.new("Folder")
folder.Name = "ReviewLabels"
local function label(text: string, at: Vector3, color: Color3)
	local post = Instance.new("Part")
	post.Name, post.Size, post.Position = text, Vector3.one, at
	post.Anchored, post.CanCollide, post.CanQuery, post.CanTouch, post.Transparency = true, false, false, false, 1
	local gui = Instance.new("BillboardGui")
	gui.Size, gui.MaxDistance, gui.LightInfluence = UDim2.fromScale(16, 4), 400, 0
	local words = Instance.new("TextLabel")
	words.Size, words.BackgroundTransparency = UDim2.fromScale(1, 1), 1
	words.Text, words.TextScaled, words.Font, words.TextColor3 = text, true, Enum.Font.FredokaOne, color
	words.TextStrokeTransparency = 0
	words.Parent = gui
	gui.Parent = post
	post.Parent = folder
end
local names = { "STAPLE EXPRESS", "LATE AGAIN", "PACKED LUNCH", "STICKY SITUATION", "SNOW DAY" }
for id, name in names do
	local sign = map:FindFirstChild("Room" .. id .. "_Sign", true) :: BasePart
	label(name .. "\n0/4", sign.Position + Vector3.new(0, 4.5, 0), Color3.fromRGB(101, 245, 190))
end
for text, at in
	{
		["BONSAI PARK"] = Vector3.new(-88, 40, 18),
		["LEADERBOARD"] = Vector3.new(-46, 60, 80),
		["SHOP\nOpening soon"] = Vector3.new(52, 40, 80),
		["WORKSHOP\nOpening soon"] = Vector3.new(103, 24, 22),
	}
do
	label(text, at, Color3.fromRGB(255, 202, 56))
end
folder.Parent = workspace
