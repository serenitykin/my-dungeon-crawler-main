local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage     = game:GetService("ServerStorage")
local Workspace         = game:GetService("Workspace")

local Knit = require(ReplicatedStorage.Knit.Knit)
local DungeonConfigs = require(ReplicatedStorage.DungeonConfigs)
local EnemyConfigs   = require(ReplicatedStorage.EnemyConfigs)
local AbilityDefs    = require(ReplicatedStorage.SharedModules.AbilityDefinitions.AbilityDefinitions)
local VestigeDefs    = require(ReplicatedStorage.VestigeDefinitions)
-- EnemyAI module is defined as "EnemyAI.server" in ServerScriptService/Components
local EnemyAI = require(script.Parent.Parent.Components.EnemyAI)
local PartyService = nil

local DungeonService = Knit.CreateService {
    Name = "DungeonService",
    Client = {
        OfferUpgrade = Knit.CreateSignal(),
        PromptNextWave = Knit.CreateSignal(),
    },
}

function DungeonService:KnitInit()
    self._active = false
    self._remaining = 0
    self._wave = 0
    self._startTime = 0
end

function DungeonService:KnitStart()
    print("[DungeonService] ready")
    self.AbilityService = Knit.GetService("AbilityService")
    self.VestigeService = Knit.GetService("VestigeService")
    PartyService = Knit.GetService("PartyService")
    self.Players = game:GetService("Players")
end

