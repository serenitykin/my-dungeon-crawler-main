-- ServerScriptService/Knit/AbilityService.lua
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players           = game:GetService("Players")
local Knit              = require(ReplicatedStorage.Knit.Knit)

local Projectile = require(script.Parent.Parent.Components.Projectile)
local Deployable = require(script.Parent.Parent.Components.Deployable)
local CombatFramework = require(ReplicatedStorage.SharedModules.CombatFramework)
local GenericExecutor = require(script.Parent.Executors.GenericExecutor)
local BeamComponent = require(ReplicatedStorage.SharedModules.AbilityComponents.BeamComponent)

local Executors = {
    Melee      = require(script.Parent.Executors.MeleeExecutor),
    Projectile = require(script.Parent.Executors.ProjectileExecutor),
    AoE        = require(script.Parent.Executors.AoEExecutor),
    Buff       = require(script.Parent.Executors.BuffExecutor),
}

-- Map additional ability types to an executor
Executors.Ranged     = Executors.Projectile
Executors.Projectile = Executors.Projectile
Executors.Beam       = GenericExecutor
Executors.Dash       = Executors.Melee
Executors.Leap       = Executors.Melee
Executors.Charge     = Executors.Melee
Executors.Counter    = Executors.Melee
Executors.Execute    = Executors.Melee
Executors.Combo      = Executors.Melee
Executors.Grapple    = Executors.Melee
Executors.Teleport   = Executors.Melee

Executors.AoE        = Executors.AoE
Executors.Zone       = Executors.AoE
Executors.ZoneBuff   = Executors.AoE
Executors.Deployable = Executors.AoE
Executors.Explode    = Executors.AoE

Executors.Buff       = Executors.Buff
Executors.Heal       = Executors.Buff
Executors.Shield     = Executors.Buff
Executors.Taunt      = Executors.Buff
Executors.Tether     = Executors.Buff
Executors.Toggle     = Executors.Buff
Executors.Resurrect  = Executors.Buff
Executors.Summon     = Executors.Buff
Executors.Curse      = Executors.Buff
Executors.Debuff     = Executors.Buff
Executors.Defense    = Executors.Buff
Executors.Control    = Executors.Buff
Executors.Clone      = Executors.Buff
Executors.Channel    = Executors.Buff
Executors.Activate   = Executors.Buff

setmetatable(Executors, { __index = function()
    return GenericExecutor
end })

-- load all class → ability lists
-- (each entry is now an *array* of tables, not a dict)
local AbilityDefs = require(ReplicatedStorage.SharedModules.AbilityDefinitions.AbilityDefinitions)

local AbilityService = Knit.CreateService {
    Name = "AbilityService",
    Client = {
        -- exposed to clients: returns (success: bool, reason: string?)
        -- client will now call: UseAbility(className, slotNumber, target)
        UseAbility = function() end,
        PromptEvolution = Knit.CreateSignal(),
        ConfirmEvolution = function() end,
        GetAvailableEvolutions = function() end,
        AbilityExecuted = Knit.CreateSignal(),
    },
}

function AbilityService:KnitInit()
    -- cooldowns: player → { abilityName = nextAllowedTimestamp }
    self._cooldowns = {}
    -- per-player ability levels
    self._levels = {}
    -- track toggle states per player
    self._toggles = {}
end

function AbilityService:KnitStart()
    self.DataService   = Knit.GetService("DataService")
    self.CombatService = Knit.GetService("CombatService")
    self.StatsService  = Knit.GetService("StatsService")
    self.Projectile    = Projectile
    self.Deployable    = Deployable
    self._executors    = Executors

    Players.PlayerRemoving:Connect(function(plr)
        self._cooldowns[plr] = nil
        self._levels[plr]    = nil
        self._toggles[plr]   = nil
    end)
end

-- Determine whether the ability should use magic or physical scaling
local function getDamageType(abilityType)
    if abilityType == "Melee" or abilityType == "Ranged" or abilityType == "Projectile" then
        return "Physical"
    end
    return "Magic"
end

-- Calculate final damage for a given ability entry
function AbilityService:_calculateDamage(player, abilityEntry)
    local base = abilityEntry.Damage or 0
    local scaling = abilityEntry.DamageScaling or 0
    local dtype = getDamageType(abilityEntry.Type)
    return self.StatsService:ComputeAbilityDamage(player, base, scaling, dtype)
end

