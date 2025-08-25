-- src/ServerScriptService/ServerTurnHandler.server.lua
-- Listens for TurnEvent.OnServerEvent(player, lookDir); validates it, and (if needed) corrects via RotateCorrectionEvent.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

-- ------------------------------------------------------------------------------
-- Both Remotes now live under ReplicatedStorage/Remotes/Movement
-- ------------------------------------------------------------------------------
local Remotes = require(ReplicatedStorage.RemotesAPI)
local TurnEvent = Remotes("TurnEvent")
local RotateCorrectionEvt = Remotes("RotateCorrectionEvent")

-- Fall back angle if HrP’s forward is degenerate (Y=0)
local YAW_ANGLE = math.rad(45)
-- How much Y or magnitude error we’ll tolerate
local MAX_HORIZONTAL_DIFF = 0.1

TurnEvent:OnServerEvent(function(request, lookDir)
    local player = request.Client
    -- 1) Must be a Vector3
    if typeof(lookDir) ~= "Vector3" then
        return
    end

    -- 2) Y component must be near zero
    if math.abs(lookDir.Y) > MAX_HORIZONTAL_DIFF then
        -- invalid—will correct below
    else
        -- 3) Horizontal magnitude must be ˜ 1
        local horiz = Vector3.new(lookDir.X, 0, lookDir.Z)
        local mag   = horiz.Magnitude
        if mag >= (1 - MAX_HORIZONTAL_DIFF) and mag <= (1 + MAX_HORIZONTAL_DIFF) then
            -- Valid! No correction needed
            return
        end
    end

    -- If we reach here, the client’s lookDir was invalid—compute a safe fallback
    local character = player.Character
    if not character then
        return
    end

    -- Prefer HumanoidRootPart, else Torso (R6)
    local hrp = character:FindFirstChild("HumanoidRootPart")
    if not hrp then
        hrp = character:FindFirstChild("Torso")
    end
    if not hrp then
        return
    end

    -- Grab the current forward projection
    local currentLook = hrp.CFrame.LookVector
    local horizontal  = Vector3.new(currentLook.X, 0, currentLook.Z)
    if horizontal.Magnitude < 0.001 then
        -- If extremely small, default to 45° iso
        horizontal = CFrame.Angles(0, YAW_ANGLE, 0).LookVector
    else
        horizontal = horizontal.Unit
    end

    -- Fire the correction once
    if RotateCorrectionEvt then
        RotateCorrectionEvt:FireClient(player, horizontal)
    end
end, {"Vector3"})
