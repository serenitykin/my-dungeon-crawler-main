local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local Knit = require(ReplicatedStorage.Knit.Knit)

local ConeComponent = {}

function ConeComponent:Execute(player, abilityData, params)
    local char = player.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    if not hrp then return end

    local rays = abilityData.Rays or 5
    local angle = math.rad(abilityData.Angle or 45)
    local range = abilityData.Range or 10

    local combatService = Knit.GetService("CombatService")
    
    for i = 0, rays - 1 do
        local theta = -angle/2 + angle * (i/(rays-1))
        local dir = (hrp.CFrame * CFrame.Angles(0, theta, 0)).LookVector
        local result = Workspace:Raycast(hrp.Position, dir * range)
        if result and result.Instance then
            local model = result.Instance:FindFirstAncestorOfClass("Model")
            if model then
                combatService:ApplyDamage(player, model, abilityData.Damage or 0, abilityData.DamageType)
            end
            -- create a visual for each ray hit
            local hitPart = Instance.new("Part")
            hitPart.Anchored = true
            hitPart.CanCollide = false
            hitPart.Size = Vector3.new(0.3, 0.3, 0.3)
            hitPart.Shape = Enum.PartType.Ball
            hitPart.Material = Enum.Material.Neon
            hitPart.BrickColor = BrickColor.new("Bright orange")
            hitPart.CFrame = CFrame.new(result.Position)
            hitPart.Parent = Workspace
            game:GetService("Debris"):AddItem(hitPart, 0.2)
        end
    end
end

return ConeComponent
