local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Knit = require(ReplicatedStorage.Knit.Knit)
local AbilityDefs = require(ReplicatedStorage.SharedModules.AbilityDefinitions.AbilityDefinitions)
local VestigeDefs = require(ReplicatedStorage.VestigeDefinitions)
local ClassDefs   = require(ReplicatedStorage.SharedModules.ClassDefinitions)

local DebugMenu = Knit.CreateController { Name = "DebugMenu" }

function DebugMenu:KnitInit()
    self.Player = Players.LocalPlayer
    self.DungeonService = Knit.GetService("DungeonService")
    self.ClassService = Knit.GetService("ClassService")
    self.AbilityService = Knit.GetService("AbilityService")
end

local function getAbilities(className)
    local list = {}
    local arr = AbilityDefs[className]
    if arr then
        for i, entry in ipairs(arr) do
            -- skip M1, M2 and passive (indices 1‑3)
            if i > 3 and entry.Name then
                table.insert(list, entry.Name)
            end
        end
    end
    table.sort(list)
    return list
end

local function getClassNames()
    local list = {}
    for name, def in pairs(ClassDefs) do
        if def.Stats then -- only base classes define Stats
            table.insert(list, name)
        end
    end
    table.sort(list)
    return list
end

local function getVestigeCategories()
    local list = {}
    for name in pairs(VestigeDefs) do
        table.insert(list, name)
    end
    table.sort(list)
    return list
end

local function getVestigesByCategory(cat)
    local list = {}
    local def = VestigeDefs[cat]
    if def then
        for name in pairs(def.Minor) do table.insert(list, name) end
        for name in pairs(def.Major) do table.insert(list, name) end
    end
    table.sort(list)
    return list
end

local function getVestiges()
    local list = {}
    for _, cat in pairs(VestigeDefs) do
        for name in pairs(cat.Minor) do
            table.insert(list, name)
        end
        for name in pairs(cat.Major) do
            table.insert(list, name)
        end
    end
    table.sort(list)
    return list
end

function DebugMenu:_createGui()
    local gui = Instance.new("ScreenGui")
    gui.Name = "DebugMenu"
    gui.Enabled = false
    gui.ResetOnSpawn = false
    gui.Parent = self.Player:WaitForChild("PlayerGui")

    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(0, 220, 0, 420)
    frame.Position = UDim2.new(0, 20, 0.2, 0)
    frame.BackgroundColor3 = Color3.fromRGB(30,30,30)
    frame.BackgroundTransparency = 0.2
    frame.BorderSizePixel = 0
    frame.Parent = gui

    local classTitle = Instance.new("TextLabel")
    classTitle.Size = UDim2.new(1,0,0,20)
    classTitle.BackgroundTransparency = 1
    classTitle.Text = "Select Class"
    classTitle.TextColor3 = Color3.new(1,1,1)
    classTitle.Parent = frame

    local classFrame = Instance.new("ScrollingFrame")
    classFrame.Size = UDim2.new(1,-10,0,120)
    classFrame.Position = UDim2.new(0,5,0,25)
    classFrame.BackgroundTransparency = 1
    classFrame.CanvasSize = UDim2.new(0,0,0,0)
    classFrame.BorderSizePixel = 0
    classFrame.Parent = frame

    local classLayout = Instance.new("UIListLayout")
    classLayout.Parent = classFrame
    classLayout.Padding = UDim.new(0,5)

    local abilityTitle = Instance.new("TextLabel")
    abilityTitle.Size = UDim2.new(1,0,0,20)
    abilityTitle.Position = UDim2.new(0,0,0,155)
    abilityTitle.BackgroundTransparency = 1
    abilityTitle.Text = "Upgrade Ability"
    abilityTitle.TextColor3 = Color3.new(1,1,1)
    abilityTitle.Parent = frame

    local abilityFrame = Instance.new("ScrollingFrame")
    abilityFrame.Size = UDim2.new(1,-10,0,120)
    abilityFrame.Position = UDim2.new(0,5,0,180)
    abilityFrame.BackgroundTransparency = 1
    abilityFrame.CanvasSize = UDim2.new(0,0,0,0)
    abilityFrame.BorderSizePixel = 0
    abilityFrame.Parent = frame

    local abilityLayout = Instance.new("UIListLayout")
    abilityLayout.Parent = abilityFrame
    abilityLayout.Padding = UDim.new(0,5)

    local vestigeTitle = Instance.new("TextLabel")
    vestigeTitle.Size = UDim2.new(1,0,0,20)
    vestigeTitle.Position = UDim2.new(0,0,0,310)
    vestigeTitle.BackgroundTransparency = 1
    vestigeTitle.Text = "Give Vestige"
    vestigeTitle.TextColor3 = Color3.new(1,1,1)
    vestigeTitle.Parent = frame

    local vestigeFrame = Instance.new("ScrollingFrame")
    vestigeFrame.Size = UDim2.new(1,-10,0,120)
    vestigeFrame.Position = UDim2.new(0,5,0,335)
    vestigeFrame.BackgroundTransparency = 1
    vestigeFrame.CanvasSize = UDim2.new(0,0,0,0)
    vestigeFrame.BorderSizePixel = 0
    vestigeFrame.Parent = frame

    local vestigeLayout = Instance.new("UIListLayout")
    vestigeLayout.Parent = vestigeFrame
    vestigeLayout.Padding = UDim.new(0,5)

    self.Gui = gui
    self._classFrame = classFrame
    self._abilityFrame = abilityFrame
    self._vestigeFrame = vestigeFrame
