local ActionBinder = {}

local actions = {}

local function normalize(name)
    if typeof(name) == "string" then
        return name:lower()
    end
    return name
end

local function safeCall(fn, name, ...)
    local ok, result = pcall(fn, ...)
    if not ok then
        warn(string.format("[ActionBinder:%s] %s", tostring(name), result))
    end
end

function ActionBinder:Register(name, callback)
    assert(typeof(name) == "string", "Action name must be a string.")
    assert(typeof(callback) == "function", "Action callback must be a function.")
    actions[normalize(name)] = callback
end

function ActionBinder:Unregister(name)
    actions[normalize(name)] = nil
end

function ActionBinder:Invoke(name, ...)
    local handler = actions[normalize(name)]
    if not handler then
        warn(string.format("[ActionBinder] '%s' is not registered.", tostring(name)))
        return
    end
    safeCall(handler, name, ...)
end

function ActionBinder:Resolve(handler)
    if typeof(handler) == "function" then
        return handler
    elseif typeof(handler) == "string" then
        local actionName = handler
        return function(...)
            ActionBinder:Invoke(actionName, ...)
        end
    end
    return function() end
end

function ActionBinder:GetRegistered()
    local copy = {}
    for key, value in pairs(actions) do
        copy[key] = value
    end
    return copy
end

return ActionBinder


