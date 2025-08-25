local Janitor = {}
Janitor.__index = Janitor

function Janitor.new()
    return setmetatable({ _tasks = {} }, Janitor)
end

function Janitor:Add(obj, methodName)
    methodName = (methodName == nil or methodName == true) and "Destroy" or methodName
    table.insert(self._tasks, {obj, methodName})
    return obj
end

function Janitor:Cleanup()
    for _, task in ipairs(self._tasks) do
        local obj, methodName = task[1], task[2]
        if typeof(obj) == "RBXScriptConnection" and methodName == "Disconnect" then
            obj:Disconnect()
        elseif typeof(obj) == "function" and methodName == true then
            obj()
        elseif obj and typeof(obj[methodName]) == "function" then
            obj[methodName](obj)
        end
    end
    table.clear(self._tasks)
end

Janitor.Destroy = Janitor.Cleanup

return Janitor
