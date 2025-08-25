local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Knit = require(ReplicatedStorage.Knit.Knit)

local DebuffComponent = {}

function DebuffComponent:Execute(player, abilityData, params)
    local combatService = Knit.GetService("CombatService")
    local target = params.Target
    if not target or not abilityData.StatusEffects then return end

    for _, effectData in ipairs(abilityData.StatusEffects) do
        combatService:ApplyStatusEffect(target, effectData)
    end
end

return DebuffComponent
