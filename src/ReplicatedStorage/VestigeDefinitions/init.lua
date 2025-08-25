local defs = {}

-- load all category modules in this folder
for _, moduleScript in ipairs(script:GetChildren()) do
    if moduleScript:IsA("ModuleScript") then
        defs[moduleScript.Name] = require(moduleScript)
    end
end

return defs
