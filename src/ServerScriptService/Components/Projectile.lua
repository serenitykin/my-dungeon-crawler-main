-- Utility to spawn basic projectiles

local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Debris = game:GetService("Debris")
local Knit = require(ReplicatedStorage.Knit.Knit)

local FastCast = require(ReplicatedStorage.FastCastRedux)
local Caster = FastCast.new()

-- Default projectile template
local function createTemplate(projectileType)
    local part = Instance.new("Part")
    part.Name = "Projectile"
    part.Anchored = true
    part.CanCollide = false
    part.Material = Enum.Material.Neon
    part.Transparency = 0
    part.BrickColor = BrickColor.new("Bright yellow")

    if projectileType == "Arrow" then
        part.Shape = Enum.PartType.Block
        part.Size = Vector3.new(0.2, 0.2, 1)
    elseif projectileType == "Shard" then
        part.Shape = Enum.PartType.Block
        part.Size = Vector3.new(0.4, 0.4, 0.8)
    else
        part.Shape = Enum.PartType.Ball
        part.Size = Vector3.new(0.5, 0.5, 0.5)
    end

    return part
end

-- Container for all projectile visuals
local PROJECTILE_CONTAINER = Workspace:FindFirstChild("Projectiles")
if not PROJECTILE_CONTAINER then
    PROJECTILE_CONTAINER = Instance.new("Folder")
    PROJECTILE_CONTAINER.Name = "Projectiles"
    PROJECTILE_CONTAINER.Parent = Workspace
end

local CombatService
local CombatFramework = require(ReplicatedStorage.SharedModules.CombatFramework)

local Projectile = {}

-- Returns the closest ancestor Model containing a Humanoid
local function getHumanoidModel(part)
    local current = part
    while current do
        if current:IsA("Model") and current:FindFirstChildOfClass("Humanoid") then
            return current
        end
        current = current.Parent
    end
    return nil
end

-- Set up FastCast behavior template
local function createBehavior(ignoreInstances, projectileType)
    local behavior = FastCast.newBehavior()
    behavior.RaycastParams = RaycastParams.new()
    behavior.RaycastParams.FilterType = Enum.RaycastFilterType.Exclude
    behavior.RaycastParams.FilterDescendantsInstances = ignoreInstances or {}
    behavior.CosmeticBulletTemplate = createTemplate(projectileType)
    behavior.CosmeticBulletContainer = PROJECTILE_CONTAINER
    behavior.AutoIgnoreContainer = true
    return behavior
end

-- Fire a projectile from `originPart` toward `targetPos`
-- params = {Speed, Lifetime, Damage, DamageType, Attacker}
function Projectile.Fire(originPart, targetPos, params)
    CombatService = CombatService or Knit.GetService("CombatService")

    if not originPart then
        print("[Projectile] No originPart provided")
        return nil
    end

    local origin = originPart.Position
    local direction = (targetPos - origin).Unit
    local speed = params.Speed or 60
    local lifetime = params.Lifetime or 5

    local projectileType = params.ProjectileType
    local behavior = createBehavior({originPart.Parent}, projectileType)
    behavior.MaxDistance = speed * lifetime

    local damage = params.Damage or 0
    local damageType = params.DamageType or "Physical"
    local attacker = params.Attacker

    print("[Projectile] Firing from", origin, "toward", targetPos, "speed", speed, "lifetime", lifetime)
    local cast = Caster:Fire(origin, direction, speed, behavior)
    print("[Projectile] Cast created", cast)

    local rayConn
    rayConn = Caster.RayHit:Connect(function(activeCast, result)
        if activeCast ~= cast then return end
        local hit = result.Instance
        print("[Projectile] RayHit ->", hit and hit:GetFullName() or "nil")
        if hit and not hit:IsDescendantOf(originPart.Parent) then
            local model = getHumanoidModel(hit)
            if model then
                print("[Projectile] Applying", damage, damageType, "damage to", model:GetFullName())
                CombatService:ApplyDamage(attacker, model, damage, damageType)
            else
                print("[Projectile] Hit object has no humanoid model")
            end
            -- ActiveCast automatically terminates after a hit, so no need
            -- to call Terminate() here which could fire after disposal.
        end
    end)

    local lenConn
    lenConn = Caster.LengthChanged:Connect(function(activeCast, lastPoint, rayDir, displacement, velocity, bullet)
        if activeCast ~= cast then return end
        local newPos = lastPoint + rayDir * displacement
        if bullet then
            bullet.CFrame = CFrame.lookAt(newPos, newPos + velocity)
        end
    end)

    local termConn
    termConn = Caster.CastTerminating:Connect(function(activeCast)
        if activeCast ~= cast then return end
        print("[Projectile] Cast terminating")
        if activeCast.RayInfo.CosmeticBulletObject then
            activeCast.RayInfo.CosmeticBulletObject:Destroy()
        end
        if rayConn then rayConn:Disconnect() end
        if lenConn then lenConn:Disconnect() end
        if termConn then termConn:Disconnect() end
    end)

    Debris:AddItem(cast.RayInfo.CosmeticBulletObject, lifetime)
    print("[Projectile] Bullet scheduled for removal in", lifetime, "seconds")
    return cast.RayInfo.CosmeticBulletObject
end

-- abilityData should contain Range, Damage and DamageType
function Projectile.PerformMeleeAttack(player, abilityData)
    CombatService = CombatService or Knit.GetService("CombatService")
    local char = player.Character
    if not char then return end
    local hrp = char:FindFirstChild("HumanoidRootPart")
    if not hrp then return end

    local range = abilityData.Range or 4
    local dmg = abilityData.Damage or 0
    local dtype = abilityData.DamageType or abilityData.Type

    CombatFramework:CreateHitbox{
        Type         = "Box",
        OriginCFrame = hrp.CFrame * CFrame.new(0, 0, -range / 2),
        Size         = Vector3.new(range, 4, range),
        Duration     = 0.1,
        Filter       = { char },
        OnHit        = function(target)
            if target ~= char then
                CombatService:ApplyDamage(player, target, dmg, dtype)
            end
        end,
    }
end

return Projectile