function AbilityService:GetAbilityData(player, slot)
    local className = player:GetAttribute("SelectedClass")
    local classArray = AbilityDefs[className]
    if not classArray then return nil end
    return classArray[slot]
end

-- Check if the named ability is still on cooldown for this player
function AbilityService:IsOnCooldown(player, abilityName)
    self._cooldowns[player] = self._cooldowns[player] or {}
    local nextAllowed = self._cooldowns[player][abilityName] or 0
    return tick() < nextAllowed
end

-- Internal helper that performs the actual ability behaviour
function AbilityService:_executeAbility(player, abilityEntry, params)
    -- use rawget to avoid triggering the metatable fallback
    local executor = rawget(self._executors, abilityEntry.Name)
    if not executor then
        executor = rawget(self._executors, abilityEntry.Type)
    end
    if not executor then
        executor = self._executors[abilityEntry.Type]
    end
    if not executor then
        warn("[AbilityService] No executor for type", abilityEntry.Type)
        return
    end
    print(string.format("[AbilityService] Executing %s for %s", abilityEntry.Name, player.Name))
    local execParams = {}
    if typeof(params) == "Vector3" then
        execParams.TargetPosition = params
    elseif typeof(params) == "Instance" then
        execParams.Target = params
    elseif typeof(params) == "table" then
        execParams = params
    end
    executor:Execute(player, abilityEntry, execParams)
    print(string.format("[AbilityService] %s execution finished", abilityEntry.Name))
    if self.Client.AbilityExecuted then
        self.Client.AbilityExecuted:FireAll(player, abilityEntry.Name, target)
    end
end

-- Client calls: AbilityService.Client:UseAbility(player, className, slotNumber, target)
function AbilityService.Client:UseAbility(player, className, slotNumber, target)
    local service = self.Server
    local now     = tick()

    print(string.format("[AbilityService] UseAbility request from %s class %s slot %d", player.Name, tostring(className), slotNumber))

    -- prevent casting when the player is dead
    local char = player.Character
    local humanoid = char and char:FindFirstChildOfClass("Humanoid")
    if not humanoid or humanoid.Health <= 0 then
        return false, "Dead"
    end

    -- 1) find the class array
    local classArray = AbilityDefs[className]
    if not classArray then
        print("[AbilityService] Invalid class " .. tostring(className))
        return false, "InvalidClass"
    end

    -- 2) validate slot number
    if slotNumber < 1 or slotNumber > #classArray then
        print("[AbilityService] Invalid slot " .. slotNumber)
        return false, "InvalidSlot"
    end

    -- 3) get the ability‐table at index slotNumber
    local abilityEntry = classArray[slotNumber]
    if not abilityEntry or not abilityEntry.Name then
        print("[AbilityService] Slot " .. slotNumber .. " not defined")
        return false, "SlotNotDefined"
    end
    if slotNumber == 3 and abilityEntry.Type == "Passive" and (abilityEntry.Slot == 0 or not abilityEntry.Slot) then
        return false, "NotActive"
    end

    local params = {}
    if typeof(target) == "table" then
        params = target
    elseif typeof(target) == "Vector3" then
        params.TargetPosition = target
    elseif typeof(target) == "Instance" then
        params.Target = target
    end

    local abilityName = abilityEntry.Name

    if params.Stop then
        service:_executeAbility(player, abilityEntry, params)
        return true
    end

    -- 4) now look up cooldown by the string “abilityName”
    service._cooldowns[player] = service._cooldowns[player] or {}
    local nextAllowed = service._cooldowns[player][abilityName] or 0
    if now < nextAllowed then
        print("[AbilityService] Ability on cooldown")
        return false, "Cooldown"
    end

    -- consume mana if required
    if abilityEntry.ManaCost and abilityEntry.ManaCost > 0 then
        if not service.StatsService:ConsumeMana(player, abilityEntry.ManaCost) then
            print("[AbilityService] Not enough mana")
            return false, "NoMana"
        end
    end

    -- handle toggle abilities
    if abilityEntry.Type == "Toggle" then
        service._toggles[player] = service._toggles[player] or {}
        if service._toggles[player][abilityName] then
            service._toggles[player][abilityName] = nil
            print("[AbilityService] " .. abilityName .. " deactivated")
        else
            service._toggles[player][abilityName] = true
            print("[AbilityService] " .. abilityName .. " activated")
            if abilityEntry.ManaDrainPerSecond then
                task.spawn(function()
                    local maxMana = service.StatsService:GetStat(player, "MaxMana") or 0
                    local drain = abilityEntry.ManaDrainPerSecond * maxMana
                    while service._toggles[player] and service._toggles[player][abilityName] do
                        if drain > 0 and not service.StatsService:ConsumeMana(player, drain) then
                            service._toggles[player][abilityName] = nil
                            print("[AbilityService] " .. abilityName .. " deactivated (no mana)")
                            break
                        end
                        task.wait(1)
                    end
                end)
            end
        end
        return true
    end

    -- determine cooldown applying a default for basic attacks
    local cooldown = abilityEntry.Cooldown or 0
    if slotNumber == 1 then
        if abilityEntry.AttackSpeed then
            cooldown = abilityEntry.AttackSpeed
        elseif cooldown == 0 then
            cooldown = 0.5
        end
    end
    print(string.format("[AbilityService] %s used %s (slot %d)", player.Name, abilityName, slotNumber))
    if BeamComponent and BeamComponent.AbilityUsed then
        pcall(BeamComponent.AbilityUsed, player)
    end

    service:_executeAbility(player, abilityEntry, params)

    service._cooldowns[player][abilityName] = now + cooldown
    return true
