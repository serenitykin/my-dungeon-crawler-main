local Players = game:GetService("Players")
local ContextActionService = game:GetService("ContextActionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Knit = require(ReplicatedStorage.Knit.Knit)

local PartyController = Knit.CreateController { Name = "PartyController" }

function PartyController:KnitInit()
    self.PartyService = Knit.GetService("PartyService")
    self.Player = Players.LocalPlayer
end

function PartyController:KnitStart()
    ContextActionService:BindAction(
        "CreateParty",
        function(_, state)
            if state == Enum.UserInputState.Begin then
                self.PartyService:CreateParty()
            end
        end,
        false,
        Enum.KeyCode.P
    )

    if self.PartyService.PartyInvited then
        self.PartyService.PartyInvited:Connect(function(leader)
            print("Party invite from", leader.Name)
        end)
    end

    if self.PartyService.PartyUpdated then
        self.PartyService.PartyUpdated:Connect(function(members)
            print("Party members", members)
        end)
    end

    if self.PartyService.MatchFound then
        self.PartyService.MatchFound:Connect(function(members)
            print("Match found with", #members, "players")
        end)
    end

    ContextActionService:BindAction(
        "ToggleQueue",
        function(_, state)
            if state == Enum.UserInputState.Begin then
                if self._queued then
                    self.PartyService:LeaveQueue()
                    self._queued = false
                    print("Left matchmaking queue")
                else
                    self.PartyService:JoinQueue()
                    self._queued = true
                    print("Joined matchmaking queue")
                end
            end
        end,
        false,
        Enum.KeyCode.M
    )
end

function PartyController:CreateParty()
    return self.PartyService:CreateParty()
end

function PartyController:JoinParty(leader)
    return self.PartyService:JoinParty(leader)
end

function PartyController:InvitePlayer(target)
    return self.PartyService:InvitePlayer(target)
end

function PartyController:StartDungeon(name)
    return self.PartyService:StartDungeon(name)
end

function PartyController:JoinQueue()
    return self.PartyService:JoinQueue()
end

function PartyController:LeaveQueue()
    return self.PartyService:LeaveQueue()
end

function PartyController:QueueForDungeon()
    return self.PartyService:QueueForDungeon()
end

return PartyController
