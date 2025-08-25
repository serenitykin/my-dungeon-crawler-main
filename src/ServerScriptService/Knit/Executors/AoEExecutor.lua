local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Knit = require(ReplicatedStorage.Knit.Knit)

local AbilityPipeline = require(script.Parent.Parent.AbilityPipeline)
local AoEComponent = require(ReplicatedStorage.SharedModules.AbilityComponents.AoEComponent)

local AoEExecutor = {}

local function getDamageType(abilityType)
    if abilityType == "Melee" or abilityType == "Ranged" or abilityType == "Projectile" then
        return "Physical"
    end
    return "Magic"
end

function AoEExecutor:Execute(player, abilityData, params)
    params = params or {}
    params.Component = AoEComponent
    abilityData = table.clone(abilityData)

    local stats = Knit.GetService("StatsService")
    abilityData.DamageType = getDamageType(abilityData.Type)
    abilityData.Damage = stats:ComputeAbilityDamage(player, abilityData.Damage or 0, abilityData.DamageScaling or 0, abilityData.DamageType)

    return AbilityPipeline:Run(player, abilityData, params)
end

return AoEExecutor
