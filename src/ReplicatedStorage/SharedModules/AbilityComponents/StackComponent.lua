local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Knit = require(ReplicatedStorage.Knit.Knit)

local StackComponent = {}
StackComponent._stacks = {}

function StackComponent:OnEvent(player, eventArgs)
    local count = self._stacks[player] or 0
    count += 1
    self._stacks[player] = count
    local stats = Knit.GetService("StatsService")
    if eventArgs and eventArgs.Stat then
        stats:ModifyStat(player, eventArgs.Stat, eventArgs.Amount or 0)
    end
end

return StackComponent
