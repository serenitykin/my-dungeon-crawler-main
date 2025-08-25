local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local Knit = require(ReplicatedStorage.Knit.Knit)

local SummonComponent = {}

function SummonComponent:Execute(player, abilityData, params)
    if not abilityData.SummonModelID then return end
    local template = ReplicatedStorage:FindFirstChild(abilityData.SummonModelID)
    if not template then return end

    local clone = template:Clone()
    clone.Parent = Workspace

    local ai = Knit.GetService("EnemyAI")
    if ai and ai.Init then
        ai:Init(clone)
    end

    if abilityData.Duration then
        task.delay(abilityData.Duration, function()
            if clone.Parent then clone:Destroy() end
        end)
    end
end

return SummonComponent
