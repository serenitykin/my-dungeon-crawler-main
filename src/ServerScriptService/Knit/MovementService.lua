-- Server-side movement service
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Knit = require(ReplicatedStorage.Knit.Knit)

local MovementService = Knit.CreateService {
    Name = "MovementService",
    Client = {}
}

function MovementService:Move(player, direction)
    local char = player.Character
    if not char then return end
    local hrp = char:FindFirstChild("HumanoidRootPart") or char:FindFirstChild("Torso")
    local humanoid = char:FindFirstChildOfClass("Humanoid")
    if hrp and humanoid and direction then
        local speed = humanoid.WalkSpeed
        hrp.Velocity = Vector3.new(direction.X * speed, hrp.Velocity.Y, direction.Z * speed)
    end
end

MovementService.Client.Move = function(self, player, direction)
    self.Server:Move(player, direction)
end

function MovementService:Dash(player, options)
    local char = player.Character
    if not char then return end
    local hrp = char:FindFirstChild("HumanoidRootPart") or char:FindFirstChild("Torso")
    if not hrp then return end

    local distance = (options and options.Distance) or 0
    hrp.CFrame = hrp.CFrame * CFrame.new(0, 0, -distance)
end

return MovementService
