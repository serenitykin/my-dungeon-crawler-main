-- IsometricCamera.client.lua
-- Smooth isometric camera with:
--  • A “focus” point that lags behind the player (with adjustable leash for sprinting)
--  • Soft blending between isometric pitch and top-down pitch
--  • Smart fading for low obstacles (walls shorter than camera height), falling back to top-down for taller walls
--  • Camera shake when pressing “E” to simulate a powerful ability (with stronger magnitude)
--  • Sprint toggle on “G” which increases leash distance, follow speed, and pushes the camera farther back

local RunService        = game:GetService("RunService")
local Players           = game:GetService("Players")
local Workspace         = game:GetService("Workspace")
local UserInputService  = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Janitor           = require(ReplicatedStorage.Knit.Util.Janitor)
local Knit              = require(ReplicatedStorage.Knit.Knit)

local UserSettings = require(ReplicatedStorage:WaitForChild("UserSettings"))

local player = Players.LocalPlayer
local camera = Workspace.CurrentCamera
local janitor = Janitor.new()

-- Connect to AbilityService once Knit starts
local AbilityService
Knit.OnStart():andThen(function()
    AbilityService = Knit.GetService("AbilityService")
    if AbilityService and AbilityService.AbilityExecuted then
        AbilityService.AbilityExecuted:Connect(function(srcPlayer, abilityName)
            if srcPlayer == player and abilityName == "LaserBeam" then
                shakeTimeLeft   = LASER_SHAKE_DURATION
                shakeCurrentMag = LASER_SHAKE_MAGNITUDE
            end
        end)
    end
end)

-- ---------------------------------------------------------------------------
-- Configuration
-- ---------------------------------------------------------------------------
-- Yaw is currently set to zero for a slightly less angled look
local YAW_ANGLE         = math.rad(0)
-- True isometric pitch (˜35.264°)
local ISO_PITCH_ANGLE   = math.atan(1 / math.sqrt(2))
-- Top-down pitch (0°)
local TOPDOWN_PITCH     = 0

-- Base distance from focus to camera for angled view
local DISTANCE          = 20
-- Distance when sprinting (push camera further back)
local SPRINT_DISTANCE    = 30

-- Vertical offset above the focus point
local HEIGHT            = 10

-- How quickly the camera’s CFrame lerps toward its target (larger = snappier)
local CAMERA_SPEED      = 8

-- Focus-point follow speeds
local FOCUS_FOLLOW_WALK_SPEED    = 5    -- when NOT sprinting
local FOCUS_FOLLOW_SPRINT_SPEED  = 10   -- when sprinting
-- Focus-point max leash distances
local FOCUS_LEASH_WALK_DISTANCE  = 6    -- when NOT sprinting
local FOCUS_LEASH_SPRINT_DISTANCE= 12   -- when sprinting

-- How quickly the pitch blends between ISO and TOP-DOWN (larger = faster blend)
local PITCH_BLEND_SPEED  = 5

-- Fade settings for low obstacles
local FADE_TRANSPARENCY  = 0.5  -- the transparency to apply to faded parts

-- Shake settings for “powerful ability” (press E)
local SHAKE_DURATION      = 0.2   -- seconds
-- Stronger shake magnitude
local SHAKE_MAGNITUDE     = 2
local SHAKE_DAMPING       = 3     -- how quickly the shake fades out (larger = faster damp)
local LASER_SHAKE_DURATION = 0.1
local LASER_SHAKE_MAGNITUDE = 1

-- ---------------------------------------------------------------------------
-- Internal state
-- ---------------------------------------------------------------------------
local character, humanoid, hrp
local focusPosition       -- Vector3
local currentPitch        = ISO_PITCH_ANGLE  -- starts at isometric angle
local isSprinting         = false
local fadingParts         = {}               -- {[Instance] = originalTransparency}
local shakeTimeLeft       = 0
local shakeCurrentMag     = 0

-- RaycastParams so we ignore the player’s own character
local rayParams = RaycastParams.new()
rayParams.FilterType = Enum.RaycastFilterType.Blacklist

-- ---------------------------------------------------------------------------
-- Utility: Restore any previously-faded parts’ transparencies
-- ---------------------------------------------------------------------------
local function restoreFadedParts()
	for part, origTransparency in pairs(fadingParts) do
		if part and part:IsDescendantOf(workspace) then
			part.Transparency = origTransparency
		end
	end
	table.clear(fadingParts)
