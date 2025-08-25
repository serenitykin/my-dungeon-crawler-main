local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Knit = require(ReplicatedStorage.Knit.Knit)

local HealComponent = {}

function HealComponent:Execute(player, abilityData, params)
    local target = params.Target or player
    local combatService = Knit.GetService("CombatService")
    if abilityData.HealAmount then
        combatService:Heal(target, abilityData.HealAmount)
    end
    if abilityData.HoT then
        for i = 1, abilityData.HoT.Ticks do
            task.delay((i-1) * abilityData.HoT.Interval, function()
                combatService:Heal(target, abilityData.HoT.Amount)
            end)
        end
    end
end

return HealComponent
