local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Knit = require(ReplicatedStorage.Knit.Knit)
local Maid = require(ReplicatedStorage.Knit.Util.Janitor)

local PassiveComponent = {}

function PassiveComponent:Mount(player, abilityData)
    local maid = Maid.new()
    local statsService = Knit.GetService("StatsService")
    maid:Add(statsService.HealthChanged:Connect(function(target, newHp)
        if target == player and newHp <= (abilityData.Threshold or 0) then
            statsService:ModifyStat(player, abilityData.Stat or "HealthRegen", abilityData.Bonus or 0)
        end
    end), "Disconnect")
    self._maids = self._maids or {}
    self._maids[player] = maid
end

function PassiveComponent:Unmount(player)
    if self._maids and self._maids[player] then
        self._maids[player]:Cleanup()
        self._maids[player] = nil
    end
end

return PassiveComponent
