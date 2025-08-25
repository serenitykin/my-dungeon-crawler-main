local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local Knit = require(ReplicatedStorage.Knit.Knit)
local CombatFramework = require(ReplicatedStorage.SharedModules.CombatFramework)

local DeployableComponent = {}

function DeployableComponent:Execute(player, abilityData, params)
    local model = abilityData.DeployableModel
    if not model then return end
    local clone = model:Clone()
    clone.CFrame = CFrame.new(params.TargetPosition or Vector3.new())
    clone.Parent = Workspace

    if abilityData.Duration then
        task.delay(abilityData.Duration, function()
            if clone.Parent then clone:Destroy() end
        end)
    end

    if abilityData.TickRate then
        task.spawn(function()
            local combatService = Knit.GetService("CombatService")
            while clone.Parent do
                CombatFramework:CreateHitbox{
                    Type = "Sphere",
                    OriginCFrame = clone.PrimaryPart and clone.PrimaryPart.CFrame or clone:GetModelCFrame(),
                    Radius = abilityData.Radius or 4,
                    Duration = 0.1,
                    Filter = {player.Character},
                    OnHit = function(target)
                        combatService:ApplyDamage(player, target, abilityData.Damage or 0, abilityData.DamageType)
                    end
                }
                task.wait(abilityData.TickRate)
            end
        end)
    end
end

return DeployableComponent
