local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local Knit = require(ReplicatedStorage.Knit.Knit)

local GrappleComponent = {}

function GrappleComponent:Execute(player, abilityData, params)
    local char = player.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    if not hrp then return end

    local length = abilityData.RayLength or 20
    local rayParams = RaycastParams.new()
    rayParams.FilterType = Enum.RaycastFilterType.Exclude
    rayParams.FilterDescendantsInstances = {char}

    local result = Workspace:Raycast(hrp.Position, hrp.CFrame.LookVector * length, rayParams)
    local endPos = hrp.Position + hrp.CFrame.LookVector * length
    local targetPart
    if result and result.Instance then
        endPos = result.Position
        local model = result.Instance:FindFirstAncestorOfClass("Model")
        targetPart = model and model:FindFirstChild("HumanoidRootPart")
    end

    local beamPart = Instance.new("Part")
    beamPart.Anchored = true
    beamPart.CanCollide = false
    beamPart.Material = Enum.Material.Neon
    beamPart.BrickColor = BrickColor.new("Bright yellow")
    local lengthVec = (endPos - hrp.Position)
    beamPart.Size = Vector3.new(0.2, 0.2, lengthVec.Magnitude)
    beamPart.CFrame = CFrame.lookAt(hrp.Position, endPos) * CFrame.new(0, 0, -beamPart.Size.Z/2)
    beamPart.Parent = Workspace
    game:GetService("Debris"):AddItem(beamPart, 0.5)

    if targetPart then
        print(string.format("[GrappleComponent] Pulling %s", targetPart.Parent and targetPart.Parent.Name or targetPart.Name))
        local bv = Instance.new("BodyVelocity")
        bv.MaxForce = Vector3.new(1e5, 1e5, 1e5)
        bv.Velocity = (hrp.Position - targetPart.Position).Unit * (abilityData.Speed or 60)
        bv.Parent = targetPart
        game:GetService("Debris"):AddItem(bv, 0.5)
    else
        print("[GrappleComponent] Grapple found no target")
    end
end

return GrappleComponent
