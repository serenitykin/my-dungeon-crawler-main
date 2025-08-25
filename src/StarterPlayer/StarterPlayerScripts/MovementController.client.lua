-- src/StarterPlayer/StarterPlayerScripts/MovementController.client.lua
-- Client-side movement (R6-compatible) + client-side rotation + server validation.
--   • Moves locally with humanoid:Move(...)  
--   • Rotates locally each frame for instant “face-mouse”  
--   • Sends a TurnEvent to the server ONLY when lookDir changes enough  
--   • Listens for a RotateCorrectionEvent from the server to force-correct if needed.

local Players           = game:GetService("Players")
local RunService        = game:GetService("RunService")
local UserInputService  = game:GetService("UserInputService")
local Workspace         = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Knit              = require(ReplicatedStorage.Knit.Knit)
local Janitor           = require(ReplicatedStorage.Knit.Util.Janitor)

local player = Players.LocalPlayer
local camera = Workspace.CurrentCamera
local janitor = Janitor.new()

-- ------------------------------------------------------------------------------
-- Access movement-related Remotes via RemotesAPI
-- ------------------------------------------------------------------------------
local Remotes = require(ReplicatedStorage.RemotesAPI)
local TurnEvent = Remotes("TurnEvent")
local RotateCorrectionEvt = Remotes("RotateCorrectionEvent")

local movementSvc
Knit.OnStart():andThen(function()
    movementSvc = Knit.GetService("MovementService")
end)


-- State variables
local inputDirection = Vector2.new(0, 0)    -- tracks WASD/arrow keys
local ExternalMoveDirection
local lastSentLookDir = nil                 -- last vector we sent to server
local lastForward     = Vector3.new(0, 0, -1)-- default forward
local lastRight       = Vector3.new(1, 0, 0) -- default right
local humanoid        = nil                 -- assigned in onCharacterAdded

-- ------------------------------------------------------------------------------
-- Helper: Clamp a vector so that Y=0 and unit-length (or close)
-- ------------------------------------------------------------------------------
local function getFlatUnit(vec)
    local f = Vector3.new(vec.X, 0, vec.Z)
    if f.Magnitude < 0.001 then
        return nil
    end
    return f.Unit
end

-- ------------------------------------------------------------------------------
-- WHEN the server sends a correction, snap immediately to that forward
-- ------------------------------------------------------------------------------
if RotateCorrectionEvt then
    janitor:Add(RotateCorrectionEvt:OnClientEvent(function(_, correctedLookDir)
        if not player.Character then
            return
        end
        local hrp = player.Character:FindFirstChild("HumanoidRootPart") or player.Character:FindFirstChild("Torso")
        if hrp and typeof(correctedLookDir) == "Vector3" then
            hrp.CFrame = CFrame.new(hrp.CFrame.Position, hrp.CFrame.Position + correctedLookDir)
        end
    end), "Disconnect")
end

-- ------------------------------------------------------------------------------
-- CHARACTER spawns ? grab Humanoid/RootPart, disable AutoRotate
-- ------------------------------------------------------------------------------
local function onCharacterAdded(character)
    humanoid = character:FindFirstChildOfClass("Humanoid")
    local hrp = character:FindFirstChild("HumanoidRootPart") or character:FindFirstChild("Torso")
    if hrp and humanoid then
        humanoid.AutoRotate = false
        -- Set initial last-forward to whatever the character is facing
        local initialLook = getFlatUnit(hrp.CFrame.LookVector)
        if initialLook then
            lastForward = initialLook
            lastRight   = Vector3.new(-lastForward.Z, 0, lastForward.X)
        end
    end
end

if player.Character then
    onCharacterAdded(player.Character)
end
janitor:Add(player.CharacterAdded:Connect(onCharacterAdded), "Disconnect")

-- ------------------------------------------------------------------------------
-- UPDATE inputDirection on key-down
-- ------------------------------------------------------------------------------
janitor:Add(UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed or input.UserInputType ~= Enum.UserInputType.Keyboard then
        return
    end
    local k = input.KeyCode
    if k == Enum.KeyCode.W or k == Enum.KeyCode.Up then
        inputDirection += Vector2.new(0, 1)
    elseif k == Enum.KeyCode.S or k == Enum.KeyCode.Down then
        inputDirection += Vector2.new(0, -1)
    elseif k == Enum.KeyCode.A or k == Enum.KeyCode.Left then
        inputDirection += Vector2.new(-1, 0)
    elseif k == Enum.KeyCode.D or k == Enum.KeyCode.Right then
        inputDirection += Vector2.new(1, 0)
    end
end), "Disconnect")

