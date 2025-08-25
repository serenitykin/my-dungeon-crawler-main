local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Knit = require(ReplicatedStorage.Knit.Knit)

local ProcComponent = {}

function ProcComponent:Execute(player, abilityData, params)
    local combatService = Knit.GetService("CombatService")
    if math.random() <= (abilityData.ProcChance or 0) then
        if abilityData.ProcDamage then
            combatService:ApplyDamage(player, params.Target, abilityData.ProcDamage, abilityData.DamageType)
        elseif abilityData.Component then
            abilityData.Component:Execute(player, abilityData.SubAbility or {}, params)
        end
    end
end

return ProcComponent
