local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Knit = require(ReplicatedStorage.Knit.Knit)

local BuffComponent = {}

function BuffComponent:Execute(player, abilityData, params)
    local combatService = Knit.GetService("CombatService")
    local target = params.Target or player.Character

    print(string.format("[BuffComponent] Applying buffs from %s to %s", abilityData.Name or "?", target.Name))

    if abilityData.Buffs then
        for buffName, buff in pairs(abilityData.Buffs) do
            print(string.format("[BuffComponent] -> %s (%.2f for %d s)", buffName, buff.Value or 0, buff.Duration or 0))
            combatService:ApplyStatusEffect(target, {Type = buffName, Value = buff.Value, Duration = buff.Duration})
        end
    end
    print("[BuffComponent] Buffs applied")
end

return BuffComponent
