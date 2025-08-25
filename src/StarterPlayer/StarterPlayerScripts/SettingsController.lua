local Players = game:GetService("Players")
local ContextActionService = game:GetService("ContextActionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Knit = require(ReplicatedStorage.Knit.Knit)

local UserSettings = require(ReplicatedStorage:WaitForChild("UserSettings"))

local SettingsController = Knit.CreateController { Name = "SettingsController" }

function SettingsController:KnitStart()
    local player = Players.LocalPlayer
    local gui = Instance.new("ScreenGui")
    gui.Name = "SettingsGui"
    gui.ResetOnSpawn = false
    gui.Enabled = false
    gui.Parent = player:WaitForChild("PlayerGui")

    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(0, 220, 0, 180)
    frame.Position = UDim2.new(0.5, -100, 0.5, -50)
    frame.BackgroundColor3 = Color3.new(0,0,0)
    frame.BackgroundTransparency = 0.4
    frame.BorderSizePixel = 0
    frame.Parent = gui

    local shakeToggle = Instance.new("TextButton", frame)
    shakeToggle.Size = UDim2.new(1, -10, 0, 40)
    shakeToggle.Position = UDim2.new(0,5,0,5)
    shakeToggle.Text = "Camera Shake: ON"

    local graphicsToggle = Instance.new("TextButton", frame)
    graphicsToggle.Size = UDim2.new(1, -10, 0, 40)
    graphicsToggle.Position = UDim2.new(0,5,0,55)
    graphicsToggle.Text = "Low Graphics: OFF"

    local flashToggle = Instance.new("TextButton", frame)
    flashToggle.Size = UDim2.new(1, -10, 0, 40)
    flashToggle.Position = UDim2.new(0,5,0,105)
    flashToggle.Text = "Screen Flashes: ON"

    local colorblindToggle = Instance.new("TextButton", frame)
    colorblindToggle.Size = UDim2.new(1, -10, 0, 40)
    colorblindToggle.Position = UDim2.new(0,5,0,155)
    colorblindToggle.Text = "Colorblind: NONE"

    local function refresh()
        shakeToggle.Text = "Camera Shake: " .. (UserSettings.CameraShake and "ON" or "OFF")
        graphicsToggle.Text = "Low Graphics: " .. (UserSettings.LowGraphics and "ON" or "OFF")
        flashToggle.Text = "Screen Flashes: " .. (UserSettings.DisableFlashes and "OFF" or "ON")
        colorblindToggle.Text = "Colorblind: " .. (UserSettings.ColorblindMode or "NONE")
    end

    shakeToggle.MouseButton1Click:Connect(function()
        UserSettings.CameraShake = not UserSettings.CameraShake
        refresh()
    end)

    graphicsToggle.MouseButton1Click:Connect(function()
        UserSettings.LowGraphics = not UserSettings.LowGraphics
        refresh()
    end)

    flashToggle.MouseButton1Click:Connect(function()
        UserSettings.DisableFlashes = not UserSettings.DisableFlashes
        refresh()
    end)

    colorblindToggle.MouseButton1Click:Connect(function()
        if UserSettings.ColorblindMode == "None" then
            UserSettings.ColorblindMode = "Deuteranopia"
        elseif UserSettings.ColorblindMode == "Deuteranopia" then
            UserSettings.ColorblindMode = "Protanopia"
        else
            UserSettings.ColorblindMode = "None"
        end
        refresh()
    end)

    refresh()

    ContextActionService:BindAction("ToggleSettings", function(_, state)
        if state == Enum.UserInputState.Begin then
            gui.Enabled = not gui.Enabled
        end
    end, false, Enum.KeyCode.O)
end

return SettingsController
