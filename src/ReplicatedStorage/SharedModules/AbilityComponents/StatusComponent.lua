local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Knit = require(ReplicatedStorage.Knit.Knit)

local StatusComponent = {}

function StatusComponent.Execute(player, params, abilityData)
    local combatService = Knit.GetService("CombatService")
    if params.Target and abilityData.StatusEffect then
        print(string.format("[StatusComponent] Applying %s to %s", tostring(abilityData.StatusEffect.Type), params.Target.Name))
        combatService:ApplyStatusEffect(params.Target, abilityData.StatusEffect)
    end
end

return StatusComponent
