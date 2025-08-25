local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Knit = require(ReplicatedStorage.Knit.Knit)

local AbilityPipeline = require(script.Parent.Parent.AbilityPipeline)
local BuffComponent = require(ReplicatedStorage.SharedModules.AbilityComponents.BuffComponent)

local BuffExecutor = {}

function BuffExecutor:Execute(player, abilityData, params)
    params = params or {}
    params.Component = BuffComponent
    return AbilityPipeline:Run(player, abilityData, params)
end

return BuffExecutor
