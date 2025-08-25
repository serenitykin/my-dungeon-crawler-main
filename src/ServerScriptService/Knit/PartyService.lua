local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Knit = require(ReplicatedStorage.Knit.Knit)
local Players = game:GetService("Players")

local PartyService = Knit.CreateService {
    Name = "PartyService",
    Client = {
        PartyInvited = Knit.CreateSignal(),
        PartyUpdated = Knit.CreateSignal(),
        MatchFound  = Knit.CreateSignal(),
    },
}

function PartyService:KnitInit()
    self.Parties = {}
    self.Queue = {}
    self.QueueLookup = {}
    self.QueueSize = 4
end

function PartyService:KnitStart()
    print("[PartyService] ready")
    Players.PlayerRemoving:Connect(function(plr)
        self:RemoveFromQueue(plr)
    end)
end

function PartyService:CreateParty(player)
    if self.Parties[player] then return false end
    self.Parties[player] = { Leader = player, Members = { player } }
    return true
end

function PartyService:JoinParty(player, leader)
    local party = self.Parties[leader]
    if not party then return false end
    table.insert(party.Members, player)
    if self.Client.PartyUpdated then
        for _, m in ipairs(party.Members) do
            self.Client.PartyUpdated:Fire(m, party.Members)
        end
    end
    return true
end

function PartyService:InvitePlayer(leader, target)
    local party = self.Parties[leader]
    if not party then return false end
    if self.Client.PartyInvited then
        self.Client.PartyInvited:Fire(target, leader)
    end
    return true
end

function PartyService:AddToQueue(player)
    if self.QueueLookup[player] or self.Parties[player] then return false end
    table.insert(self.Queue, player)
    self.QueueLookup[player] = true
    self:_checkQueue()
    return true
end

function PartyService:QueueForDungeon(player)
    return self:AddToQueue(player)
end

function PartyService:RemoveFromQueue(player)
    if not self.QueueLookup[player] then return false end
    for i,p in ipairs(self.Queue) do
        if p == player then
            table.remove(self.Queue,i)
            break
        end
    end
    self.QueueLookup[player] = nil
    return true
end

function PartyService:_checkQueue()
    while #self.Queue >= 2 do
        local count = math.min(self.QueueSize, #self.Queue)
        local members = {}
        for i=1,count do
            local plr = table.remove(self.Queue,1)
            self.QueueLookup[plr] = nil
            table.insert(members, plr)
        end
        local leader = members[1]
        self:CreateParty(leader)
        for i=2,#members do
            self:JoinParty(members[i], leader)
        end
        if self.Client.MatchFound then
            for _, p in ipairs(members) do
                self.Client.MatchFound:Fire(p, members)
            end
        end
        self:StartDungeon(leader)
    end
end

function PartyService:StartDungeon(leader, dungeonName)
    local party = self.Parties[leader]
    if not party then return false end
    local DungeonService = Knit.GetService("DungeonService")
    DungeonService:RunDungeon(dungeonName or "BasicDungeon")
    return true
end

function PartyService:GetParty(player)
    for _, party in pairs(self.Parties) do
        for _, m in ipairs(party.Members) do
            if m == player then return party end
        end
    end
    return nil
end

PartyService.Client.CreateParty = function(self, player)
    return self.Server:CreateParty(player)
end

PartyService.Client.JoinParty = function(self, player, leader)
    return self.Server:JoinParty(player, leader)
end

PartyService.Client.InvitePlayer = function(self, player, target)
    return self.Server:InvitePlayer(player, target)
end

PartyService.Client.StartDungeon = function(self, player, dungeon)
    return self.Server:StartDungeon(player, dungeon)
end

PartyService.Client.JoinQueue = function(self, player)
    return self.Server:AddToQueue(player)
end

PartyService.Client.LeaveQueue = function(self, player)
    return self.Server:RemoveFromQueue(player)
end

PartyService.Client.QueueForDungeon = function(self, player)
    return self.Server:QueueForDungeon(player)
end

return PartyService
