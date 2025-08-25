local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local Knit = require(ReplicatedStorage.Knit.Knit)

local PullComponent = {}

function PullComponent:Execute(player, abilityData, params)
    local center = params.TargetPosition or (player.Character and player.Character:FindFirstChild("HumanoidRootPart") and player.Character.HumanoidRootPart.Position)
    if not center then return end
    local duration = abilityData.Duration or 1
    local radius = abilityData.Radius or 10
    local start = os.clock()
    while os.clock() - start < duration do
        local parts = Workspace:GetPartBoundsInRadius(center, radius, OverlapParams.new())
        for _, part in ipairs(parts) do
            local model = part:FindFirstAncestorOfClass("Model")
            local root = model and model:FindFirstChild("HumanoidRootPart")
            if root and model ~= player.Character then
                local bv = Instance.new("BodyVelocity")
                bv.MaxForce = Vector3.new(1e5, 1e5, 1e5)
                bv.Velocity = (center - root.Position).Unit * (abilityData.PullForce or 50)
                bv.Parent = root
                game:GetService("Debris"):AddItem(bv, 0.2)
            end
        end
        task.wait(0.1)
    end
end

return PullComponent
