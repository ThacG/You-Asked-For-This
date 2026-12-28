-- Greybox test floor. No remote event accepts player-supplied progress.
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local Contract = require(RS:WaitForChild("Contracts"):WaitForChild("Contract"))
local floor = Instance.new("Folder")
floor.Name = "ShiftPrototype"
floor.Parent = workspace
local function block(name, size, position, colour)
    local p = Instance.new("Part")
    p.Name, p.Size, p.Position, p.Color = name, size, position, Color3.fromHex(colour)
    p.Anchored = true
    p.TopSurface = Enum.SurfaceType.Smooth
    p.Parent = floor
    return p
end

local v = Vector3.new
block("Market",v(76,1,96),v(0,8,0),"A7C4CF")
local lift = block("Lift",v(18,0.4,12),v(0,8.7,40),"41E9A3")
lift.Material = Enum.Material.Neon
block("Back",v(18,11,1),v(0,14,46),"293550")
for _, side in ipairs({-1,1}) do
    block("Door",v(1,11,12),v(side*9,14,40),"404968")
    for x=1,2 do
        for z=-24,20,22 do
            local pos=v(side*x*13,11,z)
            block("Shelf",v(5,5,14),pos,"494C74")
            for i=1,5 do
                block("Box",v(3,2,2),pos+v(0,3.5,i*2.5-7.5),i%2==0 and "FF9979" or "FFC95C")
            end
        end
    end
end
local function position(player)
    local c=player.Character
    local root=c and c:FindFirstChild("HumanoidRootPart")
    local h=c and c:FindFirstChildOfClass("Humanoid")
    if root and h and h.Health>0 then return root.Position end
end
local LIFT_Z, SETBACK_Z, FALL_Y = 40, -23, 6
local current
local function spawn(player)
    -- Returning to the lift after the catch would extract immediately, so apply the hazard setback instead.
    local z = current and current.phase=="returning" and SETBACK_Z or LIFT_Z
    if player.Character then player.Character:PivotTo(CFrame.new(0,13,z)) end
end
local function join(player)
    player.CharacterAdded:Connect(function(c)
        if not c:WaitForChild("HumanoidRootPart",10) then return end
        -- Roblox moves new characters to the default spawn after this event fires.
        task.wait()
        if player.Character==c then spawn(player) end
    end)
    spawn(player)
end
Players.PlayerAdded:Connect(join)
for _,p in ipairs(Players:GetPlayers()) do join(p) end

local function shift(seed)
    local spec=Contract.roll(seed)
    local round=Contract.begin(spec,time())
    current=round
    local duck=spec.target=="Duck"
    local spot=v(math.random(-5,5),10.5,-35)
    local bird=block(spec.target,v(3,3,3),spot,duck and "FFE345" or "FFFFEF")
    bird.Shape=Enum.PartType.Ball
    local beak=block("Beak",v(1,0.5,1),spot+v(0,0,1.4),"FF943B")
    if not duck then block("Comb",v(1,0.8,0.5),spot+v(0,1.5,0),"EA4558").Parent=bird end
    beak.Parent=bird
    for _,x in ipairs({-0.6,0.6}) do
        block("Eye",v(0.27,0.3,0.3),spot+v(x,0.55,1.25),"192438").Parent=bird
    end
    local prompt=Instance.new("ProximityPrompt")
    prompt.ObjectText=spec.target
    prompt.ActionText=spec.objective
    prompt.MaxActivationDistance=8
    prompt.HoldDuration=0.35
    prompt.Parent=bird
    prompt.Triggered:Connect(function(player)
        local pos=position(player)
        if round.phase=="search" and pos and (pos-spot).Magnitude<=9 then
            Contract.step(round,time(),"catch",true)
            bird:Destroy()
        end
    end)
    local enemy
    if spec.hazard=="Microwave" then
        enemy=block("Hot microwave",v(6,4,4),v(0,11,0),"EF4364")
        enemy.CanCollide=false
        enemy.Material=Enum.Material.Neon
    end
    for _,p in ipairs(Players:GetPlayers()) do spawn(p) end
    while true do
        local now=time()
        Contract.step(round,now,"tick")
        if enemy then enemy.Position=v(math.sin(now*1.6)*31,11,9) end
        for _,p in ipairs(Players:GetPlayers()) do
            local pos=position(p)
            if pos then
                if pos.Y<FALL_Y then
                    spawn(p)
                elseif enemy and (pos-enemy.Position).Magnitude<5 then
                    p.Character:PivotTo(CFrame.new(0,13,round.phase=="search" and 32 or SETBACK_Z))
                elseif math.abs(pos.X)<9 and math.abs(pos.Z-40)<6 and math.abs(pos.Y-12)<5 then
                    Contract.step(round,now,"extract",true)
                end
            end
        end
        if round.phase=="won" or round.phase=="lost" then break end
        local goal=round.phase=="search" and (spec.objective.." the "..spec.target.." at the far end") or "Anyone • Return to the green lift!"
        RS:SetAttribute("Shift",string.format("%ds  •  %s%s",math.ceil(round.deadline-now),goal,enemy and "  •  Dodge red!" or ""))
        task.wait(0.1)
    end
    RS:SetAttribute("Shift",round.phase=="won" and "Contract complete!  •  Next shift in 5s" or "Time up!  •  Next shift in 5s")
    bird:Destroy()
    if enemy then enemy:Destroy() end
    task.wait(5)
end

local seed=0
while true do
    while #Players:GetPlayers()==0 do task.wait(1) end
    shift(seed)
    seed=(seed+5)%16
end
