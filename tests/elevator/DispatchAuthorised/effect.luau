return function(cast)
	local run = game:GetService("RunService")
	local button = workspace.DG_ImportTests.Panel.Floor_04
	local origin = button.CFrame * CFrame.new(0, 0, 0.04)
	local mint = Color3.fromRGB(101, 245, 190)
	local function make(size, color)
		local p = Instance.new("Part")
		p.Size = size
		p.Color = color
		p.Transparency = 1
		p.Anchored = true
		p.CanQuery, p.CanTouch, p.CanCollide, p.CastShadow = false, false, false, false
		p.Material = Enum.Material.Neon
		p.Parent = cast.folder
		return p
	end
	local contact = make(Vector3.new(0.03, 0.24, 0.24), Color3.fromRGB(255, 202, 56))
	contact.Shape = Enum.PartType.Cylinder
	contact.CFrame = origin * CFrame.Angles(0, math.pi / 2, 0)
	local wave = make(Vector3.one, mint)
	wave.CFrame = origin
	local ring = Instance.new("SpecialMesh")
	ring.MeshType = Enum.MeshType.FileMesh
	ring.MeshId = "flare://wave"
	ring.Parent = wave
	local runners = {}
	for i = 1, 2 do
		runners[i] = make(Vector3.new(0.025, 0.19, 0.025), Color3.fromRGB(57, 138, 255))
	end
	local glow = Instance.new("BillboardGui")
	glow.Size = UDim2.fromScale(0.65, 0.65)
	glow.Adornee = button
	glow.StudsOffsetWorldSpace = Vector3.new(0, 0, 0.08)
	glow.Parent = cast.folder
	local image = Instance.new("ImageLabel")
	image.Size = UDim2.fromScale(1, 1)
	image.BackgroundTransparency = 1
	image.Image = "flare://pulse"
	image.ImageColor3 = mint
	image.Parent = glow
	local function draw()
		local t = workspace:GetServerTimeNow() - cast.start
		contact.Transparency = t >= 0 and t < 0.15 and 0.28 + 0.7 * t / 0.15 or 1
		local u = math.clamp((t - 0.15) / 0.25, 0, 1)
		for i, p in runners do
			p.Transparency = cast.reduced and 1 or 1 - 0.95 * math.sin(math.pi * u)
			p.CFrame = origin * CFrame.new(i == 1 and -0.796 or 0.296, 0.72 * u, -0.046)
		end
		local v = math.clamp((t - 0.7) / 0.4, 0, 1)
		wave.Transparency = cast.reduced and 1 or 1 - 0.83 * math.sin(math.pi * v)
		ring.Scale = Vector3.one * (0.28 + 0.5 * v)
		image.ImageTransparency = 1 - 0.7 * math.sin(math.pi * v)
	end
	draw()
	local conn = run.Heartbeat:Connect(draw)
	return function()
		conn:Disconnect()
	end
end
