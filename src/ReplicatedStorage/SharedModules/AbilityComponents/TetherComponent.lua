local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local Knit = require(ReplicatedStorage.Knit.Knit)

local TetherComponent = {}

function TetherComponent:Execute(player, abilityData, params)
    local char = player.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    if not hrp then return end

    local rayLength = abilityData.RayLength or abilityData.Range or 20
    local rayParams = RaycastParams.new()
    rayParams.FilterType = Enum.RaycastFilterType.Exclude
    rayParams.FilterDescendantsInstances = {char}

    local result = params.Target and {Instance = params.Target, Position = params.Target.Position} or
        Workspace:Raycast(hrp.Position, hrp.CFrame.LookVector * rayLength, rayParams)
    if not result or not result.Instance then
        print("[TetherComponent] No target found")
        return
    end

    local target = result.Instance
    local att0 = hrp:FindFirstChildOfClass("Attachment") or Instance.new("Attachment", hrp)
    local att1 = target:FindFirstChildOfClass("Attachment") or Instance.new("Attachment", target)
    local beam = Instance.new("Beam")
    beam.Attachment0 = att0
    beam.Attachment1 = att1
    beam.Parent = Workspace

    local combatService = Knit.GetService("CombatService")
    local duration = abilityData.Duration or 1
    local start = os.clock()
    while os.clock() - start < duration and beam.Parent do
        combatService:ApplyDamage(player, target, abilityData.Damage or 0, abilityData.DamageType)
        task.wait(abilityData.TickRate or 0.5)
    end
    beam:Destroy()
end

return TetherComponent
