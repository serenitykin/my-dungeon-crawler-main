local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local Knit = require(ReplicatedStorage.Knit.Knit)

local AoEComponent = {}

function AoEComponent:Execute(player, abilityData, params)
    local combatService = Knit.GetService("CombatService")

    local position = params.TargetPosition
    if not position then
        local hrp = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
        if not hrp then return end
        position = hrp.Position
    end

    print(string.format("[AoEComponent] Executing AoE at %s", tostring(position)))

    local radius = abilityData.Radius or 4
    local results = Workspace:GetPartBoundsInRadius(position, radius, OverlapParams.new())
    for _, part in ipairs(results) do
        local model = part:FindFirstAncestorOfClass("Model")
        if model and model ~= player.Character then
            print(string.format("[AoEComponent] Hit %s", model.Name))
            combatService:ApplyDamage(player, model, abilityData.Damage or 0, abilityData.DamageType)
        end
    end
    print("[AoEComponent] AoE complete")
end

return AoEComponent
