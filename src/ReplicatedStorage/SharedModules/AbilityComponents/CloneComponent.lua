local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local Knit = require(ReplicatedStorage.Knit.Knit)

local CloneComponent = {}

function CloneComponent:Execute(player, abilityData, params)
    local char = player.Character
    if not char then return end
    local clone = char:Clone()
    clone.Parent = Workspace

    if abilityData.CloneAbility then
        local abilityService = Knit.GetService("AbilityService")
        for slot, ab in pairs(abilityData.CloneAbility) do
            abilityService:UseAbility(clone, slot, {})
        end
    end

    if abilityData.Duration then
        task.delay(abilityData.Duration, function()
            if clone.Parent then clone:Destroy() end
        end)
    end
end

return CloneComponent