-- ------------------------------------------------------------------------------
-- UPDATE inputDirection on key-up
-- ------------------------------------------------------------------------------
janitor:Add(UserInputService.InputEnded:Connect(function(input, gameProcessed)
    if gameProcessed or input.UserInputType ~= Enum.UserInputType.Keyboard then
        return
    end
    local k = input.KeyCode
    if k == Enum.KeyCode.W or k == Enum.KeyCode.Up then
        inputDirection -= Vector2.new(0, 1)
    elseif k == Enum.KeyCode.S or k == Enum.KeyCode.Down then
        inputDirection -= Vector2.new(0, -1)
    elseif k == Enum.KeyCode.A or k == Enum.KeyCode.Left then
        inputDirection -= Vector2.new(-1, 0)
    elseif k == Enum.KeyCode.D or k == Enum.KeyCode.Right then
        inputDirection -= Vector2.new(1, 0)
    end
end), "Disconnect")

-- ------------------------------------------------------------------------------
-- EVERY FRAME: cast a ray under the mouse, build lookDir, rotate locally, send RPC if changed
-- ------------------------------------------------------------------------------
janitor:Add(RunService.RenderStepped:Connect(function()
    if not player.Character or not humanoid then
        return
    end

    local hrp = player.Character:FindFirstChild("HumanoidRootPart") or player.Character:FindFirstChild("Torso")
    if not hrp then
        return
    end

    -- 1) Raycast from camera through mouse to ground plane (Y=hrp.Y)
    local mouseRay    = camera:ScreenPointToRay(UserInputService:GetMouseLocation().X, UserInputService:GetMouseLocation().Y)
    local planeOrigin = Vector3.new(0, hrp.Position.Y, 0)
    local planeNormal = Vector3.new(0, 1, 0)
    local denom       = planeNormal:Dot(mouseRay.Direction)
    if math.abs(denom) < 1e-6 then
        return
    end
    local t = (planeOrigin - mouseRay.Origin):Dot(planeNormal) / denom
    if t < 0 then
        return
    end
    local hitPoint = mouseRay.Origin + mouseRay.Direction * t

    -- 2) Build horizontal lookDir (ignore Y)
    local rawLookDir = Vector3.new(hitPoint.X - hrp.Position.X, 0, hitPoint.Z - hrp.Position.Z)
    if rawLookDir.Magnitude < 0.01 then
        -- If mouse is exactly over the character, keep previous lastForward
        rawLookDir = lastForward
    end
    local lookDir = rawLookDir.Unit

    -- 3) Rotate locally for immediate responsiveness
    hrp.CFrame = CFrame.new(hrp.Position, hrp.Position + lookDir)

    -- 4) If lookDir changed significantly from last sent, fire the RPC
    if not lastSentLookDir or (lookDir - lastSentLookDir).Magnitude > 0.01 then
        lastSentLookDir = lookDir
        local success, err = pcall(function()
            TurnEvent:FireServer(lookDir)
        end)
        if not success then
            warn("MovementController: TurnEvent:FireServer error:", err)
        end
    end

    -- 5) Compute camera-relative axes (only if we’re not 100% top-down)
    local camLook  = Vector3.new(camera.CFrame.LookVector.X, 0, camera.CFrame.LookVector.Z)
    if camLook.Magnitude > 0.1 then
        lastForward = camLook.Unit
        lastRight   = Vector3.new(-lastForward.Z, 0, lastForward.X)
    end

    -- 6) Move the humanoid locally
    local moveVector = Vector3.new()
    local dir2 = inputDirection
    if ExternalMoveDirection then
        dir2 = ExternalMoveDirection
    end
    if dir2.Magnitude > 0 then
        dir2 = dir2.Unit
        moveVector = lastForward * dir2.Y + lastRight * dir2.X
    end
    humanoid:Move(moveVector, false)
    if movementSvc and moveVector.Magnitude > 0 then
        movementSvc:Move(moveVector)
    end
end), "Disconnect")

