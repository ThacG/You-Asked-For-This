--!strict
-- A floor that was just mopped: the lamps shine in it, phones included. The red pen can also wipe it dry again in the middle of a contract.
local Shine = {}

local function wipe(thing: any, name: string, wet: number?)
	local dry = thing:GetAttribute("Dry") or thing[name]
	thing:SetAttribute("Dry", dry)
	thing[name] = wet or dry
end

-- mirror: how much the floor itself reflects. art: how much of it is seen through its pictures.
function Shine.set(folder: Instance, wet: boolean, mirror: number, art: number)
	for _, part in folder:GetDescendants() do
		if part:IsA("BasePart") and part.Name == "Floor" then
			wipe(part, "Reflectance", if wet then mirror else nil)
			for _, picture in part:GetChildren() do
				if picture:IsA("Texture") then
					wipe(picture, "Transparency", if wet then art else nil)
				end
			end
		end
	end
end

return Shine
