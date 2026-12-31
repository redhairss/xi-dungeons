-----------------------------------
-- forever_whispermaze (the Dungeons mod)
-- The server wants a file for every instance. This one hands everything to modules/dungeons/lua/dungeons.lua.
-----------------------------------
local instanceObject = {}

for _, name in ipairs({ 'registryRequirements', 'entryRequirements', 'onInstanceCreated', 'onInstanceCreatedCallback', 'afterInstanceRegister',
    'onInstanceTimeUpdate', 'onInstanceFailure', 'onInstanceProgressUpdate', 'onInstanceComplete', 'onEventUpdate', 'onEventFinish' }) do
    instanceObject[name] = function(...)
        local script = xi.dungeons and xi.dungeons.scriptOf and xi.dungeons.scriptOf('forever_whispermaze')
        if script then
            return script[name](...)
        end
    end
end

return instanceObject
