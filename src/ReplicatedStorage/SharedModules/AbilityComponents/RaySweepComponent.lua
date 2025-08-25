local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Knit = require(ReplicatedStorage.Knit.Knit)
local CombatFramework = require(ReplicatedStorage.SharedModules.CombatFramework)

local RaySweepComponent = {}

function RaySweepComponent:Execute(player, abilityData, params)
    local char = player.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    if not hrp then return end

    CombatFramework:CreateHitbox{
        Type = "RaySweep",
        OriginCFrame = hrp.CFrame,
        Rays = abilityData.Rays or 5,
        Angle = abilityData.Angle or 60,
        Radius = abilityData.Range or abilityData.Radius or 10,
        Duration = abilityData.Duration or 0.1,
        Filter = {char},
        OnHit = function(target)
            local combatService = Knit.GetService("CombatService")
            combatService:ApplyDamage(player, target, abilityData.Damage or 0, abilityData.DamageType)
        end,
    }

    -- simple visualisation of the sweep arc
    local rays = abilityData.Rays or 5
    local arc = math.rad(abilityData.Angle or 60)
    local radius = abilityData.Range or abilityData.Radius or 10
    for i = 1, rays do
        local t = (i - 1)/(rays - 1)
        local rot = CFrame.fromAxisAngle(hrp.CFrame.UpVector, arc*(t - 0.5))
        local dir = rot:VectorToWorldSpace(hrp.CFrame.LookVector)
        local pos = hrp.Position + dir * radius
        local p = Instance.new("Part")
        p.Anchored = true
        p.CanCollide = false
        p.Size = Vector3.new(0.2, 0.2, 0.2)
        p.Shape = Enum.PartType.Ball
        p.Material = Enum.Material.Neon
        p.BrickColor = BrickColor.new("Bright green")
        p.CFrame = CFrame.new(pos)
        p.Parent = Workspace
        game:GetService("Debris"):AddItem(p, 0.2)
    end
end

return RaySweepComponent
