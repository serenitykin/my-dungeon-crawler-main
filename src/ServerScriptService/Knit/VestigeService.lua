local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Knit = require(ReplicatedStorage.Knit.Knit)

local VestigeDefs = require(ReplicatedStorage.VestigeDefinitions)
local StatsService = nil

local VestigeService = Knit.CreateService {
    Name = "VestigeService",
    Client = {
        ShowVestigePicked   = Knit.CreateSignal(),
        RequestReplacement  = Knit.CreateSignal(),
        ReplaceVestige      = function() end,
    },
}

function VestigeService:KnitInit()
    self.ActiveVestiges = {}
    self.CategoryTotals = {}
end

function VestigeService:KnitStart()
    StatsService = Knit.GetService("StatsService")
    print("[VestigeService] ready")
end

function VestigeService:_applyEffects(player, effects, sign)
    if not effects or not StatsService then return end
    sign = sign or 1
    for stat, amount in pairs(effects) do
        StatsService:ModifyStat(player, stat, amount * sign)
    end
end

function VestigeService:_removeVestige(player, vestigeName)
    local category
    local vestigeData
    for cat, def in pairs(VestigeDefs) do
        if def.Minor[vestigeName] then
            category = cat
            vestigeData = def.Minor[vestigeName]
            break
        elseif def.Major[vestigeName] then
            category = cat
            vestigeData = def.Major[vestigeName]
            break
        end
    end
    if not vestigeData then return false end

    local list = self.ActiveVestiges[player]
    if not list then return false end
    local idx = table.find(list, vestigeName)
    if not idx then return false end
    table.remove(list, idx)

    self.CategoryTotals[player] = self.CategoryTotals[player] or {}
    local oldTotal = self.CategoryTotals[player][category] or 0
    local newTotal = oldTotal - (vestigeData.Points or 1)
    self.CategoryTotals[player][category] = newTotal

    self:_applyEffects(player, vestigeData.Effects, -1)
    self:_applyEffects(player, vestigeData.Downside, -1)

    local bonuses = VestigeDefs[category].Bonuses
    for thresh, eff in pairs(bonuses) do
        if oldTotal >= thresh and newTotal < thresh then
            self:_applyEffects(player, eff, -1)
        end
    end
    return true
end

function VestigeService:ReplaceVestige(player, oldVestige, newVestige)
    if not self:_removeVestige(player, oldVestige) then
        return false
    end
    return self:PickupVestige(player, newVestige)
end

function VestigeService:PickupVestige(player, vestigeName)
    local foundCategory
    local vestigeData
    for categoryName, cat in pairs(VestigeDefs) do
        if cat.Minor[vestigeName] then
            foundCategory = categoryName
            vestigeData = cat.Minor[vestigeName]
            break
        elseif cat.Major[vestigeName] then
            foundCategory = categoryName
            vestigeData = cat.Major[vestigeName]
            break
        end
    end

    if not vestigeData then return false end

    self.ActiveVestiges[player] = self.ActiveVestiges[player] or {}
    if #self.ActiveVestiges[player] >= 6 then
        if self.Client.RequestReplacement then
            self.Client.RequestReplacement:Fire(player, vestigeName, self.ActiveVestiges[player])
        end
        return false
    end
    table.insert(self.ActiveVestiges[player], vestigeName)

    self.CategoryTotals[player] = self.CategoryTotals[player] or {}
    local prev = self.CategoryTotals[player][foundCategory] or 0
    local newTotal = prev + (vestigeData.Points or 1)
    self.CategoryTotals[player][foundCategory] = newTotal

    self:_applyEffects(player, vestigeData.Effects)
    self:_applyEffects(player, vestigeData.Downside)

    local bonuses = VestigeDefs[foundCategory].Bonuses
    if bonuses[newTotal] then
        self:_applyEffects(player, bonuses[newTotal])
    end

    if self.Client.ShowVestigePicked then
        self.Client.ShowVestigePicked:Fire(player, vestigeName, newTotal)
    end

    return true
end

VestigeService.Client.PickupVestige = function(self, player, vestigeName)
    return self.Server:PickupVestige(player, vestigeName)
end

VestigeService.Client.ReplaceVestige = function(self, player, oldVestige, newVestige)
    return self.Server:ReplaceVestige(player, oldVestige, newVestige)
end

return VestigeService