end

function DebugMenu:_refreshLists()
    self._classFrame:ClearAllChildren()
    local cLayout = Instance.new("UIListLayout")
    cLayout.Parent = self._classFrame
    cLayout.Padding = UDim.new(0,5)

    self._abilityFrame:ClearAllChildren()
    local aLayout = Instance.new("UIListLayout")
    aLayout.Parent = self._abilityFrame
    aLayout.Padding = UDim.new(0,5)

    self._vestigeFrame:ClearAllChildren()
    local vLayout = Instance.new("UIListLayout")
    vLayout.Parent = self._vestigeFrame
    vLayout.Padding = UDim.new(0,5)

    local classes = getClassNames()
    for _, cname in ipairs(classes) do
        local btn = Instance.new("TextButton")
        btn.Size = UDim2.new(1,0,0,24)
        btn.Text = cname
        btn.Parent = self._classFrame
        btn.MouseButton1Click:Connect(function()
            self.ClassService:SelectClass(cname)
            print("[DebugMenu] Selected class", cname)
            task.wait(0.1)
            self:_refreshLists()
        end)
    end
    local cHeight = (#classes)*29
    self._classFrame.CanvasSize = UDim2.new(0,0,0,cHeight)

    local className = self.Player:GetAttribute("SelectedClass")
    local abilities = className and getAbilities(className) or {}
    for _, name in ipairs(abilities) do
        local btn = Instance.new("TextButton")
        btn.Size = UDim2.new(1,0,0,24)
        btn.Text = name
        btn.Parent = self._abilityFrame
        btn.MouseButton1Click:Connect(function()
            self.DungeonService:PickAbilityUpgrade(name)
            print("[DebugMenu] Gave ability upgrade", name)
        end)
    end
    local totalHeight = (#abilities)*29
    self._abilityFrame.CanvasSize = UDim2.new(0,0,0,totalHeight)

    local categories = getVestigeCategories()
    for _, cat in ipairs(categories) do
        local btn = Instance.new("TextButton")
        btn.Size = UDim2.new(1,0,0,24)
        btn.Text = cat
        btn.Parent = self._vestigeFrame
        btn.MouseButton1Click:Connect(function()
            self:_openVestigeCategory(cat)
        end)
    end
    local vHeight = (#categories)*29
    self._vestigeFrame.CanvasSize = UDim2.new(0,0,0,vHeight)
end

function DebugMenu:_openVestigeCategory(cat)
    local names = getVestigesByCategory(cat)
    local gui = Instance.new("ScreenGui")
    gui.Name = "VestigeSubGui"
    gui.ResetOnSpawn = false
    gui.Parent = self.Player:WaitForChild("PlayerGui")

    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(0,200,0,260)
    frame.Position = UDim2.new(0.5,-100,0.5,-130)
    frame.BackgroundColor3 = Color3.fromRGB(40,40,40)
    frame.BackgroundTransparency = 0.2
    frame.BorderSizePixel = 0
    frame.Parent = gui

    local list = Instance.new("ScrollingFrame")
    list.Size = UDim2.new(1,-10,1,-40)
    list.Position = UDim2.new(0,5,0,30)
    list.CanvasSize = UDim2.new(0,0,0,0)
    list.BackgroundTransparency = 1
    list.BorderSizePixel = 0
    list.Parent = frame

    local layout = Instance.new("UIListLayout", list)
    layout.Padding = UDim.new(0,5)

    local title = Instance.new("TextLabel", frame)
    title.Size = UDim2.new(1,0,0,24)
    title.BackgroundTransparency = 1
    title.Text = cat .. " Vestiges"
    title.TextColor3 = Color3.new(1,1,1)

    for _, vname in ipairs(names) do
        local btn = Instance.new("TextButton")
        btn.Size = UDim2.new(1,0,0,24)
        btn.Text = vname
        btn.Parent = list
        btn.MouseButton1Click:Connect(function()
            self.DungeonService:PickVestige(vname)
            local def = VestigeDefs[cat]
            local info = def.Minor[vname] or def.Major[vname]
            if info and info.Effects then
                print("[DebugMenu] Gave vestige", vname, info.Effects)
            else
                print("[DebugMenu] Gave vestige", vname)
            end
        end)
    end

    list.CanvasSize = UDim2.new(0,0,0,#names*29)

    local close = Instance.new("TextButton", frame)
    close.Size = UDim2.new(0,60,0,24)
    close.Position = UDim2.new(1,-65,1,-29)
    close.Text = "Close"
    close.MouseButton1Click:Connect(function()
        gui:Destroy()
    end)
end

function DebugMenu:_showEvolutionPrompt(newClass)
    local gui = Instance.new("ScreenGui")
    gui.Name = "EvolutionPrompt"
    gui.ResetOnSpawn = false
    gui.Parent = self.Player:WaitForChild("PlayerGui")

    local frame = Instance.new("Frame", gui)
    frame.Size = UDim2.new(0,180,0,90)
    frame.Position = UDim2.new(0.5,-90,0.5,-45)
    frame.BackgroundColor3 = Color3.fromRGB(50,50,50)
    frame.BackgroundTransparency = 0.2
    frame.BorderSizePixel = 0

    local label = Instance.new("TextLabel", frame)
    label.Size = UDim2.new(1,0,0,30)
    label.BackgroundTransparency = 1
    label.TextColor3 = Color3.new(1,1,1)
    label.Text = "Evolve into "..newClass.."?"

    local yes = Instance.new("TextButton", frame)
    yes.Size = UDim2.new(0.45,0,0,28)
    yes.Position = UDim2.new(0.05,0,1,-33)
    yes.Text = "Yes"
    yes.MouseButton1Click:Connect(function()
        self.AbilityService:ConfirmEvolution(newClass)
        gui:Destroy()
    end)

    local no = Instance.new("TextButton", frame)
    no.Size = UDim2.new(0.45,0,0,28)
    no.Position = UDim2.new(0.5,0,1,-33)
    no.Text = "No"
    no.MouseButton1Click:Connect(function()
        gui:Destroy()
    end)
end

function DebugMenu:KnitStart()
    self:_createGui()
    self:_refreshLists()

    if self.ClassService.Evolve then
        self.ClassService.Evolve:Connect(function()
            self:_refreshLists()
        end)
    end

    UserInputService.InputBegan:Connect(function(input, gp)
        if gp then return end
        if input.KeyCode == Enum.KeyCode.F6 then
            self.Gui.Enabled = not self.Gui.Enabled
            if self.Gui.Enabled then
                self:_refreshLists()
            end
        end
    end)
end

return DebugMenu
