local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Knit = require(ReplicatedStorage.Knit.Knit)

local ShieldComponent = {}

function ShieldComponent:Execute(player, abilityData, params)
    if abilityData.ShieldAmount then
        local combatService = Knit.GetService("CombatService")
        local target = params.Target or player.Character
        combatService:GrantShield(target, abilityData.ShieldAmount)
    end
end

return ShieldComponent
