--!strict
-- The one place clients read a run from: attributes on ReplicatedStorage.RunState, plus notices to a single player.
local HttpService = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local StateService = { Hunt = nil :: any }
local folder: Configuration, notice: RemoteEvent

function StateService.Init()
	folder = Instance.new("Configuration")
	folder.Name = "RunState"
	StateService.Request = Instance.new("RemoteEvent")
	StateService.Request.Name, StateService.Request.Parent = "Request", folder
	StateService.Look = Instance.new("UnreliableRemoteEvent") -- only used while something hunts that stops when it is looked at
	StateService.Look.Name, StateService.Look.Parent = "Look", folder
	StateService.Steer = Instance.new("UnreliableRemoteEvent") -- whoever drives the tractor or the rover: steering -1 left to 1 right, gas -1 back to 1 ahead and the number of the message. Or "Horn", or "Off" from any seat. See FarmActs and MoonActs
	StateService.Steer.Name, StateService.Steer.Parent = "Steer", folder
	StateService.Vine = Instance.new("RemoteEvent") -- "Grab" with the number of a vine, or "Drop". Back comes "No", see JungleActs
	StateService.Vine.Name, StateService.Vine.Parent = "Vine", folder
	StateService.Pool = Instance.new("RemoteEvent") -- "Slide" with its number and whether they ran, "Hold" with a number, "Duck", "Off". Back comes "No", see PoolActs
	StateService.Pool.Name, StateService.Pool.Parent = "Pool", folder
	StateService.Zoo = Instance.new("RemoteEvent") -- "View" with where the hunters and the target are, only to whoever stands on the lookout, see ZooActs
	StateService.Zoo.Name, StateService.Zoo.Parent = "Zoo", folder
	StateService.Rides = Instance.new("RemoteEvent") -- "View" with where the hunters and the target are, only to whoever is at the top of the big wheel, see RideActs
	StateService.Rides.Name, StateService.Rides.Parent = "Rides", folder
	StateService.Cruise = Instance.new("RemoteEvent") -- "Lamp" to hang on to the chandelier, or "Off". Back comes "No", see CruiseActs
	StateService.Cruise.Name, StateService.Cruise.Parent = "Cruise", folder
	StateService.Gear = Instance.new("RemoteEvent") -- what an item or ability does, to every screen, see Gears/Reach
	StateService.Gear.Name, StateService.Gear.Parent = "Gear", folder
	StateService.Hunt = Instance.new("RemoteEvent")
	StateService.Hunt.Name, StateService.Hunt.Parent = "Hunt", folder
	notice = Instance.new("RemoteEvent")
	notice.Name, notice.Parent = "Notice", folder
	folder.Parent = ReplicatedStorage
end

StateService.Look = nil :: any
StateService.Steer = nil :: any
StateService.Vine = nil :: any
StateService.Pool = nil :: any
StateService.Zoo = nil :: any
StateService.Rides = nil :: any
StateService.Cruise = nil :: any
StateService.Gear = nil :: any
StateService.Request = nil :: any -- set in Init, listened to by RunDirector

function StateService.Set(name: string, value: any)
	folder:SetAttribute(name, value)
end

function StateService.SetTable(name: string, value: any)
	folder:SetAttribute(name, HttpService:JSONEncode(value))
end

function StateService.Tell(player: Player, reason: string, detail: any?)
	notice:FireClient(player, reason, detail)
end

return StateService
