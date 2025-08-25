local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Knit = require(ReplicatedStorage.Knit.Knit)

local CombatController = Knit.CreateController { Name = "CombatController" }

function CombatController:KnitInit()
    self.Player = Players.LocalPlayer
    self.AbilityService = Knit.GetService("AbilityService")
end

local ContextActionService = game:GetService("ContextActionService")
local UserInputService = game:GetService("UserInputService")

function CombatController:KnitStart()
    local function cast(slot)
        local className = self.Player:GetAttribute("SelectedClass")
        if not className then return end
        -- Fire straight ahead relative to the character's facing direction
        self.AbilityService:UseAbility(className, slot, nil)
    end

    local binds = {
        Basic1 = {Enum.UserInputType.MouseButton1, 1},
        Basic2 = {Enum.UserInputType.MouseButton2, 2},
        AbilityE = {Enum.KeyCode.E, 3},
        AbilityR = {Enum.KeyCode.R, 4},
        AbilityT = {Enum.KeyCode.T, 5},
        AbilitySpace = {Enum.KeyCode.Space, 6},
    }

    for name, info in pairs(binds) do
        ContextActionService:BindAction(name, function(_, state)
            if state == Enum.UserInputState.Begin then
                cast(info[2])
            end
        end, false, info[1])
    end
end

-- Fire a basic attack using slot 1 of the current class
function CombatController:BasicAttack(target)
    local className = self.Player:GetAttribute("SelectedClass")
    if not className then return end
    return self.AbilityService:UseAbility(className, 1, nil)
end

return CombatController
