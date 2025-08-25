local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Knit = require(ReplicatedStorage.Knit.Knit)

local AbilityPipeline = require(script.Parent.Parent.AbilityPipeline)
local ProjectileComponent = require(ReplicatedStorage.SharedModules.AbilityComponents.ProjectileComponent)

local ProjectileExecutor = {}

local function getDamageType(abilityType)
    if abilityType == "Melee" or abilityType == "Ranged" or abilityType == "Projectile" then
        return "Physical"
    end
    return "Magic"
end

function ProjectileExecutor:Execute(player, abilityData, params)
    params = params or {}
    params.Component = ProjectileComponent
    abilityData = table.clone(abilityData)

    print(string.format("[ProjectileExecutor] Execute %s for %s", abilityData.Name or "?", player.Name))

    local stats = Knit.GetService("StatsService")
    abilityData.DamageType = getDamageType(abilityData.Type)
    local baseDamage = stats:ComputeAbilityDamage(player, abilityData.Damage or 0, abilityData.DamageScaling or 0, abilityData.DamageType)
    if params.DrawTime then
        local factor = math.clamp(params.DrawTime / (abilityData.MaxDrawTime or 2), 0, 1)
        abilityData.Damage = baseDamage * factor
    else
        abilityData.Damage = baseDamage
    end

    return AbilityPipeline:Run(player, abilityData, params)
end

return ProjectileExecutor
