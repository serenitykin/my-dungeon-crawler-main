local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Knit = require(ReplicatedStorage.Knit.Knit)

local AbilityPipeline = require(script.Parent.Parent.AbilityPipeline)

local GenericExecutor = {}

function GenericExecutor:Execute(player, abilityData, params)
    params = params or {}
    abilityData = table.clone(abilityData)

    -- try to load a component matching ability type
    local success, component = pcall(function()
        return require(ReplicatedStorage.SharedModules.AbilityComponents[abilityData.Type .. "Component"])
    end)
    if success and type(component) == "table" then
        params.Component = component
    end

    local stats = Knit.GetService("StatsService")
    if abilityData.Damage or abilityData.DamageScaling then
        abilityData.DamageType = abilityData.DamageType or abilityData.Type
        abilityData.Damage = stats:ComputeAbilityDamage(
            player,
            abilityData.Damage or 0,
            abilityData.DamageScaling or 0,
            abilityData.DamageType
        )
    end

    return AbilityPipeline:Run(player, abilityData, params)
end

return GenericExecutor
