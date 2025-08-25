-- Deployable objects that periodically damage nearby enemies

local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Debris = game:GetService("Debris")
local Knit = require(ReplicatedStorage.Knit.Knit)

local CombatService
local CombatFramework = require(ReplicatedStorage.SharedModules.CombatFramework)

local Deployable = {}

-- params = {
--   Duration  = number,
--   Interval  = number,
--   Radius    = number,
--   Damage    = number,
--   DamageType= string,
--   Owner     = Player
-- }
function Deployable.Create(position, params)
    CombatService = CombatService or Knit.GetService("CombatService")

    local part = Instance.new("Part")
    part.Name = "Deployable"
    part.Anchored = true
    part.CanCollide = false
    part.Size = Vector3.new(2, 2, 2)
    part.CFrame = CFrame.new(position)
    part.Parent = Workspace

    local duration = params.Duration or 5
    local interval = params.Interval or 1
    local radius = params.Radius or 4
    local damage = params.Damage or 0
    local damageType = params.DamageType or "Physical"
    local owner = params.Owner

    local alive = true
    task.delay(duration, function()
        alive = false
        if part and part.Parent then
            part:Destroy()
        end
    end)

    task.spawn(function()
        while alive do
            CombatFramework:CreateHitbox{
                Type         = "Sphere",
                OriginCFrame = function() return part.CFrame end,
                Radius       = radius,
                Duration     = interval,
                Debounce     = false,
                Filter       = { part, owner and owner.Character },
                OnHit        = function(target)
                    CombatService:ApplyDamage(owner, target, damage, damageType)
                end,
            }
            task.wait(interval)
        end
    end)

    return part
end

return Deployable
