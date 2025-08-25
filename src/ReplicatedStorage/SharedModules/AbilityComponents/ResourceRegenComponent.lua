local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Knit = require(ReplicatedStorage.Knit.Knit)

local ResourceRegenComponent = {}

function ResourceRegenComponent:Mount(player, abilityData)
    local statsService = Knit.GetService("StatsService")
    local regenMana = abilityData.ManaRegen or 0
    local regenHealth = abilityData.HealthRegen or 0
    RunService.Heartbeat:Connect(function(dt)
        if regenMana ~= 0 then
            statsService:ModifyStat(player, "Mana", regenMana * dt)
        end
        if regenHealth ~= 0 then
            statsService:ModifyStat(player, "Health", regenHealth * dt)
        end
    end)
end

return ResourceRegenComponent
