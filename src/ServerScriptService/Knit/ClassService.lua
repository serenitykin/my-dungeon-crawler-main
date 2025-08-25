-- src/ServerScriptService/Knit/ClassService.lua
-- Morph players into published class models by AssetId, clone default Animate scripts

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players           = game:GetService("Players")
local InsertService     = game:GetService("InsertService")
local StarterPlayer     = game:GetService("StarterPlayer")
local Workspace         = game:GetService("Workspace")

local Knit      = require(ReplicatedStorage.Knit.Knit)
local ClassDefs = require(ReplicatedStorage.SharedModules.ClassDefinitions)
local AssetMap  = require(ReplicatedStorage.ClassModelAssets)

local ClassService = Knit.CreateService {
    Name = "ClassService",
    Client = {
        SelectClass = function() end,
        GetPlayerClass = function() end,
        Evolve = Knit.CreateSignal(),
    },
}

function ClassService:KnitInit()
    -- build sorted list of class names
    self.available = {}
    for name in pairs(ClassDefs) do
        table.insert(self.available, name)
    end
    table.sort(self.available)
    self._conns = {}
end

function ClassService:KnitStart()
    -- cache DataService once Knit is live
    self.DataService = Knit.GetService("DataService")
    self.StatsService = Knit.GetService("StatsService")
    -- automatically morph players when they spawn if they already selected a class
    Players.PlayerAdded:Connect(function(player)
        player.CharacterAdded:Connect(function(char)
            local prof = self.DataService.Profiles[player]
            local className = prof and prof.Data.selectedClass
            if className then
                self:_onCharacterSpawn(player, char)
            end
        end)

        if player.Character then
            local prof = self.DataService.Profiles[player]
            local className = prof and prof.Data.selectedClass
            if className then
                self:_onCharacterSpawn(player, player.Character)
            end
        end
    end)
end

function ClassService.Client:SelectClass(player, className)
    local service = self.Server
    if not table.find(service.available, className) then
        return false
    end

    -- save selection
    local prof = service.DataService.Profiles[player]
    if prof then
        prof.Data.selectedClass = className
    end

    -- hook spawn once
    if not service._conns[player] then
        service._conns[player] = player.CharacterAdded:Connect(function(char)
            service:_onCharacterSpawn(player, char)
            service._conns[player]:Disconnect()
            service._conns[player] = nil
        end)
    end

    -- respawn to trigger morph
    player:LoadCharacter()
    return true
end

function ClassService:_onCharacterSpawn(player, oldChar)
    -- get chosen class
    local prof      = self.DataService.Profiles[player]
    local className = prof and prof.Data.selectedClass
    if not className then return end

    -- record spawn CFrame
    local root = oldChar.PrimaryPart or oldChar:FindFirstChild("HumanoidRootPart")
    local cf   = root and root.CFrame or CFrame.new(0,5,0)

    -- always set the selected class attribute
    player:SetAttribute("SelectedClass", className)

    local classDef = ClassDefs[className]
    if not classDef then
        warn(string.format("[ClassService] Unknown class '%s' for %s", tostring(className), player.Name))
        return
    end

    -- get asset ID; ignore placeholder IDs when morphing
    local assetId = AssetMap[className]
    if not assetId or assetId <= 0 then
        -- apply base stats to current character without morphing
        local stats    = classDef.Stats or {}
        local humanoid = oldChar:FindFirstChildOfClass("Humanoid")
        if humanoid then
            humanoid.MaxHealth = stats.MaxHealth or humanoid.MaxHealth
            humanoid.Health    = humanoid.MaxHealth
            humanoid.WalkSpeed = stats.WalkSpeed or humanoid.WalkSpeed
        end
        if self.StatsService then
            if stats.MaxHealth then
                self.StatsService:SetStat(player, "MaxHealth", stats.MaxHealth)
                self.StatsService:SetHealth(player, stats.MaxHealth)
            end
            if stats.MaxMana then
                self.StatsService:SetStat(player, "MaxMana", stats.MaxMana)
                self.StatsService:SetStat(player, "Mana", stats.MaxMana)
            end
        end
        return
    end

    -- remove default avatar
    oldChar:Destroy()

    -- try InsertService
    local ok, folder = pcall(InsertService.LoadAsset, InsertService, assetId)
    local model = ok and folder and folder:FindFirstChildWhichIsA("Model")

    -- fallback to GetObjects
    if not model then
        local arr = game:GetObjects("rbxassetid://"..assetId)
        model = arr[1]:IsA("Model") and arr[1] or nil
    end
    if not model then return end

    -- position & parent
    model.Name = player.Name
    if model.PrimaryPart then
        model:SetPrimaryPartCFrame(cf)
    end
    model.Parent = Workspace
    player.Character = model
    player:SetAttribute("SelectedClass", className)

    -- clone Animate scripts so default animations run
    local scs = StarterPlayer:WaitForChild("StarterCharacterScripts")
    for _, script in ipairs(scs:GetChildren()) do
        script:Clone().Parent = model
    end

    -- apply base stats
    local stats   = ClassDefs[className].Stats or {}
    local humanoid = model:FindFirstChildOfClass("Humanoid")
    if humanoid then
        humanoid.MaxHealth = stats.MaxHealth or humanoid.MaxHealth
        humanoid.Health    = humanoid.MaxHealth
        humanoid.WalkSpeed = stats.WalkSpeed or humanoid.WalkSpeed
    end

    if self.StatsService then
        if stats.MaxHealth then
            self.StatsService:SetStat(player, "MaxHealth", stats.MaxHealth)
            self.StatsService:SetHealth(player, stats.MaxHealth)
        end
        if stats.MaxMana then
            self.StatsService:SetStat(player, "MaxMana", stats.MaxMana)
            self.StatsService:SetStat(player, "Mana", stats.MaxMana)
        end
    end
end

function ClassService:EvolveClass(player, newClass)
    print(string.format("[ClassService] Evolving %s into %s", player.Name, newClass))
    local prof = self.DataService.Profiles[player]
    if not prof then return false end
    prof.Data.selectedClass = newClass
    player:SetAttribute("SelectedClass", newClass)
    if player.Character then
        self:_onCharacterSpawn(player, player.Character)
    end
    if self.Client.Evolve then
        self.Client.Evolve:Fire(player, newClass)
    end
    return true
end

function ClassService.Client:GetPlayerClass(player)
    local prof = self.Server.DataService.Profiles[player]
    return prof and prof.Data.selectedClass
end

return ClassService