end

-- ---------------------------------------------------------------------------
-- Called when the player’s character spawns / respawns
-- Initializes humanoid, HRP, focus, rayParams filter, etc.
-- ---------------------------------------------------------------------------
local function onCharacterAdded(char)
	character = char
	humanoid  = char:WaitForChild("Humanoid")
	hrp       = char:WaitForChild("HumanoidRootPart")

	humanoid.AutoRotate = false
	rayParams.FilterDescendantsInstances = { char }

	-- Initialize focus right on the HRP
	focusPosition = hrp.Position

	-- Force camera to Scriptable immediately
	camera.CameraType = Enum.CameraType.Scriptable

	-- Reset pitch
	currentPitch = ISO_PITCH_ANGLE
end

-- If character already exists on join, call onCharacterAdded now
if player.Character then
        onCharacterAdded(player.Character)
end
janitor:Add(player.CharacterAdded:Connect(onCharacterAdded), "Disconnect")

-- ---------------------------------------------------------------------------
-- Handle Input: 
--  • “G” held down ? start sprint; released ? stop sprint
--  • “E” pressed ? trigger camera shake
-- ---------------------------------------------------------------------------
janitor:Add(UserInputService.InputBegan:Connect(function(input, gameProcessed)
	if gameProcessed or input.UserInputType ~= Enum.UserInputType.Keyboard then
		return
	end

	if input.KeyCode == Enum.KeyCode.G then
		isSprinting = true
	elseif input.KeyCode == Enum.KeyCode.E then
		-- Start shake
		shakeTimeLeft   = SHAKE_DURATION
		shakeCurrentMag = SHAKE_MAGNITUDE
        end
end), "Disconnect")

janitor:Add(UserInputService.InputEnded:Connect(function(input, gameProcessed)
	if gameProcessed or input.UserInputType ~= Enum.UserInputType.Keyboard then
		return
	end

        if input.KeyCode == Enum.KeyCode.G then
                isSprinting = false
        end
end), "Disconnect")

-- ---------------------------------------------------------------------------
-- Compute the camera’s target CFrame given:
--   • anchorPos: the focusPosition
--   • blendedPitch: a value between ISO_PITCH_ANGLE and 0
--   • obstructedTall: whether a TALL wall blocks view
--   • camDistance: how far back the camera should sit (varies if sprinting)
-- Returns: targetCFrame (CFrame)
-- ---------------------------------------------------------------------------
local function computeTargetCFrame(anchorPos, blendedPitch, obstructedTall, camDistance)
	if not obstructedTall then
		-- Angled isometric with the blended pitch and camDistance
		local isoOffset = CFrame.Angles(-blendedPitch, YAW_ANGLE, 0) * Vector3.new(0, 0, camDistance)
		local camPos    = anchorPos + Vector3.new(0, HEIGHT, 0) + isoOffset
		local lookAt    = anchorPos + Vector3.new(0, HEIGHT * 0.5, 0)
		return CFrame.new(camPos, lookAt)
	else
		-- Tall wall: full top-down (use base DISTANCE for overhead)
		local camPos = anchorPos + Vector3.new(0, HEIGHT + DISTANCE, 0)
		return CFrame.new(camPos, anchorPos)
	end
end

