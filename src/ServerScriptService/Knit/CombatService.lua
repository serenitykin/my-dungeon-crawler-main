-- ServerScriptService/Knit/CombatService.server.lua

local ReplicatedStorage = game:GetService("ReplicatedStorage")

-- On the server, require “KnitServer” from ReplicatedStorage.Knit
local Knit = require(ReplicatedStorage:WaitForChild("Knit"):WaitForChild("KnitServer"))
local CombatFramework = require(ReplicatedStorage.SharedModules.CombatFramework)

local CombatService = Knit.CreateService {
    Name = "CombatService",
    Client = {
        ShowDamageNumber = Knit.CreateSignal(),
        HitEffect = Knit.CreateSignal(),
    },
}

function CombatService:KnitInit()
    -- (Optional) track status effects per target
    self.ActiveStatuses = {}
end

function CombatService:KnitStart()
    print("[CombatService] started")
    self.StatsService = Knit.GetService("StatsService")
    self.PartyService = Knit.GetService("PartyService")
end

-- Apply raw damage to a target (player or NPC)
--   attacker: Player
--   target: Instance whose Humanoid should take damage
--   amount: number
--   damageType: string (e.g. "Physical" or "Magic")
function CombatService:ApplyDamage(attacker, target, amount, damageType)
    if not target or not target.Parent then
        return
    end

    local humanoid = target:FindFirstChildOfClass("Humanoid")
    if humanoid and humanoid.Health > 0 then
        print("[CombatService] ApplyDamage", target:GetFullName(), "amount", amount, "type", damageType)
        if target:GetAttribute("IsAlly") then
            return
        end
        -- prevent friendly fire
        local targetPlayer = game.Players:GetPlayerFromCharacter(target)
        if attacker and targetPlayer and self.PartyService then
            local partyA = self.PartyService:GetParty(attacker)
            local partyB = self.PartyService:GetParty(targetPlayer)
            if partyA and partyB and partyA == partyB then
                return
            end
        end

        local player = game.Players:GetPlayerFromCharacter(target)
        if player and self.StatsService then
            self.StatsService:ModifyHealth(player, -amount)
        else
            humanoid:TakeDamage(amount)
        end

        if self.Client.ShowDamageNumber then
            self.Client.ShowDamageNumber:FireAll(target, amount, false)
        end
        if self.Client.HitEffect then
            self.Client.HitEffect:FireAll(target)
        end
    end
end

-- Deal damage that ignores shields and resistances
function CombatService:ApplyTrueDamage(target, amount, attacker)
    if not target or not target.Parent then return end
    local humanoid = target:FindFirstChildOfClass("Humanoid")
    if humanoid and humanoid.Health > 0 then
        if target:IsA("Model") then
            local player = game.Players:GetPlayerFromCharacter(target)
            if player and self.StatsService then
                self.StatsService:ModifyHealth(player, -amount)
            else
                humanoid.Health = math.max(humanoid.Health - amount, 0)
            end
        end
        if self.Client.ShowDamageNumber then
            self.Client.ShowDamageNumber:FireAll(target, amount, true)
        end
    end
end

-- Grant a temporary shield to a player’s character
--   player: Player
--   shieldValue: number
--   duration: seconds until it expires
function CombatService:GrantShield(target, shieldValue)
    if not target or shieldValue <= 0 then return end
    local player = nil
    if typeof(target) == "Instance" and target:IsA("Player") then
        player = target
    else
        player = game.Players:GetPlayerFromCharacter(target)
    end
    if player and self.StatsService then
        self.StatsService:ModifyStat(player, "Shield", shieldValue)
    elseif typeof(target) == "Instance" and target:IsA("Model") then
        local existing = target:FindFirstChild("Shield")
        if not existing then
            existing = Instance.new("NumberValue")
            existing.Name = "Shield"
            existing.Value = 0
            existing.Parent = target
        end
        existing.Value += shieldValue
    end
end

function CombatService:Heal(target, amount)
    if not target or amount <= 0 then return end
    local Players = game:GetService("Players")
    if typeof(target) == "Instance" and target:IsA("Player") then
        if self.StatsService then
            self.StatsService:ModifyHealth(target, amount)
        end
        return
    end

    local player = Players:GetPlayerFromCharacter(target)
    if player then
        if self.StatsService then
            self.StatsService:ModifyHealth(player, amount)
        end
    else
        local humanoid = target:FindFirstChildOfClass("Humanoid")
        if humanoid then
            humanoid.Health = math.min(humanoid.Health + amount, humanoid.MaxHealth)
        end
    end
end

-- Apply AoE damage around a position
function CombatService:ApplyAreaEffect(attacker, abilityData, position)
    local radius  = abilityData.Radius or 4
    local damage  = abilityData.Damage or 0
    local dtype   = abilityData.DamageType
    CombatFramework:CreateHitbox{
        Type         = "Sphere",
        OriginCFrame = CFrame.new(position),
        Radius       = radius,
        Duration     = 0.1,
        Filter       = { attacker and attacker.Character },
        OnHit        = function(target)
            self:ApplyDamage(attacker, target, damage, dtype)
        end,
    }
end

-- Generic status effect handler (e.g. DoT)
function CombatService:ApplyStatusEffect(target, effectData)
    if not target or not target.Parent then return end
    local duration = effectData.Duration or 0
    local interval = effectData.Interval or 1
    local damage = effectData.TickDamage or 0
    local elapsed = 0
    task.spawn(function()
        while target.Parent and elapsed < duration do
            if damage > 0 then
                self:ApplyDamage(effectData.Source, target, damage, effectData.DamageType)
            end
            elapsed += interval
            task.wait(interval)
        end
    end)
end

--   attacker: Player who applied the bleed (optional)
--   target: Instance (NPC or Player) to bleed
--   params: { BleedAmount = number, Duration = seconds }
function CombatService:ApplyBleed(attacker, target, params)
    if not target or not target.Parent then
        return
    end
    local humanoid = target:FindFirstChildOfClass("Humanoid")
    if not humanoid or humanoid.Health <= 0 then
        return
    end

    -- Track status
    local bleedAmount = params.BleedAmount
    if attacker and self.StatsService then
        bleedAmount = self.StatsService:ComputeStatusDamage(attacker, bleedAmount, "Bleed")
    end

    self.ActiveStatuses[target] = self.ActiveStatuses[target] or {}
    self.ActiveStatuses[target].Bleed = {
        Amount  = bleedAmount,
        EndTime = os.time() + params.Duration
    }

    -- Loop once per second
    spawn(function()
        while target and target.Parent
          and self.ActiveStatuses[target]
          and os.time() < self.ActiveStatuses[target].Bleed.EndTime
        do
            local hm = target:FindFirstChildOfClass("Humanoid")
            if hm and hm.Health > 0 then
                local plr = game.Players:GetPlayerFromCharacter(target)
                if plr and self.StatsService then
                    self.StatsService:ModifyHealth(plr, -bleedAmount)
                else
                    hm:TakeDamage(bleedAmount)
                end
                if self.Client.ShowDamageNumber then
                    self.Client.ShowDamageNumber:FireAll(target, bleedAmount, false)
                end
            end
            task.wait(1)
        end
        if self.ActiveStatuses[target] then
            self.ActiveStatuses[target].Bleed = nil
        end
    end)
end

return CombatService
