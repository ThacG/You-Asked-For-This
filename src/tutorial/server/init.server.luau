--!strict
-- The tutorial, a place of its own called "Tutorial", see docs/plans/PROGRESSION.md. Everybody is alone in a copy of the course.
local Players = game:GetService("Players")
local ServerScriptService = game:GetService("ServerScriptService")

Players.CharacterAutoLoads = false -- LessonService makes the characters, each at its own flag

local Loader = require(game:GetService("ReplicatedStorage"):WaitForChild("Tutorial"):WaitForChild("Loader")) :: any
local Perks = require(ServerScriptService.Common.Perks)
local LessonService = require(script.Services.LessonService)
local TravelService = require(script.Travel.TravelService) :: any -- the one of the run

LessonService.GoHome = TravelService.ToLobby
Perks.start("Tutorial") -- settings, and the looks they wear
Loader.run(script.Travel)
Loader.run(script.Services)
