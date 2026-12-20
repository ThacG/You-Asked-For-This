local rs=game:GetService("ReplicatedStorage")
local ui=Instance.new("ScreenGui")
ui.Name="ShiftHUD"
ui.ResetOnSpawn=false
ui.Parent=game:GetService("Players").LocalPlayer:WaitForChild("PlayerGui")
local title=Instance.new("TextLabel")
title.AnchorPoint=Vector2.new(0.5,0)
title.Position=UDim2.fromScale(0.5,0.03)
title.Size=UDim2.fromScale(0.88,0.09)
title.BackgroundColor3=Color3.fromHex("202440")
title.TextColor3=Color3.fromHex("FFF4D3")
title.TextScaled=true
title.TextWrapped=true
title.Font=Enum.Font.GothamBold
Instance.new("UICorner",title)
local limits=Instance.new("UITextSizeConstraint",title)
limits.MaxTextSize=26
title.Parent=ui
local function refresh()
    title.Text=rs:GetAttribute("Shift") or "Clocking in…"
end
rs:GetAttributeChangedSignal("Shift"):Connect(refresh)
refresh()
