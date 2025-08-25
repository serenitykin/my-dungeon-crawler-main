local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Knit = require(ReplicatedStorage.Knit.Knit)
local PartyService

local DEFAULT_STATS = {
    MaxHealth          = 100,
    Health             = 100,
    HealthRegen        = 0,
    MaxMana            = 100,
    Mana               = 100,
    ManaRegen          = 0,
    PhysicalDamage     = 0,
    MagicPower         = 0,
    PhysicalResistance = 0,
    MagicResistance    = 0,
    Shield             = 0,
    VestigeBonuses  = {},
}

local function deepCopy(tbl)
    local copy = {}
    for k, v in pairs(tbl) do
        if type(v) == "table" then
            copy[k] = deepCopy(v)
        else
            copy[k] = v
        end
    end
    return copy
end

local StatsService = Knit.CreateService {
    Name = "StatsService",
    Client = {
        StatsUpdated = Knit.CreateSignal(),
    },
}

function StatsService:KnitInit()
    self._stats = {}
end

function StatsService:KnitStart()
    PartyService = Knit.GetService("PartyService")
    Players.PlayerAdded:Connect(function(player)
        self:_initPlayer(player)
    end)

    Players.PlayerRemoving:Connect(function(player)
        self._stats[player] = nil
    end)

    -- Periodic health and mana regeneration
    task.spawn(function()
        while true do
            for player, stats in pairs(self._stats) do
                if player and player.Parent then
                    local char = player.Character
                    local hm
                    if char then
                        hm = char:FindFirstChildOfClass("Humanoid")
                    end

                    if hm and hm.Health > 0 then
                        local regenHp = (stats.HealthRegen or 0) * (stats.MaxHealth or 0)
                        if regenHp > 0 then
                            hm.Health = math.min(hm.Health + regenHp, hm.MaxHealth)
                            stats.Health = hm.Health
                        else
                            stats.Health = hm.Health
                        end
                    end

                    local regenMana = (stats.ManaRegen or 0) * (stats.MaxMana or 0)
                    if regenMana > 0 then
                        stats.Mana = math.min(stats.Mana + regenMana, stats.MaxMana)
                    end
                    self:_fireUpdate(player)
                end
            end
            task.wait(1)
        end
    end)
end

function StatsService:_initPlayer(player)
    self._stats[player] = deepCopy(DEFAULT_STATS)
    self._stats[player].Health = self._stats[player].MaxHealth
    if PartyService then
        local party = PartyService:GetParty(player)
        local size = party and #party.Members or 1
        if size == 1 then
            self._stats[player].PhysicalDamage += 5
            self._stats[player].MagicPower += 5
        end
    end
    self:_fireUpdate(player)
end

function StatsService:_get(player)
    if not self._stats[player] then
        self:_initPlayer(player)
    end
    return self._stats[player]
end

function StatsService:_fireUpdate(player)
    local stats = self:_get(player)
    if self.Client.StatsUpdated then
        self.Client.StatsUpdated:Fire(player, deepCopy(stats))
    end
end

function StatsService:GetStat(player, statName)
    local stats = self:_get(player)
    return stats[statName]
end

function StatsService:SetStat(player, statName, value)
    local stats = self:_get(player)
    stats[statName] = value
    self:_fireUpdate(player)
end

function StatsService:ModifyStat(player, statName, delta)
    local stats = self:_get(player)
    stats[statName] = (stats[statName] or 0) + delta
    self:_fireUpdate(player)
end

function StatsService:GetVestigeBonus(player, category)
    local stats = self:_get(player)
    return stats.VestigeBonuses[category] or 0
end

function StatsService:SetVestigeBonus(player, category, amount)
    local stats = self:_get(player)
    stats.VestigeBonuses[category] = amount
end

-- Compute damage for a status effect after applying vestige bonuses
function StatsService:ComputeStatusDamage(player, baseAmount, category)
    local bonus = self:GetVestigeBonus(player, category)
    return baseAmount + bonus
end

-- Calculate ability damage including player's stats
function StatsService:ComputeAbilityDamage(player, baseDamage, scaling, damageType)
    local stats = self:_get(player)
    local statBonus
    if damageType == "Magic" then
        statBonus = stats.MagicPower or 0
    else
        statBonus = stats.PhysicalDamage or 0
    end
    return baseDamage + statBonus * (scaling or 0)
end

function StatsService:ConsumeMana(player, amount)
    local stats = self:_get(player)
    if stats.Mana < amount then
        return false
    end
    stats.Mana = stats.Mana - amount
    self:_fireUpdate(player)
    return true
end

function StatsService:RestoreMana(player, amount)
    local stats = self:_get(player)
    stats.Mana = math.min(stats.Mana + amount, stats.MaxMana)
    self:_fireUpdate(player)
end

function StatsService:ModifyHealth(player, delta)
    local stats = self:_get(player)
    if delta < 0 and stats.Shield and stats.Shield > 0 then
        local absorb = math.min(stats.Shield, -delta)
        stats.Shield -= absorb
        delta += absorb
    end
    stats.Health = math.clamp((stats.Health or stats.MaxHealth) + delta, 0, stats.MaxHealth)
    local char = player.Character
    local hm = char and char:FindFirstChildOfClass("Humanoid")
    if hm then
        hm.Health = stats.Health
    end
    self:_fireUpdate(player)
end

function StatsService:SetHealth(player, value)
    local stats = self:_get(player)
    stats.Health = math.clamp(value, 0, stats.MaxHealth)
    local char = player.Character
    local hm = char and char:FindFirstChildOfClass("Humanoid")
    if hm then
        hm.Health = stats.Health
    end
    self:_fireUpdate(player)
end

-- Client-facing helper to fetch a copy of all stats
function StatsService.Client:GetStats(player)
    local stats = self.Server:_get(player)
    return deepCopy(stats)
end

return StatsService
