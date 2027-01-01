--!strict
-- Loads the pictures of the screens ahead, one after the other, once the lobby stands. So the first look at a page is never blank.
local ContentProvider = game:GetService("ContentProvider")
local Common = game:GetService("ReplicatedStorage"):WaitForChild("Common")
local Art = require(Common:WaitForChild("Art")) :: any
local Published = require(Common:WaitForChild("Published")) :: any

local PictureController = {}

function PictureController.Start()
	task.delay(4, function()
		local files = {}
		for file in Published.Pictures do
			if string.match(file, "^Office%u.*%.png$") then
				table.insert(files, file)
			end
		end
		table.sort(files)
		for _, file in files do
			pcall(ContentProvider.PreloadAsync, ContentProvider, { Art.of(file) })
			task.wait(0.1)
		end
	end)
end

return PictureController
