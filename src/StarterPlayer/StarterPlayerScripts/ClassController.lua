-- src/StarterPlayer/StarterPlayerScripts/ClassController.lua
-- Adds camera follow after morph and stores SelectedClass on the Player

local Players           = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Knit              = require(ReplicatedStorage.Knit.Knit)

local ClassController = Knit.CreateController { Name = "ClassController" }

function ClassController:KnitInit()
    -- nothing needed here
end

function ClassController:KnitStart()
    local player       = Players.LocalPlayer
    local ClassService = Knit.GetService("ClassService")

    -- camera follow on each character spawn
    player.CharacterAdded:Connect(function(char)
        local cam = workspace.CurrentCamera
        local humanoid = char:WaitForChild("Humanoid", 5)
        if humanoid then
            cam.CameraSubject = humanoid
        end
    end)

    -- class selection handled through DebugMenu
end

return ClassController
