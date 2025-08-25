local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Knit = require(ReplicatedStorage.Knit.Knit)

local ValidateCostComponent = {}

-- Returns (true) or (false, "error message")
function ValidateCostComponent:Execute(player, abilityData, params)
    local statsService = Knit.GetService("StatsService")
    local abilityService = Knit.GetService("AbilityService")

    print(string.format("[ValidateCost] Checking %s for %s", abilityData.Name or "?", player.Name))

    if abilityService:IsOnCooldown(player, abilityData.Name) then
        print("[ValidateCost] Ability is on cooldown")
        return false, "Cooldown"
    end

    if abilityData.ManaCost then
        local mana = statsService:GetStat(player, "Mana")
        if mana < abilityData.ManaCost then
            print(string.format("[ValidateCost] Not enough mana: %d < %d", mana, abilityData.ManaCost))
            return false, "NoMana"
        end
    end

    if abilityData.HPCost then
        local hp = statsService:GetStat(player, "Health")
        if hp < abilityData.HPCost then
            print(string.format("[ValidateCost] Not enough HP: %d < %d", hp, abilityData.HPCost))
            return false, "NoHealth"
        end
    end

    print("[ValidateCost] Passed")
    return true
end

return ValidateCostComponent
