local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Knit = require(ReplicatedStorage.Knit.Knit)

local ExecuteComponent = {}

function ExecuteComponent:Execute(player, abilityData, params)
    local target = params.Target
    if not target then return end
    local hm = target:FindFirstChildOfClass("Humanoid")
    if not hm then return end
    if hm.Health / hm.MaxHealth <= (abilityData.ExecuteThreshold or 0) then
        local combatService = Knit.GetService("CombatService")
        combatService:ApplyTrueDamage(target, abilityData.ExecuteDamage or hm.Health, player)
    end
end

return ExecuteComponent
