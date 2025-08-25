local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Knit = require(ReplicatedStorage.Knit.Knit)

local AppearanceLoader = Knit.CreateController { Name = "AppearanceLoader" }

function AppearanceLoader:KnitStart()
    self.ClassService = Knit.GetService("ClassService")
    local player = Players.LocalPlayer

    local function apply()
        self.ClassService:GetPlayerClass()
            :andThen(function(className)
                if className then
                    player:SetAttribute("CurrentClass", className)
                end
            end)
    end

    player.CharacterAdded:Connect(apply)
    if player.Character then
        apply()
    end

    if self.ClassService.Evolve then
        self.ClassService.Evolve:Connect(function(newClass)
            player:SetAttribute("CurrentClass", newClass)
        end)
    end
end

return AppearanceLoader