-- ---------------------------------------------------------------------------
-- Main loop: update focusPosition, occlusion & fading, pitch blending, shake, and camera lerp
-- ---------------------------------------------------------------------------
janitor:Add(RunService.RenderStepped:Connect(function(dt)
	-- 1) Force Scriptable camera each frame (prevents zoom/pan)
	if camera.CameraType ~= Enum.CameraType.Scriptable then
		camera.CameraType = Enum.CameraType.Scriptable
	end

	-- If character not ready yet, bail early (camera remains locked)
	if not (character and hrp) then
		return
	end

	-- -------------------------------------------------------------------------
	-- 2) Update focusPosition to chase the HRP with max leash & follow-speed
	-- -------------------------------------------------------------------------
	local rootPos    = hrp.Position
	local toRoot     = rootPos - focusPosition
	local distToRoot = toRoot.Magnitude

	-- Choose leash & follow-speed based on sprint flag
	local maxLeash   = isSprinting and FOCUS_LEASH_SPRINT_DISTANCE or FOCUS_LEASH_WALK_DISTANCE
	local followSpd  = isSprinting and FOCUS_FOLLOW_SPRINT_SPEED or FOCUS_FOLLOW_WALK_SPEED

	if distToRoot > maxLeash then
		-- Snap focus to within maxLeash of HRP
		focusPosition = rootPos - toRoot.Unit * maxLeash
	else
		-- Lerp focus toward HRP
		local t = math.clamp(followSpd * dt, 0, 1)
		focusPosition = focusPosition + toRoot * t
	end

	-- -------------------------------------------------------------------------
	-- 3) Occlusion check & fading for “short” obstacles
	-- -------------------------------------------------------------------------
	-- First, restore any previously faded parts
	restoreFadedParts()

	-- Build lookTarget (chest height) & ideal isometric camera position (using ISO_PITCH_ANGLE & base DISTANCE)
	local lookTarget    = focusPosition + Vector3.new(0, HEIGHT * 0.5, 0)
	local fullIsoOffset = CFrame.Angles(-ISO_PITCH_ANGLE, YAW_ANGLE, 0) * Vector3.new(0, 0, DISTANCE)
	local idealIsoPos   = focusPosition + Vector3.new(0, HEIGHT, 0) + fullIsoOffset

	local rayDir    = idealIsoPos - lookTarget
	local rayResult = Workspace:Raycast(lookTarget, rayDir, rayParams)

	local obstructedTall = false  -- true if a TALL wall blocks view
	local shouldFade     = nil    -- part to fade if it’s SHORT

	if rayResult then
		local hitPart   = rayResult.Instance
		local partTopY  = hitPart.Position.Y + (hitPart.Size.Y / 2)
		local cameraIsoY = idealIsoPos.Y

		if partTopY <= cameraIsoY then
			-- Part is shorter than camera height ? fade it
			shouldFade = hitPart
		else
			-- Part is tall enough to fully block ? go top-down
			obstructedTall = true
		end
	end

	if shouldFade then
		if not fadingParts[shouldFade] then
			fadingParts[shouldFade] = shouldFade.Transparency
		end
		shouldFade.Transparency = FADE_TRANSPARENCY
	end

	-- -------------------------------------------------------------------------
	-- 4) Blend pitch between ISO and TOP-DOWN
	-- -------------------------------------------------------------------------
	local targetPitch = obstructedTall and TOPDOWN_PITCH or ISO_PITCH_ANGLE
	local pitchDelta  = targetPitch - currentPitch
	local blendFactor = math.clamp(PITCH_BLEND_SPEED * dt, 0, 1)
	currentPitch      = currentPitch + pitchDelta * blendFactor

	-- -------------------------------------------------------------------------
	-- 5) Determine which distance to use for angled view (sprinting or walking)
	-- -------------------------------------------------------------------------
	local camDistance = isSprinting and SPRINT_DISTANCE or DISTANCE

	-- -------------------------------------------------------------------------
	-- 6) Compute the camera’s target CFrame for this frame
	-- -------------------------------------------------------------------------
	local targetCFrame = computeTargetCFrame(focusPosition, currentPitch, obstructedTall, camDistance)

	-- -------------------------------------------------------------------------
	-- 7) Apply camera shake if active
	-- -------------------------------------------------------------------------
        if UserSettings.CameraShake and shakeTimeLeft > 0 then
		-- Random offset in a sphere of radius shakeCurrentMag
		local randX       = (math.random() * 2 - 1) * shakeCurrentMag
		local randY       = (math.random() * 2 - 1) * shakeCurrentMag
		local randZ       = (math.random() * 2 - 1) * shakeCurrentMag
		local shakeOffset = Vector3.new(randX, randY, randZ)

		-- Attach offset after the target CFrame
		targetCFrame = targetCFrame * CFrame.new(shakeOffset)

		-- Decrease shake timer and magnitude
		shakeTimeLeft   = shakeTimeLeft - dt
		shakeCurrentMag = math.max(shakeCurrentMag - SHAKE_DAMPING * dt, 0)
	end

	-- -------------------------------------------------------------------------
	-- 8) Smoothly lerp camera toward targetCFrame
	-- -------------------------------------------------------------------------
        local alpha = math.clamp(CAMERA_SPEED * dt, 0, 1)
        camera.CFrame = camera.CFrame:Lerp(targetCFrame, alpha)
end), "Disconnect")