end

function AbilityService:UseAbility(player, slot, params)
    local abilityData = self:GetAbilityData(player, slot)
    if not abilityData then
        return false, "InvalidSlot"
    end
    local executor = self._executors[abilityData.Type]
    assert(executor, "No executor for type " .. abilityData.Type)
    executor:Execute(player, abilityData, params or {})
    return true
end

-- Cast an ability by name using the same validation as the client call
function AbilityService:UseAbilityByName(player, abilityName, params)
    local className = player:GetAttribute("SelectedClass")
    local classArray = AbilityDefs[className]
    if not classArray then
        return false, "InvalidClass"
    end

    local entry
    for _, a in ipairs(classArray) do
        if a.Name == abilityName then
            entry = a
            break
        end
    end
    if not entry then
        return false, "InvalidAbility"
    end

    return self.Client:UseAbility(player, className, entry.Slot or 0, params and params.TargetPosition)
end

-- internal helper
local function getPlayerLevels(self, player)
    self._levels[player] = self._levels[player] or {}
    return self._levels[player]
end

function AbilityService:GetAbilityLevel(player, abilityName)
    local levels = getPlayerLevels(self, player)
    return levels[abilityName] or 1
end

-- Upgrade the named ability for this player; returns new level
function AbilityService:UpgradeAbility(player, abilityName)
    local levels = getPlayerLevels(self, player)
    local MAX_LEVEL = 5

    local currentLevel = levels[abilityName] or 1
    if currentLevel >= MAX_LEVEL then
        -- already at or above the cap; do nothing
        return currentLevel
    end

    local newLevel = currentLevel + 1
    levels[abilityName] = newLevel
    print(string.format("[AbilityService] %s upgraded %s to level %d", player.Name, abilityName, newLevel))

    if newLevel == MAX_LEVEL then
        -- reached max level, prompt the player to evolve if applicable
        local className = player:GetAttribute("SelectedClass")
        local classArray = AbilityDefs[className]
        if classArray then
            for _, entry in ipairs(classArray) do
                if entry.Name == abilityName and entry.EvolvesInto then
                    if self.Client.PromptEvolution then
                        self.Client.PromptEvolution:Fire(player, entry.EvolvesInto)
                    end
                    break
                end
            end
        end
    end

    return newLevel
end

function AbilityService.Client:ConfirmEvolution(player, newClass)
    print(string.format("[AbilityService] %s requested evolution to %s", player.Name, newClass))
    local ClassService = Knit.GetService("ClassService")
    ClassService:EvolveClass(player, newClass)
end

function AbilityService.Client:GetAvailableEvolutions(player)
    local service = self.Server
    local className = player:GetAttribute("SelectedClass")
    local classArray = AbilityDefs[className]
    local options = {}
    if classArray then
        for _, entry in ipairs(classArray) do
            if entry.EvolvesInto then
                local lvl = service:GetAbilityLevel(player, entry.Name)
                if lvl >= 5 then
                    table.insert(options, entry.EvolvesInto)
                end
            end
        end
    end
    print(string.format("[AbilityService] GetAvailableEvolutions for %s -> %s", player.Name, table.concat(options, ", ")))
    return options
end


return AbilityService
