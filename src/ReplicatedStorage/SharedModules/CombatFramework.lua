local RunService        = game:GetService("RunService")
local CollectionService = game:GetService("CollectionService")
local Workspace         = game:GetService("Workspace")
local Janitor           = require(game:GetService("ReplicatedStorage").Knit.Util.Janitor)

local CombatFramework = {}

-- If a value is a function, call it and expect a CFrame result
local function resolveCFrame(cf)
    if typeof(cf) == "function" then
        local ok, result = pcall(cf)
        if ok and typeof(result) == "CFrame" then
            return result
        end
        return CFrame.identity
    end
    return cf or CFrame.identity
end

-- Utility: get top-level Model with a Humanoid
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

-- Check if model passes tag filters
local function passesTagFilter(model, data)
    if data.IgnoreTags then
        for _, tag in ipairs(data.IgnoreTags) do
            if CollectionService:HasTag(model, tag) then
                return false
            end
        end
    end

    if data.RequiredTags then
        for _, tag in ipairs(data.RequiredTags) do
            if not CollectionService:HasTag(model, tag) then
                return false
            end
        end
    end

    if data.AnyTags then
        local ok = false
        for _, tag in ipairs(data.AnyTags) do
            if CollectionService:HasTag(model, tag) then
                ok = true
                break
            end
        end
        if not ok then
            return false
        end
    end
    return true
end

-- Main creation function
function CombatFramework:CreateHitbox(data)
    data = data or {}
    local duration   = data.Duration or 0.1
    local startCF    = resolveCFrame(data.OriginCFrame)
    local filterList = data.Filter or {}
    local debounce   = data.Debounce ~= false
    local hitInterval = data.HitInterval or 0
    local maxHits    = data.MaxHits or math.huge
    local onHit      = data.OnHit
    local onComplete = data.OnComplete

    local function getCurrentCF()
        if typeof(data.OriginCFrame) == "function" then
            return resolveCFrame(data.OriginCFrame)
        end
        return startCF
    end

    local params = OverlapParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    params.FilterDescendantsInstances = filterList

    local janitor = Janitor.new()
    local hitTimes = {}

    local hitCount = 0

    local function cleanup()
        janitor:Cleanup()
        if conn then conn:Disconnect() end
        if onComplete then onComplete() end
    end

    local function processHit(obj)
        if hitCount >= maxHits then return end

        local model = getHumanoidModel(obj)
        if not model then return end
        if not passesTagFilter(model, data) then return end

        if debounce then
            if hitTimes[model] then return end
            hitTimes[model] = true
            if onHit then onHit(model) end
        else
            local nextAllowed = hitTimes[model] or 0
            local now = os.clock()
            if now >= nextAllowed then
                hitTimes[model] = now + hitInterval
                if onHit then onHit(model) end
            else
                return
            end
        end

        hitCount += 1
        if hitCount >= maxHits then
            cleanup()
        end
    end

    if data.Type == "RaySweep" then
        local rays   = data.Rays or 5
        local arc    = math.rad(data.Angle or 90)
        local radius = data.Radius or 5
        local cf     = getCurrentCF()
        local origin = cf.Position
        local dir    = cf.LookVector
        local up     = cf.UpVector
        local rp = RaycastParams.new()
        rp.FilterType = Enum.RaycastFilterType.Exclude
        rp.FilterDescendantsInstances = filterList
        for i = 1, rays do
            local t = (i - 1)/(rays - 1)
            local rot = CFrame.fromAxisAngle(up, arc*(t - 0.5))
            local castDir = rot:VectorToWorldSpace(dir)
            local result = Workspace:Raycast(origin, castDir * radius, rp)
            if result and result.Instance then
                processHit(result.Instance)
            end
        end
        task.delay(duration, cleanup)
        return janitor
    end

    local elapsed = 0
    local conn
    local function update()
        elapsed += RunService.Heartbeat:Wait()
        if elapsed > duration then
            cleanup()
            return
        end

        local hits
        if data.Type == "Sphere" then
            local cf = getCurrentCF()
            hits = Workspace:GetPartBoundsInRadius(cf.Position, data.Radius or 4, params)
        elseif data.Type == "Capsule" then
            local radius = data.Radius or 2
            local cf = getCurrentCF()
            local halfHeight = (data.Size and data.Size.Y or 4)/2 - radius
            local dir = cf.UpVector
            local c1 = cf.Position + dir * halfHeight
            local c2 = cf.Position - dir * halfHeight
            hits = Workspace:GetPartBoundsInRadius(c1, radius, params)
            for _, h in ipairs(Workspace:GetPartBoundsInRadius(c2, radius, params)) do
                table.insert(hits, h)
            end
        else -- Box default
            local size = data.Size or Vector3.new(4,4,4)
            hits = Workspace:GetPartBoundsInBox(getCurrentCF(), size, params)
        end
        for _, obj in ipairs(hits) do
            processHit(obj)
        end
    end

    conn = RunService.Heartbeat:Connect(update)
    janitor:Add(conn, "Disconnect")
    task.delay(duration, cleanup)
    return janitor
end

return CombatFramework
