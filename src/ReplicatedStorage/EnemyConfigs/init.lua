local configs = {}
for _, module in ipairs(script:GetChildren()) do
    if module:IsA("ModuleScript") then
        configs[module.Name] = require(module)
    end
end
return configs
