local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Knit = require(ReplicatedStorage.Knit.Knit)

local AbilityPipeline = {}

local ValidateCostComponent = require(ReplicatedStorage.SharedModules.AbilityComponents.ValidateCostComponent)
local CostComponent = require(ReplicatedStorage.SharedModules.AbilityComponents.CostComponent)
local EvolutionComponent = require(ReplicatedStorage.SharedModules.AbilityComponents.EvolutionComponent)

local function ValidateCost(player, abilityData, params)
    local ok, reason = ValidateCostComponent:Execute(player, abilityData, params)
    return ok, reason
end

local function DeductCost(player, abilityData, params)
    return CostComponent:Execute(player, abilityData, params)
end

local function HandleMovement(player, abilityData, params)
    if abilityData.Type == "Dash" then
        local DashComponent = require(ReplicatedStorage.SharedModules.AbilityComponents.DashComponent)
        DashComponent:Execute(player, abilityData, params)
    elseif abilityData.Type == "Teleport" then
        local TeleportComponent = require(ReplicatedStorage.SharedModules.AbilityComponents.TeleportComponent)
        TeleportComponent:Execute(player, abilityData, params)
    elseif abilityData.Type == "Grapple" then
        local GrappleComponent = require(ReplicatedStorage.SharedModules.AbilityComponents.GrappleComponent)
        GrappleComponent:Execute(player, abilityData, params)
    end

    if abilityData.ChannelDuration then
        local ChannelComponent = require(ReplicatedStorage.SharedModules.AbilityComponents.ChannelComponent)
        ChannelComponent:Execute(player, abilityData, params)
    end
    return true
end

local function HandleHitDetection(player, abilityData, params)
    local comp = params.Component
    if comp and comp.Execute then
        print("[AbilityPipeline] HandleHitDetection executing component", tostring(comp))
        comp:Execute(player, abilityData, params)
    else
        print("[AbilityPipeline] HandleHitDetection no component")
    end
    return true
end

local function ApplyStatusEffects(player, abilityData, params)
    if abilityData.ApplyStatus then
        local StatusComponent = require(ReplicatedStorage.SharedModules.AbilityComponents.StatusComponent)
        StatusComponent:Execute(player, abilityData, params)
    end
    return true
end

local function TriggerEvolve(player, abilityData, params)
    EvolutionComponent:Execute(player, abilityData, params)
    return true
end

local function Cleanup(player, abilityData, params)
    return true
end

AbilityPipeline.ValidateCost = ValidateCost
AbilityPipeline.DeductCost = DeductCost
AbilityPipeline.HandleMovement = HandleMovement
AbilityPipeline.HandleHitDetection = HandleHitDetection
AbilityPipeline.ApplyStatusEffects = ApplyStatusEffects
AbilityPipeline.TriggerEvolve = TriggerEvolve
AbilityPipeline.Cleanup = Cleanup

local Pipeline = {
  ValidateCost,
  DeductCost,
  HandleMovement,
  HandleHitDetection,
  ApplyStatusEffects,
  TriggerEvolve,
  Cleanup,
}

local StepNames = {
  "ValidateCost",
  "DeductCost",
  "HandleMovement",
  "HandleHitDetection",
  "ApplyStatusEffects",
  "TriggerEvolve",
  "Cleanup",
}

function AbilityPipeline:Run(player, abilityData, params)
  params = params or {}
  for i, step in ipairs(Pipeline) do
    print("[AbilityPipeline] Step:", StepNames[i])
    local ok, err = step(player, abilityData, params)
    if not ok then
      print("[AbilityPipeline] Step failed:", StepNames[i], err)
      return false, err
    end
  end
  return true
end

return AbilityPipeline
