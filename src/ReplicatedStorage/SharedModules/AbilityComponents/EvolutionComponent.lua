local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Knit = require(ReplicatedStorage.Knit.Knit)

local EvolutionComponent = {}

function EvolutionComponent:Execute(player, abilityData, params)
    if not abilityData.EvolvesTo then
        return
    end

    local abilityService = Knit.GetService("AbilityService")
    if abilityService:GetUpgradeLevel(player, abilityData.Name) >= (abilityData.MaxLevel or 0) then
        print(string.format("[EvolutionComponent] Prompting evolution to %s", abilityData.EvolvesTo))
        local classService = Knit.GetService("ClassService")
        classService:PromptEvolution(player, abilityData.EvolvesTo)
    end
end

return EvolutionComponent
