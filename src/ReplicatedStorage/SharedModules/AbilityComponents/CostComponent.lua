local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Knit = require(ReplicatedStorage.Knit.Knit)

local CostComponent = {}

function CostComponent:Execute(player, abilityData, params)
    local statsService = Knit.GetService("StatsService")

    print(string.format("[CostComponent] Deducting cost for %s", abilityData.Name or "?"))

    if abilityData.ManaCost then
        statsService:ModifyStat(player, "Mana", -abilityData.ManaCost)
        print(string.format("[CostComponent] -%d Mana", abilityData.ManaCost))
    end

    if abilityData.HPCost then
        statsService:ModifyStat(player, "Health", -abilityData.HPCost)
        print(string.format("[CostComponent] -%d HP", abilityData.HPCost))
    end

    if abilityData.VoidCost then
        statsService:ModifyStat(player, "Void", -abilityData.VoidCost)
        print(string.format("[CostComponent] -%d Void", abilityData.VoidCost))
    end

    if statsService.Client and statsService.Client.StatsUpdated then
        statsService.Client.StatsUpdated:Fire(player)
    end

    return true
end

return CostComponent