function DungeonService:_collectVestigeNames(count)
    local names = {}
    for _, def in pairs(VestigeDefs) do
        for n in pairs(def.Minor) do table.insert(names, n) end
        for n in pairs(def.Major) do table.insert(names, n) end
    end
    local result = {}
    for i = 1, math.min(count, #names) do
        local idx = math.random(1, #names)
        table.insert(result, names[idx])
        table.remove(names, idx)
    end
    return result
end

local function chooseWeighted(options)
    local total = 0
    for _, o in ipairs(options) do
        total += o.Weight or 1
    end
    local rand = math.random() * total
    for _, o in ipairs(options) do
        rand -= o.Weight or 1
        if rand <= 0 then
            return o.Wave
        end
    end
    return options[1] and options[1].Wave or {}
end

function DungeonService:_offerUpgrades()
    for _, player in ipairs(self.Players:GetPlayers()) do
        local className = player:GetAttribute("SelectedClass")
        local abilities = className and AbilityDefs[className]
        local abilityOptions = {}
        if abilities then
            for idx, entry in ipairs(abilities) do
                -- skip M1, M2 and passive which occupy indices 1-3
                if idx > 3 then
                    local level = self.AbilityService:GetAbilityLevel(player, entry.Name)
                    if level < 3 then
                        table.insert(abilityOptions, entry.Name)
                    end
                end
            end
        end
        local vestigeOptions = self:_collectVestigeNames(3)
        if self.Client.OfferUpgrade then
            self.Client.OfferUpgrade:Fire(player, abilityOptions, vestigeOptions)
        end
    end
end

function DungeonService:_waitForNextWave()
    self._waitingForStart = true
    if self.Client.PromptNextWave then
        for _, p in ipairs(self.Players:GetPlayers()) do
            self.Client.PromptNextWave:Fire(p)
        end
    end
    local start = os.time()
    while self._waitingForStart and os.time() - start < 5 do
        task.wait(0.5)
    end
    self._waitingForStart = false
end

local function spawnEnemy(self, enemyType, pos, scale)
    local cfg = EnemyConfigs[enemyType]
    local modelName = (cfg and cfg.Model) or enemyType

    local template = ServerStorage.Assets:FindFirstChild(modelName) or Workspace:FindFirstChild(modelName)
    if not template then
        template = Workspace:FindFirstChild("Dummy")
    end
    if not template then return end
    local clone = template:Clone()
    clone.Parent = Workspace.DungeonMap or Workspace
    if clone.PrimaryPart then
        clone:PivotTo(CFrame.new(pos))
    else
        clone:MoveTo(pos)
    end
    if scale and cfg then
        cfg = table.clone(cfg)
        if cfg.Health then cfg.Health *= scale end
        if cfg.Damage then cfg.Damage *= scale end
    end
    EnemyAI.Init(clone, cfg)
    local hum = clone:FindFirstChildOfClass("Humanoid")
    if hum then
        hum.Died:Connect(function()
            self._remaining -= 1
        end)
    end
    self._remaining += 1
end

function DungeonService:_spawnHazard()
    local hazard = Instance.new("Part")
    hazard.Name = "Hazard"
    hazard.Size = Vector3.new(6,1,6)
    hazard.Anchored = true
    hazard.CanCollide = false
    hazard.Color = Color3.fromRGB(255,0,0)
    hazard.Position = Vector3.new(math.random(-10,10), 1, math.random(-10,10))
    hazard.Parent = Workspace.DungeonMap or Workspace

    local CombatService = Knit.GetService("CombatService")
    hazard.Touched:Connect(function(hit)
        local player = game.Players:GetPlayerFromCharacter(hit.Parent)
        if player then
            CombatService:ApplyDamage(nil, hit.Parent, 5, "Magic")
        end
    end)

    task.delay(8, function()
        if hazard and hazard.Parent then
            hazard:Destroy()
        end
    end)
end

local function runWave(self, wave)
    self._wave += 1
    local partySize = 0
    if PartyService then
        local party = PartyService:GetParty(self.Players:GetPlayers()[1])
        partySize = party and #party.Members or #self.Players:GetPlayers()
    end
    local scale = 1 + 0.5 * math.max(partySize - 1, 0)
    for _, entry in ipairs(wave) do
        for i = 1, entry.Count do
            local pos = Vector3.new(math.random(-10,10), 5, math.random(-10,10))
            spawnEnemy(self, entry.EnemyType, pos, scale)
        end
    end
    if math.random() < 0.3 then
        self:_spawnHazard()
    end
    while self._remaining > 0 do
        task.wait(0.5)
    end
    self:_offerUpgrades()
    self:_waitForNextWave()
end

function DungeonService:RunDungeon(configName)
    if self._active then return end
    local config = DungeonConfigs[configName]
    if not config then return end
    self._active = true
    self._wave = 0
    self._startTime = os.clock()

    for _, stage in ipairs(config.Stages) do
        if stage.Waves then
            for _, wave in ipairs(stage.Waves) do
                runWave(self, wave)
            end
        elseif stage.WaveChoices then
            local chosen = chooseWeighted(stage.WaveChoices)
            runWave(self, chosen)
        elseif stage.Boss then
            local count = stage.Boss.Count or 1
            for i = 1, count do
                spawnEnemy(self, stage.Boss.EnemyType, Vector3.new(0,5,0))
            end
            while self._remaining > 0 do
                task.wait(0.5)
            end
            self:_offerUpgrades()
            self:_waitForNextWave()
        end
    end

    self._active = false

    local elapsed = os.clock() - self._startTime
    local leaderboard = Knit.GetService("LeaderboardService")
    for _, plr in ipairs(self.Players:GetPlayers()) do
        leaderboard:SetRunResults(plr, math.floor(elapsed), self._wave)
    end
end

function DungeonService:_grantAbility(player, abilityName)
    if not abilityName then return false end
    self.AbilityService:UpgradeAbility(player, abilityName)
    return true
end

function DungeonService:_grantVestige(player, vestigeName)
    if not vestigeName then return false end
    self.VestigeService:PickupVestige(player, vestigeName)
    return true
end

function DungeonService.Client.PickAbilityUpgrade(self, player, abilityName)
    return self.Server:_grantAbility(player, abilityName)
end

function DungeonService.Client.PickVestige(self, player, vestigeName)
    return self.Server:_grantVestige(player, vestigeName)
end

function DungeonService.Client.StartNextWave(self, player)
    self.Server._waitingForStart = false
end

return DungeonService
