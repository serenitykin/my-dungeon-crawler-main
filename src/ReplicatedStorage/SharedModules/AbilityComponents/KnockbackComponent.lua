local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Knit = require(ReplicatedStorage.Knit.Knit)

local KnockbackComponent = {}

function KnockbackComponent:Execute(player, abilityData, params)
    local target = params.Target
    if not target then return end
    local root = target:FindFirstChild("HumanoidRootPart")
    if not root then return end
    local source = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
    if not source then return end
    local dir = (root.Position - source.Position).Unit
    local bv = Instance.new("BodyVelocity")
    bv.MaxForce = Vector3.new(1e5, 1e5, 1e5)
    bv.Velocity = dir * (abilityData.KnockbackForce or 100)
    bv.Parent = root
    game:GetService("Debris"):AddItem(bv, abilityData.KnockbackDuration or 0.5)
end

return KnockbackComponent
