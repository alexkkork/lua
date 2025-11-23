--[[
    Premium Glassmorphism UI Library + Example (V8 Compatibility)
    Universal Script
]]

local LibraryBundle = function()
    local Library = {}
    local modules = {}

    local function LoadModule(name)
        if not modules[name] then return nil end
        if modules[name].cached then return modules[name].cached end
        
        local moduleFn = modules[name].fn
        local result = moduleFn()
        modules[name].cached = result
        return result
    end

modules["Compatibility"] = {
    fn = function()
        local Compatibility = {}

local testOrder = {"UNC", "sUNC", "FileIO", "Networking", "Replication"}

local testMatrix = {
    UNC = {
        {
            id = "getgenv",
            label = "getgenv / getrenv",
            check = function()
                return type(getgenv) == "function" and type(getrenv) == "function"
            end
        },
        {
            id = "debug",
            label = "debug library",
            check = function()
                return type(debug) == "table" and type(debug.getupvalues) == "function"
            end
        },
        {
            id = "hookfunction",
            label = "hookfunction",
            check = function()
                return type(hookfunction) == "function"
            end
        },
        {
            id = "newcclosure",
            label = "newcclosure",
            check = function()
                return type(newcclosure) == "function"
            end
        }
    },
    sUNC = {
        {
            id = "syn_table",
            label = "syn table",
            check = function()
                return type(syn) == "table"
            end
        },
        {
            id = "protect_gui",
            label = "syn.protect_gui",
            check = function()
                return type(syn) == "table" and type(syn.protect_gui) == "function"
            end
        },
        {
            id = "secure_call",
            label = "secure_call",
            check = function()
                if type(syn) == "table" and type(syn.secure_call) == "function" then
                    return true
                end
                return type(secure_call) == "function"
            end
        },
        {
            id = "queue_on_teleport",
            label = "queue_on_teleport",
            check = function()
                if type(queue_on_teleport) == "function" or type(queueteleport) == "function" then
                    return true
                end
                return type(syn) == "table" and type(syn.queue_on_teleport) == "function"
            end
        },
        {
            id = "setidentity",
            label = "setthreadidentity",
            check = function()
                if type(setthreadidentity) == "function" or type(setidentity) == "function" then
                    return true
                end
                return type(syn) == "table" and type(syn.set_thread_identity) == "function"
            end
        }
    },
    FileIO = {
        {
            id = "writefile",
            label = "writefile/readfile",
            check = function()
                return type(writefile) == "function" and type(readfile) == "function"
            end
        },
        {
            id = "folders",
            label = "makefolder/isfolder",
            check = function()
                return type(makefolder) == "function"
            end
        }
    },
    Networking = {
        {
            id = "http_request",
            label = "http_request",
            check = function()
                if type(http_request) == "function" or type(request) == "function" then
                    return true
                end
                return type(syn) == "table" and type(syn.request) == "function"
            end
        },
        {
            id = "websocket",
            label = "websocket support",
            check = function()
                if type(websocket) == "table" and type(websocket.connect) == "function" then
                    return true
                end
                return type(syn) == "table" and type(syn.websocket) == "table"
            end
        }
    },
    Replication = {
        {
            id = "replicatesingle",
            label = "replicate_single",
            check = function()
                return type(replicate_single) == "function" or type(replicatesingle) == "function"
            end
        },
        {
            id = "desync",
            label = "server desync hooks",
            check = function()
                if type(syn) ~= "table" then
                    return false
                end
                return type(syn.start_desync) == "function" or type(syn.toggle_desync) == "function"
            end
        }
    }
}

Compatibility.SUNCSources = {}
Compatibility.LastReport = nil

local function runTest(fn)
    local ok, result = pcall(fn)
    if not ok then
        return false, result
    end
    return result and true or false, nil
end

function Compatibility:Check(onStep)
    local report = {
        Executor = (identifyexecutor and identifyexecutor())
            or (getexecutorname and getexecutorname())
            or "Unknown",
        Timestamp = os.time(),
        Tests = {}
    }
    
    local totalTests = 0
    for _, category in ipairs(testOrder) do
        local tests = testMatrix[category]
        if tests then
            totalTests += #tests
        end
    end
    totalTests = math.max(totalTests, 1)
    
    local completed = 0
    for _, category in ipairs(testOrder) do
        local tests = testMatrix[category]
        if tests and #tests > 0 then
            local group = {
                Items = {},
                Passed = 0,
                Total = #tests,
                AllPassed = false
            }
            
            for _, test in ipairs(tests) do
                local label = string.format("[%s] %s", category, test.label)
                local passed, err = runTest(test.check)
                completed += 1
                
                if type(onStep) == "function" then
                    onStep({
                        Category = category,
                        Id = test.id,
                        Label = label,
                        Progress = completed / totalTests,
                        Passed = passed
                    })
                end
                
                if passed then
                    group.Passed += 1
                end
                
                table.insert(group.Items, {
                    Id = test.id,
                    Name = test.label,
                    Passed = passed,
                    Error = err
                })
            end
            
            group.AllPassed = group.Passed == group.Total
            report.Tests[category] = group
        end
    end
    
    report.UNC = report.Tests.UNC and report.Tests.UNC.AllPassed or false
    report.sUNC = report.Tests.sUNC and report.Tests.sUNC.AllPassed or false
    report.FileIO = report.Tests.FileIO and report.Tests.FileIO.AllPassed or false
    report.Networking = report.Tests.Networking and report.Tests.Networking.AllPassed or false
    report.Replication = report.Tests.Replication and report.Tests.Replication.AllPassed or false
    report.Completed = os.time()
    Compatibility.LastReport = report
    return report
end

function Compatibility:GetReportLines(report)
    report = report or self.LastReport
    if not report then
        return {"No compatibility data yet."}
    end
    
    local lines = {
        string.format("Executor: %s", report.Executor)
    }
    
    for _, category in ipairs(testOrder) do
        local group = report.Tests[category]
        if group then
            local state = group.AllPassed and "PASS" or "FAIL"
            table.insert(lines, string.format("%s: %s (%d/%d)", category, state, group.Passed, group.Total))
        end
    end
    
    return lines
end

function Compatibility:SetSUNCSources(sources)
    if type(sources) == "string" then
        self.SUNCSources = {sources}
        return
    end
    if type(sources) == "table" then
        self.SUNCSources = sources
    end
end

function Compatibility:RunSUNC(customUrl)
    local urls = {}
    
    if type(customUrl) == "string" then
        table.insert(urls, customUrl)
    end
    
    for _, url in ipairs(self.SUNCSources) do
        table.insert(urls, url)
    end
    
    if #urls == 0 then
        return false, "No sUNC URLs configured."
    end
    
    for _, url in ipairs(urls) do
        local ok, body = pcall(function()
            return game:HttpGet(url)
        end)
        if ok and type(body) == "string" and #body > 0 then
            local executed, err = pcall(function()
                loadstring(body)()
            end)
            if executed then
                return true, url
            else
                warn(string.format("[Compatibility] sUNC script error (%s): %s", url, err))
            end
        else
            warn(string.format("[Compatibility] Unable to fetch sUNC script from %s", url))
        end
    end
    
    return false, "All configured sUNC URLs failed."
end


        return Compatibility
    end
}

modules["Notifications"] = {
    fn = function()
        local Notifications = {}
local Utility = LoadModule("Utility")
local ThemeManager = LoadModule("ThemeManager")

local container = nil

function Notifications:Init(gui)
    container = Instance.new("Frame")
    container.Name = "NotificationContainer"
    container.Size = UDim2.new(0, 300, 1, -20)
    container.Position = UDim2.new(1, -320, 0, 10)
    container.BackgroundTransparency = 1
    container.Parent = gui
    
    local layout = Instance.new("UIListLayout")
    layout.SortOrder = Enum.SortOrder.LayoutOrder
    layout.Padding = UDim.new(0, 10)
    layout.VerticalAlignment = Enum.VerticalAlignment.Bottom
    layout.Parent = container
end

function Notifications:Notify(options)
    if not container then return end
    options = options or {}
    local title = options.Title or "Notification"
    local content = options.Content or "Message"
    local duration = options.Duration or 3
    
    local frame = Instance.new("Frame")
    frame.Name = "Notification"
    frame.Size = UDim2.new(1, 0, 0, 0) -- Start small
    frame.BackgroundColor3 = ThemeManager.Theme.Background
    frame.BackgroundTransparency = 0.1
    frame.BorderSizePixel = 0
    frame.ClipsDescendants = true
    frame.Parent = container
    
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 6)
    corner.Parent = frame
    
    local stroke = Instance.new("UIStroke")
    stroke.Color = ThemeManager.Theme.Outline
    stroke.Thickness = 1
    stroke.Parent = frame
    
    local titleLabel = Instance.new("TextLabel")
    titleLabel.Size = UDim2.new(1, -20, 0, 20)
    titleLabel.Position = UDim2.new(0, 10, 0, 5)
    titleLabel.BackgroundTransparency = 1
    titleLabel.Text = title
    titleLabel.TextColor3 = ThemeManager.Theme.Accent
    titleLabel.Font = ThemeManager.Theme.FontBold
    titleLabel.TextSize = 14
    titleLabel.TextXAlignment = Enum.TextXAlignment.Left
    titleLabel.Parent = frame
    
    local contentLabel = Instance.new("TextLabel")
    contentLabel.Size = UDim2.new(1, -20, 0, 0)
    contentLabel.Position = UDim2.new(0, 10, 0, 25)
    contentLabel.BackgroundTransparency = 1
    contentLabel.Text = content
    contentLabel.TextColor3 = ThemeManager.Theme.Text
    contentLabel.Font = ThemeManager.Theme.Font
    contentLabel.TextSize = 12
    contentLabel.TextXAlignment = Enum.TextXAlignment.Left
    contentLabel.TextWrapped = true
    contentLabel.Parent = frame
    
    -- Progress Bar
    local progress = Instance.new("Frame")
    progress.Size = UDim2.new(1, 0, 0, 2)
    progress.Position = UDim2.new(0, 0, 1, -2)
    progress.BackgroundColor3 = ThemeManager.Theme.Accent
    progress.BorderSizePixel = 0
    progress.Parent = frame
    
    -- Animate In
    Utility:Tween(frame, TweenInfo.new(0.5, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {Size = UDim2.new(1, 0, 0, 60)})
    Utility:Tween(progress, TweenInfo.new(duration, Enum.EasingStyle.Linear, Enum.EasingDirection.In), {Size = UDim2.new(0, 0, 0, 2)})
    
    delay(duration, function()
        Utility:Tween(frame, TweenInfo.new(0.5, Enum.EasingStyle.Quart, Enum.EasingDirection.In), {Size = UDim2.new(1, 0, 0, 0), BackgroundTransparency = 1})
        wait(0.5)
        frame:Destroy()
    end)
end


        return Notifications
    end
}

modules["ThemeManager"] = {
    fn = function()
        local ThemeManager = {}

ThemeManager.Theme = {
    Accent = Color3.fromRGB(0, 170, 255),
    Background = Color3.fromRGB(15, 15, 15),
    SectionBackground = Color3.fromRGB(25, 25, 25),
    Text = Color3.fromRGB(255, 255, 255),
    SubText = Color3.fromRGB(170, 170, 170),
    Outline = Color3.fromRGB(40, 40, 40),
    Hover = Color3.fromRGB(35, 35, 35),
    Shadow = Color3.fromRGB(0, 0, 0),
    Font = Enum.Font.Gotham,
    FontBold = Enum.Font.GothamBold
}

ThemeManager.AnimationSpeed = 0.4
ThemeManager.ThemeUpdate = Instance.new("BindableEvent") -- V8: Live Updates

ThemeManager.Presets = {
    Default = {
        Accent = Color3.fromRGB(0, 170, 255),
        Background = Color3.fromRGB(15, 15, 15),
        SectionBackground = Color3.fromRGB(25, 25, 25),
        Hover = Color3.fromRGB(35, 35, 35),
        Outline = Color3.fromRGB(40, 40, 40),
        Text = Color3.fromRGB(255, 255, 255),
        SubText = Color3.fromRGB(170, 170, 170)
    },
    Ocean = {
        Accent = Color3.fromRGB(0, 214, 255),
        Background = Color3.fromRGB(5, 16, 24),
        SectionBackground = Color3.fromRGB(13, 32, 48),
        Hover = Color3.fromRGB(20, 40, 60),
        Outline = Color3.fromRGB(0, 170, 200),
        Text = Color3.fromRGB(215, 242, 255),
        SubText = Color3.fromRGB(140, 185, 210)
    },
    Midnight = {
        Accent = Color3.fromRGB(170, 120, 255),
        Background = Color3.fromRGB(8, 8, 16),
        SectionBackground = Color3.fromRGB(18, 16, 28),
        Hover = Color3.fromRGB(28, 22, 45),
        Outline = Color3.fromRGB(90, 70, 140),
        Text = Color3.fromRGB(240, 230, 255),
        SubText = Color3.fromRGB(180, 170, 210)
    },
    Forest = {
        Accent = Color3.fromRGB(65, 220, 130),
        Background = Color3.fromRGB(10, 20, 12),
        SectionBackground = Color3.fromRGB(20, 35, 22),
        Hover = Color3.fromRGB(28, 46, 30),
        Outline = Color3.fromRGB(70, 120, 75),
        Text = Color3.fromRGB(230, 245, 230),
        SubText = Color3.fromRGB(170, 205, 170)
    },
    Crimson = {
        Accent = Color3.fromRGB(255, 70, 70),
        Background = Color3.fromRGB(28, 8, 8),
        SectionBackground = Color3.fromRGB(44, 14, 14),
        Hover = Color3.fromRGB(60, 20, 20),
        Outline = Color3.fromRGB(150, 50, 50),
        Text = Color3.fromRGB(255, 235, 235),
        SubText = Color3.fromRGB(210, 150, 150)
    },
    Neon = {
        Accent = Color3.fromRGB(255, 0, 255),
        Background = Color3.fromRGB(5, 5, 10),
        SectionBackground = Color3.fromRGB(15, 15, 30),
        Hover = Color3.fromRGB(35, 0, 45),
        Outline = Color3.fromRGB(255, 0, 200),
        Text = Color3.fromRGB(255, 240, 255),
        SubText = Color3.fromRGB(200, 160, 210)
    },
    Sunset = {
        Accent = Color3.fromRGB(255, 170, 70),
        Background = Color3.fromRGB(20, 10, 8),
        SectionBackground = Color3.fromRGB(40, 18, 12),
        Hover = Color3.fromRGB(60, 24, 16),
        Outline = Color3.fromRGB(255, 120, 80),
        Text = Color3.fromRGB(255, 235, 220),
        SubText = Color3.fromRGB(220, 180, 150)
    },
    Sakura = {
        Accent = Color3.fromRGB(255, 120, 170),
        Background = Color3.fromRGB(16, 6, 12),
        SectionBackground = Color3.fromRGB(30, 12, 24),
        Hover = Color3.fromRGB(40, 16, 30),
        Outline = Color3.fromRGB(255, 150, 200),
        Text = Color3.fromRGB(255, 240, 245),
        SubText = Color3.fromRGB(220, 170, 190)
    },
    Royal = {
        Accent = Color3.fromRGB(110, 160, 255),
        Background = Color3.fromRGB(10, 12, 20),
        SectionBackground = Color3.fromRGB(18, 22, 34),
        Hover = Color3.fromRGB(24, 30, 45),
        Outline = Color3.fromRGB(60, 90, 150),
        Text = Color3.fromRGB(235, 240, 255),
        SubText = Color3.fromRGB(170, 190, 230)
    }
}

function ThemeManager:ApplyPreset(name)
    if self.Presets[name] then
        self:SetTheme(self.Presets[name])
    end
end

function ThemeManager:StartRainbow()
    local RunService = game:GetService("RunService")
    local hue = 0
    RunService.Heartbeat:Connect(function(dt)
        hue = hue + (dt * 0.1)
        if hue > 1 then hue = 0 end
        self:SetTheme({ Accent = Color3.fromHSV(hue, 0.8, 1) }) -- V8: Use SetTheme to trigger update
    end)
end

function ThemeManager:SetTheme(newTheme)
    local changed = false
    for key, value in pairs(newTheme) do
        if self.Theme[key] ~= value then
            self.Theme[key] = value
            changed = true
        end
    end
    if changed then
        self.ThemeUpdate:Fire()
    end
end

function ThemeManager:GetColor(colorName)
    return self.Theme[colorName] or Color3.new(1, 1, 1)
end


        return ThemeManager
    end
}

modules["ActionBinder"] = {
    fn = function()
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
    end
}

modules["SaveManager"] = {
    fn = function()
        local SaveManager = {}
local HttpService = game:GetService("HttpService")

local function encodeValue(value)
    local valueType = typeof(value)
    if valueType == "UDim2" then
        return {
            __type = "UDim2",
            X = {Scale = value.X.Scale, Offset = value.X.Offset},
            Y = {Scale = value.Y.Scale, Offset = value.Y.Offset}
        }
    elseif valueType == "Color3" then
        return {
            __type = "Color3",
            R = value.R,
            G = value.G,
            B = value.B
        }
    elseif valueType == "EnumItem" then
        local enumType = tostring(value.EnumType):gsub("Enum%.", "")
        return {
            __type = "EnumItem",
            EnumType = enumType,
            Name = value.Name
        }
    elseif valueType == "table" then
        local encoded = {}
        for key, item in pairs(value) do
            encoded[key] = encodeValue(item)
        end
        return encoded
    end
    return value
end

local function decodeValue(value)
    if typeof(value) ~= "table" then
        return value
    end
    
    if value.__type == "UDim2" then
        local X = value.X or {}
        local Y = value.Y or {}
        return UDim2.new(X.Scale or 0, X.Offset or 0, Y.Scale or 0, Y.Offset or 0)
    elseif value.__type == "Color3" then
        return Color3.new(value.R or 0, value.G or 0, value.B or 0)
    elseif value.__type == "EnumItem" then
        local enumType = value.EnumType
        local enumName = value.Name
        if enumType and enumName and Enum[enumType] and Enum[enumType][enumName] then
            return Enum[enumType][enumName]
        end
        return enumName
    end
    
    local decoded = {}
    for key, item in pairs(value) do
        decoded[key] = decodeValue(item)
    end
    return decoded
end

function SaveManager:_ensureFolder()
    if not self.Folder or self.Folder == "" then
        return
    end
    if type(makefolder) ~= "function" then
        return
    end
    pcall(function()
        if type(isfolder) == "function" then
            local ok, exists = pcall(isfolder, self.Folder)
            if ok and exists then
                return
            end
        end
        makefolder(self.Folder)
    end)
end

function SaveManager:_resolvePath(fileName)
    if self.Folder and self.Folder ~= "" then
        self:_ensureFolder()
        return self.Folder .. "/" .. fileName
    end
    return fileName
end

function SaveManager:_exists(path)
    if type(isfile) == "function" then
        local ok, exists = pcall(isfile, path)
        if ok then
            return exists
        end
    end
    if type(readfile) == "function" then
        local ok = pcall(readfile, path)
        return ok
    end
    return false
end

function SaveManager:_writeJson(filename, data)
    if type(writefile) ~= "function" then
        return false, "writefile is not available."
    end
    local ok, json = pcall(HttpService.JSONEncode, HttpService, encodeValue(data or {}))
    if not ok then
        return false, json
    end
    local path = self:_resolvePath(filename)
    local success, err = pcall(writefile, path, json)
    return success, err
end

function SaveManager:_readJson(filename)
    if type(readfile) ~= "function" then
        return nil, "readfile is not available."
    end
    local path = self:_resolvePath(filename)
    if not self:_exists(path) then
        return nil, "file does not exist"
    end
    local ok, contents = pcall(readfile, path)
    if not ok then
        return nil, contents
    end
    local success, data = pcall(HttpService.JSONDecode, HttpService, contents)
    if not success then
        return nil, data
    end
    return decodeValue(data), nil
end

function SaveManager:HasFileIO()
    return type(writefile) == "function" and type(readfile) == "function"
end

function SaveManager:Init(folder)
    if folder then
        self.Folder = tostring(folder)
    end
    self:_ensureFolder()
end

function SaveManager:Save(name, data)
    local fileName = string.format("%s.json", name or "Config")
    return self:_writeJson(fileName, data)
end

function SaveManager:Load(name)
    local fileName = string.format("%s.json", name or "Config")
    return self:_readJson(fileName)
end

function SaveManager:SaveLayout(name, positions)
    local fileName = string.format("%s_Layout.json", name or "Layout")
    return self:_writeJson(fileName, positions)
end

function SaveManager:LoadLayout(name)
    local fileName = string.format("%s_Layout.json", name or "Layout")
    return self:_readJson(fileName)
end


        return SaveManager
    end
}

modules["ColorPicker"] = {
    fn = function()
        local ColorPicker = {}
local UserInputService = game:GetService("UserInputService")
local Utility = LoadModule("Utility")
local ThemeManager = LoadModule("ThemeManager")

function ColorPicker.new(options, section)
    options = options or {}
    local text = options.Text or "ColorPicker"
    local default = options.Default or Color3.fromRGB(255, 0, 0)
    local callback = options.Callback or function() end
    
    local color = default
    local hue, sat, val = Color3.toHSV(color)
    local isOpen = false
    
    local frame = Instance.new("Frame")
    frame.Name = "ColorPicker"
    frame.Size = UDim2.new(1, 0, 0, 30)
    frame.BackgroundTransparency = 1
    frame.Parent = section.Container
    
    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, -50, 1, 0)
    label.Position = UDim2.new(0, 10, 0, 0)
    label.BackgroundTransparency = 1
    label.Text = text
    label.Font = ThemeManager.Theme.Font
    label.TextSize = 14
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Parent = frame
    Utility:ThemeBind(label, "TextColor3", "Text")
    
    local display = Instance.new("TextButton")
    display.Size = UDim2.new(0, 30, 0, 15)
    display.Position = UDim2.new(1, -40, 0.5, -7.5)
    display.BackgroundColor3 = color
    display.Text = ""
    display.AutoButtonColor = false
    display.Parent = frame
    
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 4)
    corner.Parent = display
    
    local stroke = Instance.new("UIStroke")
    stroke.Thickness = 1
    stroke.Parent = display
    Utility:ThemeBind(stroke, "Color", "Outline")
    
    -- Picker Container
    local pickerFrame = Instance.new("Frame")
    pickerFrame.Name = "PickerContainer"
    pickerFrame.Size = UDim2.new(1, -20, 0, 150)
    pickerFrame.Position = UDim2.new(0, 10, 0, 30)
    pickerFrame.BackgroundColor3 = ThemeManager.Theme.SectionBackground
    pickerFrame.Visible = false
    pickerFrame.Parent = frame
    Utility:ThemeBind(pickerFrame, "BackgroundColor3", "SectionBackground")
    
    local pickerCorner = Instance.new("UICorner")
    pickerCorner.CornerRadius = UDim.new(0, 4)
    pickerCorner.Parent = pickerFrame
    
    -- SV Box (Saturation / Value)
    local svBox = Instance.new("TextButton")
    svBox.Name = "SVBox"
    svBox.Size = UDim2.new(1, -30, 1, -10)
    svBox.Position = UDim2.new(0, 5, 0, 5)
    svBox.BackgroundColor3 = Color3.new(1,1,1)
    svBox.Text = ""
    svBox.AutoButtonColor = false
    svBox.Parent = pickerFrame
    
    local svCorner = Instance.new("UICorner")
    svCorner.CornerRadius = UDim.new(0, 4)
    svCorner.Parent = svBox
    
    local satGradient = Instance.new("UIGradient")
    satGradient.Color = ColorSequence.new(Color3.new(1,1,1), Color3.fromHSV(hue, 1, 1))
    satGradient.Parent = svBox
    
    local valFrame = Instance.new("Frame")
    valFrame.Size = UDim2.new(1,0,1,0)
    valFrame.BackgroundColor3 = Color3.new(0,0,0)
    valFrame.ZIndex = 2
    valFrame.Parent = svBox
    
    local valCorner = Instance.new("UICorner")
    valCorner.CornerRadius = UDim.new(0, 4)
    valCorner.Parent = valFrame
    
    local valGradient = Instance.new("UIGradient")
    valGradient.Rotation = 90
    valGradient.Color = ColorSequence.new(Color3.new(0,0,0), Color3.new(0,0,0))
    valGradient.Transparency = NumberSequence.new({
        NumberSequenceKeypoint.new(0, 1),
        NumberSequenceKeypoint.new(1, 0)
    })
    valGradient.Parent = valFrame
    
    local svCursor = Instance.new("Frame")
    svCursor.Size = UDim2.new(0, 4, 0, 4)
    svCursor.AnchorPoint = Vector2.new(0.5, 0.5)
    svCursor.BackgroundColor3 = Color3.new(1,1,1)
    svCursor.BorderColor3 = Color3.new(0,0,0)
    svCursor.ZIndex = 3
    svCursor.Parent = svBox
    
    -- Hue Slider
    local hueFrame = Instance.new("TextButton")
    hueFrame.Size = UDim2.new(0, 20, 1, -10)
    hueFrame.Position = UDim2.new(1, -25, 0, 5)
    hueFrame.BackgroundColor3 = Color3.new(1,1,1)
    hueFrame.Text = ""
    hueFrame.AutoButtonColor = false
    hueFrame.Parent = pickerFrame
    
    local hueCorner = Instance.new("UICorner")
    hueCorner.CornerRadius = UDim.new(0, 4)
    hueCorner.Parent = hueFrame
    
    local hueGradient = Instance.new("UIGradient")
    hueGradient.Rotation = 90
    hueGradient.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromHSV(1,1,1)),
        ColorSequenceKeypoint.new(0.17, Color3.fromHSV(0.83,1,1)),
        ColorSequenceKeypoint.new(0.33, Color3.fromHSV(0.66,1,1)),
        ColorSequenceKeypoint.new(0.5, Color3.fromHSV(0.5,1,1)),
        ColorSequenceKeypoint.new(0.67, Color3.fromHSV(0.33,1,1)),
        ColorSequenceKeypoint.new(0.83, Color3.fromHSV(0.17,1,1)),
        ColorSequenceKeypoint.new(1, Color3.fromHSV(0,1,1))
    })
    hueGradient.Parent = hueFrame
    
    local hueCursor = Instance.new("Frame")
    hueCursor.Size = UDim2.new(1, 0, 0, 2)
    hueCursor.BackgroundColor3 = Color3.new(1,1,1)
    hueCursor.BorderColor3 = Color3.new(0,0,0)
    hueCursor.Parent = hueFrame
    
    local function updateColor()
        color = Color3.fromHSV(hue, sat, val)
        display.BackgroundColor3 = color
        svBox.BackgroundColor3 = Color3.new(1,1,1)
        satGradient.Color = ColorSequence.new(Color3.new(1,1,1), Color3.fromHSV(hue, 1, 1))
        
        svCursor.Position = UDim2.new(sat, 0, 1-val, 0)
        hueCursor.Position = UDim2.new(0, 0, 1-hue, 0)
        
        callback(color)
    end
    
    -- Input Handling
    local draggingSV = false
    local draggingHue = false
    
    svBox.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            draggingSV = true
        end
    end)
    
    hueFrame.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            draggingHue = true
        end
    end)
    
    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            draggingSV = false
            draggingHue = false
        end
    end)
    
    UserInputService.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement then
            if draggingSV then
                local mousePos = UserInputService:GetMouseLocation()
                local relX = math.clamp((mousePos.X - svBox.AbsolutePosition.X) / svBox.AbsoluteSize.X, 0, 1)
                local relY = math.clamp((mousePos.Y - svBox.AbsolutePosition.Y - 36) / svBox.AbsoluteSize.Y, 0, 1) 
                
                sat = relX
                val = 1 - relY
                updateColor()
            end
            if draggingHue then
                local mousePos = UserInputService:GetMouseLocation()
                local relY = math.clamp((mousePos.Y - hueFrame.AbsolutePosition.Y - 36) / hueFrame.AbsoluteSize.Y, 0, 1)
                hue = 1 - relY
                updateColor()
            end
        end
    end)
    
    display.MouseButton1Click:Connect(function()
        isOpen = not isOpen
        pickerFrame.Visible = isOpen
        frame.Size = isOpen and UDim2.new(1, 0, 0, 185) or UDim2.new(1, 0, 0, 30)
    end)
    
    updateColor()
    
    return {
        Frame = frame,
        SetValue = function(_, newColor)
            color = newColor
            hue, sat, val = Color3.toHSV(color)
            updateColor()
        end
    }
end


        return ColorPicker
    end
}

modules["KeybindList"] = {
    fn = function()
        local KeybindList = {}
local UserInputService = game:GetService("UserInputService")
local ThemeManager = LoadModule("ThemeManager")
local Utility = LoadModule("Utility")
local SaveManager = LoadModule("SaveManager")

local listFrame = nil
local container = nil

local function toUDim2(value)
    if typeof(value) == "UDim2" then
        return value
    end
    if typeof(value) == "table" and value.X and value.Y then
        return UDim2.new(
            value.X.Scale or 0,
            value.X.Offset or 0,
            value.Y.Scale or 0,
            value.Y.Offset or 0
        )
    end
    return nil
end

function KeybindList:Init(gui)
    listFrame = Instance.new("Frame")
    listFrame.Name = "KeybindList"
    listFrame.Size = UDim2.new(0, 180, 0, 30) -- Auto resizing
    listFrame.Position = UDim2.new(0, 10, 0.5, -100)
    listFrame.BackgroundColor3 = ThemeManager.Theme.Background
    listFrame.BorderSizePixel = 0
    listFrame.Parent = gui
    
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 6)
    corner.Parent = listFrame
    
    local stroke = Instance.new("UIStroke")
    stroke.Color = ThemeManager.Theme.Outline
    stroke.Thickness = 1
    stroke.Parent = listFrame
    
    local title = Instance.new("TextLabel")
    title.Size = UDim2.new(1, 0, 0, 25)
    title.BackgroundTransparency = 1
    title.Text = "Keybinds"
    title.TextColor3 = ThemeManager.Theme.Accent
    title.Font = ThemeManager.Theme.FontBold
    title.TextSize = 14
    title.Parent = listFrame
    
    local dragInfo = Instance.new("Frame")
    dragInfo.Size = UDim2.new(1,0,0,25)
    dragInfo.BackgroundTransparency = 1
    dragInfo.Parent = listFrame
    Utility:EnableDragging(listFrame, dragInfo)
    Utility:AddShadow(listFrame, 20)
    
    container = Instance.new("Frame")
    container.Size = UDim2.new(1, 0, 0, 0)
    container.Position = UDim2.new(0, 0, 0, 25)
    container.BackgroundTransparency = 1
    container.Parent = listFrame
    
    local layout = Instance.new("UIListLayout")
    layout.SortOrder = Enum.SortOrder.LayoutOrder
    layout.Parent = container
    
    -- Hide if empty logic
    layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
        local height = layout.AbsoluteContentSize.Y
        if height == 0 then
            listFrame.Visible = false
        else
            listFrame.Visible = true
            listFrame.Size = UDim2.new(0, 180, 0, height + 30)
        end
    end)
    
    -- Restore Position
    local layoutData = SaveManager:LoadLayout("PremiumHub")
    if layoutData and layoutData.KeybindList then
        local pos = toUDim2(layoutData.KeybindList)
        if pos then
            listFrame.Position = pos
        end
    end
end

function KeybindList:Add(name, state)
    if not container then return end
    
    local entry = Instance.new("Frame")
    entry.Name = name
    entry.Size = UDim2.new(1, 0, 0, 20)
    entry.BackgroundTransparency = 1
    entry.Parent = container
    
    local nameLabel = Instance.new("TextLabel")
    nameLabel.Size = UDim2.new(0.7, -5, 1, 0)
    nameLabel.Position = UDim2.new(0, 5, 0, 0)
    nameLabel.BackgroundTransparency = 1
    nameLabel.Text = name
    nameLabel.TextColor3 = ThemeManager.Theme.Text
    nameLabel.Font = ThemeManager.Theme.Font
    nameLabel.TextSize = 12
    nameLabel.TextXAlignment = Enum.TextXAlignment.Left
    nameLabel.Parent = entry
    
    local stateLabel = Instance.new("TextLabel")
    stateLabel.Size = UDim2.new(0.3, -5, 1, 0)
    stateLabel.Position = UDim2.new(0.7, 0, 0, 0)
    stateLabel.BackgroundTransparency = 1
    stateLabel.Text = "[Active]"
    stateLabel.TextColor3 = ThemeManager.Theme.SubText
    stateLabel.Font = ThemeManager.Theme.Font
    stateLabel.TextSize = 12
    stateLabel.TextXAlignment = Enum.TextXAlignment.Right
    stateLabel.Parent = entry
    
    return {
        SetVisible = function(self, val)
            entry.Visible = val
            if val then
                entry.Parent = container -- Force re-sort
            end
        end,
        UpdateState = function(self, txt)
            stateLabel.Text = txt
        end
    }
end

function KeybindList:GetPosition()
    if listFrame then return listFrame.Position end
    return nil
end

function KeybindList:SetPosition(pos)
    if listFrame and typeof(pos) == "UDim2" then
        listFrame.Position = pos
    end
end


        return KeybindList
    end
}

modules["Particles"] = {
    fn = function()
        local Particles = {}
local RunService = game:GetService("RunService")
local ThemeManager = LoadModule("ThemeManager")

function Particles:Create(parent)
    local container = Instance.new("Frame")
    container.Name = "ParticlesContainer"
    container.Size = UDim2.new(1, 0, 1, 0)
    container.BackgroundTransparency = 1
    container.ZIndex = 1
    container.ClipsDescendants = true
    container.Parent = parent
    
    local particles = {}
    local lastSpawn = 0
    local spawnRate = 0.5 -- Seconds between spawns
    
    -- Create a single particle
    local function spawnParticle()
        local size = math.random(2, 5)
        local p = Instance.new("Frame")
        p.Name = "Particle"
        p.Size = UDim2.new(0, size, 0, size)
        p.Position = UDim2.new(math.random(), 0, 1, 10) -- Start below
        p.BackgroundColor3 = ThemeManager.Theme.Accent
        p.BackgroundTransparency = 0.6
        p.BorderSizePixel = 0
        p.ZIndex = 1
        p.Parent = container
        
        local corner = Instance.new("UICorner")
        corner.CornerRadius = UDim.new(1, 0)
        corner.Parent = p
        
        local speed = math.random(20, 50) -- Pixels per second
        local sway = math.random(-10, 10) -- Horizontal sway
        
        table.insert(particles, {
            Instance = p,
            Speed = speed,
            Sway = sway,
            X = p.Position.X.Scale,
            Y = 1.1
        })
    end
    
    -- Update Loop
    RunService.Heartbeat:Connect(function(dt)
        -- Spawning
        lastSpawn = lastSpawn + dt
        if lastSpawn > spawnRate then
            if #particles < 30 then -- Limit count
                spawnParticle()
            end
            lastSpawn = 0
        end
        
        -- Movement
        for i = #particles, 1, -1 do
            local particle = particles[i]
            
            particle.Y = particle.Y - (particle.Speed * dt / parent.AbsoluteSize.Y)
            
            -- Simple Sway
            local time = tick()
            local xOffset = math.sin(time * 2 + particle.Speed) * (particle.Sway / parent.AbsoluteSize.X)
            
            particle.Instance.Position = UDim2.new(particle.X + xOffset, 0, particle.Y, 0)
            
            -- Dynamic Color Update (in case of Rainbow Mode)
            particle.Instance.BackgroundColor3 = ThemeManager.Theme.Accent
            
            if particle.Y < -0.1 then
                particle.Instance:Destroy()
                table.remove(particles, i)
            end
        end
    end)
end


        return Particles
    end
}

modules["Watermark"] = {
    fn = function()
        local Watermark = {}
local Stats = game:GetService("Stats")
local RunService = game:GetService("RunService")
local ThemeManager = LoadModule("ThemeManager")
local Utility = LoadModule("Utility")
local SaveManager = LoadModule("SaveManager")

local watermarkFrame = nil

local function toUDim2(value)
    if typeof(value) == "UDim2" then
        return value
    end
    if typeof(value) == "table" and value.X and value.Y then
        return UDim2.new(
            value.X.Scale or 0,
            value.X.Offset or 0,
            value.Y.Scale or 0,
            value.Y.Offset or 0
        )
    end
    return nil
end

function Watermark:Init(gui)
    watermarkFrame = Instance.new("Frame")
    watermarkFrame.Name = "Watermark"
    watermarkFrame.Size = UDim2.new(0, 200, 0, 30)
    watermarkFrame.Position = UDim2.new(1, -210, 0, 10)
    watermarkFrame.BackgroundColor3 = ThemeManager.Theme.Background
    watermarkFrame.BorderSizePixel = 0
    watermarkFrame.Parent = gui
    
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 6)
    corner.Parent = watermarkFrame
    
    local stroke = Instance.new("UIStroke")
    stroke.Color = ThemeManager.Theme.Outline
    stroke.Thickness = 1
    stroke.Parent = watermarkFrame
    
    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, 0, 1, 0)
    label.BackgroundTransparency = 1
    label.TextColor3 = ThemeManager.Theme.Text
    label.Font = ThemeManager.Theme.FontBold
    label.TextSize = 14
    label.Parent = watermarkFrame
    
    -- Add gradient to stroke
    local gradient = Instance.new("UIGradient")
    gradient.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, ThemeManager.Theme.Accent),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(150, 150, 150))
    })
    gradient.Rotation = 45
    gradient.Parent = stroke
    
    Utility:AddShadow(watermarkFrame, 20)
    
    -- Draggable
    local dragInfo = Instance.new("Frame")
    dragInfo.Size = UDim2.new(1,0,1,0)
    dragInfo.BackgroundTransparency = 1
    dragInfo.Parent = watermarkFrame
    Utility:EnableDragging(watermarkFrame, dragInfo)
    
    -- Restore Position
    local layout = SaveManager:LoadLayout("PremiumHub")
    if layout and layout.Watermark then
        local pos = toUDim2(layout.Watermark)
        if pos then
            watermarkFrame.Position = pos
        end
    end
    
    -- Update Stats
    RunService.Heartbeat:Connect(function()
        local fps = math.floor(1 / RunService.Heartbeat:Wait())
        local ping = 0
        pcall(function()
             ping = math.floor(Stats.Network.ServerStatsItem["Data Ping"]:GetValue())
        end)
        label.Text = string.format("FPS: %d  |  Ping: %d ms", fps, ping)
    end)
end

function Watermark:GetPosition()
    if watermarkFrame then return watermarkFrame.Position end
    return nil
end

function Watermark:SetPosition(pos)
    if watermarkFrame and typeof(pos) == "UDim2" then
        watermarkFrame.Position = pos
    end
end


        return Watermark
    end
}

modules["Dropdown"] = {
    fn = function()
        local Dropdown = {}
local Utility = LoadModule("Utility")
local ThemeManager = LoadModule("ThemeManager")

function Dropdown.new(options, section)
    options = options or {}
    local text = options.Text or "Dropdown"
    local items = options.Options or {}
    local default = options.Default or items[1]
    local callback = options.Callback or function() end
    
    local isOpen = false
    local current = default
    
    local frame = Instance.new("Frame")
    frame.Name = "Dropdown"
    frame.Size = UDim2.new(1, 0, 0, 45) -- Collapsed height
    frame.BackgroundTransparency = 1
    frame.Parent = section.Container
    
    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, 0, 0, 20)
    label.Position = UDim2.new(0, 10, 0, 0)
    label.BackgroundTransparency = 1
    label.Text = text
    label.Font = ThemeManager.Theme.Font
    label.TextSize = 14
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Parent = frame
    Utility:ThemeBind(label, "TextColor3", "Text")
    
    local mainButton = Instance.new("TextButton")
    mainButton.Name = "MainButton"
    mainButton.Size = UDim2.new(1, -20, 0, 25)
    mainButton.Position = UDim2.new(0, 10, 0, 20)
    mainButton.BackgroundColor3 = ThemeManager.Theme.Background
    mainButton.Text = ""
    mainButton.AutoButtonColor = false
    mainButton.Parent = frame
    Utility:ThemeBind(mainButton, "BackgroundColor3", "Background")
    
    local mainCorner = Instance.new("UICorner")
    mainCorner.CornerRadius = UDim.new(0, 4)
    mainCorner.Parent = mainButton
    
    local mainStroke = Instance.new("UIStroke")
    mainStroke.Color = ThemeManager.Theme.Outline
    mainStroke.Thickness = 1
    mainStroke.Parent = mainButton
    Utility:ThemeBind(mainStroke, "Color", "Outline")
    
    local selectedLabel = Instance.new("TextLabel")
    selectedLabel.Size = UDim2.new(1, -25, 1, 0)
    selectedLabel.Position = UDim2.new(0, 5, 0, 0)
    selectedLabel.BackgroundTransparency = 1
    selectedLabel.Text = tostring(current)
    selectedLabel.Font = ThemeManager.Theme.Font
    selectedLabel.TextSize = 14
    selectedLabel.TextXAlignment = Enum.TextXAlignment.Left
    selectedLabel.Parent = mainButton
    Utility:ThemeBind(selectedLabel, "TextColor3", "Text")
    
    local arrow = Instance.new("ImageLabel")
    arrow.Size = UDim2.new(0, 20, 0, 20)
    arrow.Position = UDim2.new(1, -20, 0, 2.5)
    arrow.BackgroundTransparency = 1
    arrow.Image = "rbxassetid://6031091004" -- Chevron Down
    arrow.Parent = mainButton
    Utility:ThemeBind(arrow, "ImageColor3", "SubText")
    
    -- List Container
    local listFrame = Instance.new("Frame")
    listFrame.Name = "List"
    listFrame.Size = UDim2.new(1, -20, 0, 0)
    listFrame.Position = UDim2.new(0, 10, 0, 50)
    listFrame.BackgroundColor3 = ThemeManager.Theme.SectionBackground
    listFrame.BorderSizePixel = 0
    listFrame.ClipsDescendants = true
    listFrame.Visible = false
    listFrame.Parent = frame
    Utility:ThemeBind(listFrame, "BackgroundColor3", "SectionBackground")
    
    local listCorner = Instance.new("UICorner")
    listCorner.CornerRadius = UDim.new(0, 4)
    listCorner.Parent = listFrame
    
    local listLayout = Instance.new("UIListLayout")
    listLayout.SortOrder = Enum.SortOrder.LayoutOrder
    listLayout.Padding = UDim.new(0, 2)
    listLayout.Parent = listFrame
    
    local function updateList()
        -- Clear existing
        for _, child in pairs(listFrame:GetChildren()) do
            if child:IsA("TextButton") then child:Destroy() end
        end
        
        local count = 0
        for _, item in pairs(items) do
            count = count + 1
            local btn = Instance.new("TextButton")
            btn.Size = UDim2.new(1, 0, 0, 25)
            btn.BackgroundTransparency = 1
            btn.Text = "  " .. tostring(item)
            btn.Font = ThemeManager.Theme.Font
            btn.TextSize = 14
            btn.TextXAlignment = Enum.TextXAlignment.Left
            btn.Parent = listFrame
            
            if item == current then
                btn.TextColor3 = ThemeManager.Theme.Accent
            else
                btn.TextColor3 = ThemeManager.Theme.SubText
            end
            
            -- Dynamic list item coloring is hard with ThemeBind because they depend on state
            -- But we can try listening to ThemeUpdate here locally
            ThemeManager.ThemeUpdate.Event:Connect(function()
                if item == current then
                    btn.TextColor3 = ThemeManager.Theme.Accent
                else
                    btn.TextColor3 = ThemeManager.Theme.SubText
                end
            end)
            
            btn.MouseButton1Click:Connect(function()
                current = item
                selectedLabel.Text = tostring(current)
                isOpen = false
                -- Close animation logic would be here
                listFrame.Visible = false
                frame.Size = UDim2.new(1, 0, 0, 45)
                Utility:Tween(arrow, TweenInfo.new(0.2), {Rotation = 0})
                updateList() -- Re-render to update colors
                callback(current)
            end)
        end
        
        -- Calculate size
        local listHeight = math.min(count * 27, 150) -- Cap height
        return listHeight
    end
    
    mainButton.MouseButton1Click:Connect(function()
        isOpen = not isOpen
        
        if isOpen then
            local height = updateList()
            listFrame.Visible = true
            frame.Size = UDim2.new(1, 0, 0, 45 + height + 5)
            listFrame.Size = UDim2.new(1, -20, 0, height)
            Utility:Tween(arrow, TweenInfo.new(0.2), {Rotation = 180})
        else
            listFrame.Visible = false
            frame.Size = UDim2.new(1, 0, 0, 45)
            Utility:Tween(arrow, TweenInfo.new(0.2), {Rotation = 0})
        end
    end)
    
    return {
        Frame = frame,
        SetValue = function(_, newVal)
            current = newVal
            selectedLabel.Text = tostring(current)
            callback(current)
        end
    }
end


        return Dropdown
    end
}

modules["Tooltips"] = {
    fn = function()
        local Tooltips = {}
local UserInputService = game:GetService("UserInputService")
local Utility = LoadModule("Utility")
local ThemeManager = LoadModule("ThemeManager")

local tooltipFrame = nil

function Tooltips:Init(gui)
    tooltipFrame = Instance.new("Frame")
    tooltipFrame.Name = "Tooltip"
    tooltipFrame.Size = UDim2.new(0, 100, 0, 25)
    tooltipFrame.BackgroundColor3 = ThemeManager.Theme.Background
    tooltipFrame.BorderSizePixel = 0
    tooltipFrame.Visible = false
    tooltipFrame.ZIndex = 100
    tooltipFrame.Parent = gui
    
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 4)
    corner.Parent = tooltipFrame
    
    local stroke = Instance.new("UIStroke")
    stroke.Color = ThemeManager.Theme.Outline
    stroke.Thickness = 1
    stroke.Parent = tooltipFrame
    
    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, -10, 1, 0)
    label.Position = UDim2.new(0, 5, 0, 0)
    label.BackgroundTransparency = 1
    label.TextColor3 = ThemeManager.Theme.Text
    label.Font = ThemeManager.Theme.Font
    label.TextSize = 12
    label.Parent = tooltipFrame
    
    local function update()
        if tooltipFrame.Visible then
            local mouse = UserInputService:GetMouseLocation()
            tooltipFrame.Position = UDim2.new(0, mouse.X + 15, 0, mouse.Y + 15)
        end
    end
    
    UserInputService.InputChanged:Connect(update)
end

function Tooltips:Add(instance, text)
    instance.MouseEnter:Connect(function()
        if not tooltipFrame then return end
        local label = tooltipFrame:FindFirstChild("TextLabel")
        label.Text = text
        local size = game:GetService("TextService"):GetTextSize(text, 12, ThemeManager.Theme.Font, Vector2.new(200, 100))
        tooltipFrame.Size = UDim2.new(0, size.X + 10, 0, size.Y + 6)
        tooltipFrame.Visible = true
    end)
    
    instance.MouseLeave:Connect(function()
        if tooltipFrame then
            tooltipFrame.Visible = false
        end
    end)
end


        return Tooltips
    end
}

modules["Utility"] = {
    fn = function()
        local Utility = {}
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local ThemeManager = LoadModule("ThemeManager")

--// Tweening Wrapper
function Utility:Tween(instance, tweenInfo, goals)
    local speed = ThemeManager.AnimationSpeed or 0.4
    if typeof(tweenInfo) ~= "TweenInfo" then
        tweenInfo = TweenInfo.new(speed, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
    end
    local tween = TweenService:Create(instance, tweenInfo, goals)
    tween:Play()
    return tween
end

--// V8: Theme Binding Helper
function Utility:ThemeBind(instance, property, colorName)
    -- Initial Set
    instance[property] = ThemeManager:GetColor(colorName)
    
    -- Listen for changes
    ThemeManager.ThemeUpdate.Event:Connect(function()
        -- For smooth transition on theme change
        Utility:Tween(instance, TweenInfo.new(0.5), { [property] = ThemeManager:GetColor(colorName) })
    end)
end

--// Safe Connection
function Utility:Connect(signal, callback)
    return signal:Connect(callback)
end

--// Ripple Effect
function Utility:CreateRipple(instance)
    spawn(function()
        local ripple = Instance.new("Frame")
        ripple.Name = "Ripple"
        ripple.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
        ripple.BackgroundTransparency = 0.9
        ripple.BorderSizePixel = 0
        ripple.AnchorPoint = Vector2.new(0.5, 0.5)
        ripple.Position = UDim2.new(0.5, 0, 0.5, 0)
        ripple.Size = UDim2.new(0, 0, 0, 0)
        
        local corner = Instance.new("UICorner")
        corner.CornerRadius = UDim.new(1, 0)
        corner.Parent = ripple
        
        ripple.Parent = instance
        
        local targetSize = math.max(instance.AbsoluteSize.X, instance.AbsoluteSize.Y) * 1.5
        local speed = ThemeManager.AnimationSpeed or 0.4
        
        Utility:Tween(ripple, TweenInfo.new(speed, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
            Size = UDim2.new(0, targetSize, 0, targetSize),
            BackgroundTransparency = 1
        })
        
        wait(speed)
        ripple:Destroy()
    end)
end

--// Dragging Logic
function Utility:EnableDragging(frame, dragBar)
    local dragging, dragInput, dragStart, startPos
    
    local function update(input)
        local delta = input.Position - dragStart
        local targetPos = UDim2.new(
            startPos.X.Scale, 
            startPos.X.Offset + delta.X, 
            startPos.Y.Scale, 
            startPos.Y.Offset + delta.Y
        )
        frame.Position = targetPos
    end
    
    dragBar.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPos = frame.Position
            
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then
                    dragging = false
                end
            end)
        end
    end)
    
    dragBar.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
            dragInput = input
        end
    end)
    
    UserInputService.InputChanged:Connect(function(input)
        if input == dragInput and dragging then
            update(input)
        end
    end)
end

--// New V2 Helpers
function Utility:AddShadow(frame, size)
    local shadow = Instance.new("ImageLabel")
    shadow.Name = "Shadow"
    shadow.AnchorPoint = Vector2.new(0.5, 0.5)
    shadow.Position = UDim2.new(0.5, 0, 0.5, 0)
    shadow.Size = UDim2.new(1, size or 20, 1, size or 20)
    shadow.BackgroundTransparency = 1
    shadow.Image = "rbxassetid://6015897843"
    shadow.ImageColor3 = Color3.fromRGB(0, 0, 0)
    shadow.ImageTransparency = 0.4
    shadow.SliceCenter = Rect.new(49, 49, 450, 450)
    shadow.ScaleType = Enum.ScaleType.Slice
    shadow.SliceScale = 1
    shadow.ZIndex = frame.ZIndex - 1
    shadow.Parent = frame
    return shadow
end


        return Utility
    end
}

modules["Acrylic"] = {
    fn = function()
        local Acrylic = {}
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")
local Workspace = game:GetService("Workspace")

-- Constants
local CAMERA_FOV = 70
local PART_SIZE = 0.01

function Acrylic:Enable()
    -- Check if already enabled or if Graphic Quality is too low
    -- For this implementation, we'll assume high enough quality or fallback
end

function Acrylic:CreateAcrylic()
    local Effect = {}
    
    function Effect:Enable(frame, transparency)
        if not frame then return end
        transparency = transparency or 0.98
        
        -- Create the core acrylic container
        local acrylicFrame = Instance.new("ImageLabel")
        acrylicFrame.Name = "AcrylicFrame"
        acrylicFrame.BackgroundTransparency = 1
        acrylicFrame.Size = UDim2.new(1, 0, 1, 0)
        acrylicFrame.Image = "rbxassetid://0" -- Placeholder or noise texture
        acrylicFrame.ImageTransparency = 0.5
        acrylicFrame.Parent = frame
        
        -- NOTE: A true Glassmorphism effect in Roblox requires a complex ViewportFrame setup 
        -- that mirrors the workspace. For reliability and performance in a UI Library,
        -- we will use a high-quality semi-transparent backdrop with a global blur 
        -- trigger or simply a really nice dark frosted look.
        
        -- If we want "Real" blur behind just this frame, it's very expensive. 
        -- Instead, we'll simulate it with a dark overlay and rely on the global 
        -- lighting blur if the user enables it.
        
        acrylicFrame.BackgroundColor3 = Color3.fromRGB(10, 10, 10)
        acrylicFrame.BackgroundTransparency = 0.2
        
        -- Add a subtle noise overlay for texture
        local noise = Instance.new("ImageLabel")
        noise.Name = "Noise"
        noise.BackgroundTransparency = 1
        noise.Size = UDim2.new(1, 0, 1, 0)
        noise.Image = "rbxassetid://12975612867" -- Common noise texture
        noise.ImageTransparency = 0.95
        noise.ScaleType = Enum.ScaleType.Tile
        noise.TileSize = UDim2.new(0, 128, 0, 128)
        noise.Parent = acrylicFrame
        
        return acrylicFrame
    end
    
    return Effect
end


        return Acrylic
    end
}

modules["Library"] = {
    fn = function()
        local Library = {}
Library.Window = LoadModule("Window")
Library.Notifications = LoadModule("Notifications")
Library.SaveManager = LoadModule("SaveManager")
Library.ThemeManager = LoadModule("ThemeManager")
Library.Loader = LoadModule("Loader")
Library.Compatibility = LoadModule("Compatibility")
Library.Watermark = LoadModule("Watermark")
Library.KeybindList = LoadModule("KeybindList")
Library.ActionBinder = LoadModule("ActionBinder")


        return Library
    end
}

modules["Section"] = {
    fn = function()
        local Section = {}
local ThemeManager = LoadModule("ThemeManager")
local Utility = LoadModule("Utility")
local ActionBinder = LoadModule("ActionBinder")

local ELEMENT_BUILDERS = {}

local function copyOptions(def)
    local clone = {}
    for key, value in pairs(def) do
        if key ~= "Action" then
            clone[key] = value
        end
    end
    return clone
end

local function resolveCallback(def, resolver)
    if typeof(def.Callback) == "function" then
        return def.Callback
    end
    if resolver then
        local fn = resolver(def.Action or def.Callback, def)
        if typeof(fn) == "function" then
            return fn
        end
    end
    if def.Action then
        return ActionBinder:Resolve(def.Action)
    end
    return function() end
end

function Section.new(title, tab)
    local sectionFrame = Instance.new("Frame")
    sectionFrame.Name = title .. "Section"
    sectionFrame.Size = UDim2.new(1, 0, 0, 30)
    sectionFrame.BackgroundColor3 = ThemeManager.Theme.SectionBackground
    sectionFrame.BackgroundTransparency = 0.8
    sectionFrame.BorderSizePixel = 0
    sectionFrame.Parent = tab.Page
    Utility:ThemeBind(sectionFrame, "BackgroundColor3", "SectionBackground")
    
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 6)
    corner.Parent = sectionFrame
    
    local stroke = Instance.new("UIStroke")
    stroke.Color = ThemeManager.Theme.Outline
    stroke.Thickness = 1
    stroke.Transparency = 0.6
    stroke.Parent = sectionFrame
    Utility:ThemeBind(stroke, "Color", "Outline")
    
    local gradient = Instance.new("UIGradient")
    gradient.Rotation = 90
    gradient.Parent = sectionFrame
    
    local function updateGradient()
        local bg = ThemeManager.Theme.Background
        gradient.Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, bg:Lerp(ThemeManager.Theme.SectionBackground, 0.3)),
            ColorSequenceKeypoint.new(1, ThemeManager.Theme.SectionBackground)
        })
    end
    updateGradient()
    ThemeManager.ThemeUpdate.Event:Connect(updateGradient)
    
    Utility:AddShadow(sectionFrame, 12)
    
    local titleLabel = Instance.new("TextLabel")
    titleLabel.Name = "Title"
    titleLabel.Size = UDim2.new(1, -20, 0, 25)
    titleLabel.Position = UDim2.new(0, 10, 0, 2)
    titleLabel.BackgroundTransparency = 1
    titleLabel.Text = title
    titleLabel.TextColor3 = ThemeManager.Theme.Text
    titleLabel.Font = ThemeManager.Theme.FontBold
    titleLabel.TextSize = 12
    titleLabel.TextXAlignment = Enum.TextXAlignment.Left
    titleLabel.Parent = sectionFrame
    Utility:ThemeBind(titleLabel, "TextColor3", "Text")
    
    local container = Instance.new("Frame")
    container.Name = "Container"
    container.Size = UDim2.new(1, -10, 0, 0)
    container.Position = UDim2.new(0, 5, 0, 30)
    container.BackgroundTransparency = 1
    container.Parent = sectionFrame
    
    local layout = Instance.new("UIListLayout")
    layout.SortOrder = Enum.SortOrder.LayoutOrder
    layout.Padding = UDim.new(0, 5)
    layout.Parent = container
    
    layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
        container.Size = UDim2.new(1, -10, 0, layout.AbsoluteContentSize.Y)
        sectionFrame.Size = UDim2.new(1, 0, 0, layout.AbsoluteContentSize.Y + 40)
        tab.Page.CanvasSize = UDim2.new(0, 0, 0, tab.Page.UIListLayout.AbsoluteContentSize.Y + 20)
    end)
    
    local SectionObj = {
        Container = container
    }
    
    function SectionObj:AddButton(options)
        return LoadModule("Button").new(options, SectionObj)
    end
    
    function SectionObj:AddToggle(options)
        return LoadModule("Toggle").new(options, SectionObj)
    end

    function SectionObj:AddSlider(options)
        return LoadModule("Slider").new(options, SectionObj)
    end
    
    function SectionObj:AddDropdown(options)
        return LoadModule("Dropdown").new(options, SectionObj)
    end

    function SectionObj:AddColorPicker(options)
        return LoadModule("ColorPicker").new(options, SectionObj)
    end

    function SectionObj:AddKeybind(options)
        return LoadModule("Keybind").new(options, SectionObj)
    end
    
    function SectionObj:AddTextBox(options)
        return LoadModule("TextBox").new(options, SectionObj)
    end
    
    function SectionObj:ApplySchema(schema, actionResolver)
        if not schema or not schema.Elements then
            return
        end
        for _, element in ipairs(schema.Elements) do
            local builder = ELEMENT_BUILDERS[element.Type]
            if builder then
                builder(self, element, actionResolver)
            end
        end
    end
    
    return SectionObj
end

function Section.FromSchema(tab, schema, actionResolver)
    local section = Section.new(schema.Title or schema.Name or "Section", tab)
    section:ApplySchema(schema, actionResolver)
    return section
end

local function applyAction(section, methodName, def, resolver)
    local options = copyOptions(def)
    options.Callback = resolveCallback(def, resolver)
    options.Action = nil
    section[methodName](section, options)
end

ELEMENT_BUILDERS.Button = function(section, def, resolver)
    applyAction(section, "AddButton", def, resolver)
end

ELEMENT_BUILDERS.Toggle = function(section, def, resolver)
    applyAction(section, "AddToggle", def, resolver)
end

ELEMENT_BUILDERS.Slider = function(section, def, resolver)
    applyAction(section, "AddSlider", def, resolver)
end

ELEMENT_BUILDERS.Dropdown = function(section, def, resolver)
    applyAction(section, "AddDropdown", def, resolver)
end

ELEMENT_BUILDERS.ColorPicker = function(section, def, resolver)
    applyAction(section, "AddColorPicker", def, resolver)
end

ELEMENT_BUILDERS.Keybind = function(section, def, resolver)
    applyAction(section, "AddKeybind", def, resolver)
end

ELEMENT_BUILDERS.TextBox = function(section, def, resolver)
    applyAction(section, "AddTextBox", def, resolver)
end


        return Section
    end
}

modules["TextBox"] = {
    fn = function()
        local TextBox = {}
local Utility = LoadModule("Utility")
local ThemeManager = LoadModule("ThemeManager")

function TextBox.new(options, section)
    options = options or {}
    local text = options.Text or "TextBox"
    local placeholder = options.Placeholder or "Input..."
    local callback = options.Callback or function() end
    
    local frame = Instance.new("Frame")
    frame.Name = "TextBox"
    frame.Size = UDim2.new(1, 0, 0, 40)
    frame.BackgroundTransparency = 1
    frame.Parent = section.Container
    
    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, 0, 0, 20)
    label.Position = UDim2.new(0, 10, 0, 0)
    label.BackgroundTransparency = 1
    label.Text = text
    label.Font = ThemeManager.Theme.Font
    label.TextSize = 14
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Parent = frame
    Utility:ThemeBind(label, "TextColor3", "Text")
    
    local inputBg = Instance.new("Frame")
    inputBg.Size = UDim2.new(1, -20, 0, 20) -- Reduced height for input
    inputBg.Position = UDim2.new(0, 10, 0, 20)
    inputBg.BackgroundColor3 = ThemeManager.Theme.Background
    inputBg.Parent = frame
    Utility:ThemeBind(inputBg, "BackgroundColor3", "Background")
    
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 4)
    corner.Parent = inputBg
    
    local stroke = Instance.new("UIStroke")
    stroke.Color = ThemeManager.Theme.Outline
    stroke.Thickness = 1
    stroke.Parent = inputBg
    Utility:ThemeBind(stroke, "Color", "Outline")
    
    local input = Instance.new("TextBox")
    input.Size = UDim2.new(1, -10, 1, 0)
    input.Position = UDim2.new(0, 5, 0, 0)
    input.BackgroundTransparency = 1
    input.Text = ""
    input.PlaceholderText = placeholder
    input.PlaceholderColor3 = ThemeManager.Theme.SubText
    input.Font = ThemeManager.Theme.Font
    input.TextSize = 14
    input.TextXAlignment = Enum.TextXAlignment.Left
    input.Parent = inputBg
    Utility:ThemeBind(input, "TextColor3", "Text")
    Utility:ThemeBind(input, "PlaceholderColor3", "SubText")
    
    input.Focused:Connect(function()
        Utility:Tween(stroke, TweenInfo.new(0.2), {Color = ThemeManager.Theme.Accent})
    end)
    
    input.FocusLost:Connect(function()
        Utility:Tween(stroke, TweenInfo.new(0.2), {Color = ThemeManager.Theme.Outline})
        callback(input.Text)
    end)
    
    return {
        Frame = frame,
        SetValue = function(_, newValue)
            input.Text = newValue
        end,
        GetValue = function()
            return input.Text
        end
    }
end


        return TextBox
    end
}

modules["Keybind"] = {
    fn = function()
        local Keybind = {}
local UserInputService = game:GetService("UserInputService")
local ThemeManager = LoadModule("ThemeManager")
local Utility = LoadModule("Utility")
local KeybindList = LoadModule("KeybindList")

function Keybind.new(options, section)
    options = options or {}
    local text = options.Text or "Keybind"
    local default = options.Default or Enum.KeyCode.RightControl
    local callback = options.Callback or function() end
    
    local key = default
    local binding = false
    
    local frame = Instance.new("Frame")
    frame.Name = "Keybind"
    frame.Size = UDim2.new(1, 0, 0, 30)
    frame.BackgroundTransparency = 1
    frame.Parent = section.Container
    
    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, -100, 1, 0)
    label.Position = UDim2.new(0, 10, 0, 0)
    label.BackgroundTransparency = 1
    label.Text = text
    label.Font = ThemeManager.Theme.Font
    label.TextSize = 14
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Parent = frame
    Utility:ThemeBind(label, "TextColor3", "Text")
    
    local bindButton = Instance.new("TextButton")
    bindButton.Size = UDim2.new(0, 80, 0, 20)
    bindButton.Position = UDim2.new(1, -90, 0.5, -10)
    bindButton.BackgroundColor3 = ThemeManager.Theme.Background
    bindButton.Text = key.Name
    bindButton.Font = ThemeManager.Theme.Font
    bindButton.TextSize = 12
    bindButton.AutoButtonColor = false
    bindButton.Parent = frame
    Utility:ThemeBind(bindButton, "BackgroundColor3", "Background")
    
    -- Bind specific state based coloring manually or via specialized logic
    ThemeManager.ThemeUpdate.Event:Connect(function()
        if binding then
            bindButton.TextColor3 = ThemeManager.Theme.Accent
        else
            bindButton.TextColor3 = ThemeManager.Theme.SubText
        end
    end)
    -- Initial
    bindButton.TextColor3 = ThemeManager.Theme.SubText
    
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 4)
    corner.Parent = bindButton
    
    local stroke = Instance.new("UIStroke")
    stroke.Thickness = 1
    stroke.Parent = bindButton
    Utility:ThemeBind(stroke, "Color", "Outline")
    
    -- KeybindList Integration
    local listEntry = KeybindList:Add(text, "[None]")
    
    local function setKey(newKey)
        key = newKey
        bindButton.Text = key.Name
        bindButton.TextColor3 = ThemeManager.Theme.SubText
        binding = false
    end
    
    bindButton.MouseButton1Click:Connect(function()
        binding = true
        bindButton.Text = "..."
        bindButton.TextColor3 = ThemeManager.Theme.Accent
    end)
    
    UserInputService.InputBegan:Connect(function(input)
        if binding then
            if input.UserInputType == Enum.UserInputType.MouseButton1 then return end -- Ignore click start
            
            if input.UserInputType == Enum.UserInputType.Keyboard then
                if input.KeyCode == Enum.KeyCode.Escape then
                    -- Cancel
                    bindButton.Text = key.Name
                    bindButton.TextColor3 = ThemeManager.Theme.SubText
                    binding = false
                else
                    setKey(input.KeyCode)
                end
            elseif input.UserInputType == Enum.UserInputType.MouseButton2 or input.UserInputType == Enum.UserInputType.MouseButton3 then
                 setKey(input.UserInputType)
            end
        elseif input.KeyCode == key then
            callback(key) 
        end
    end)
    
    return {
        Frame = frame,
        SetValue = function(_, newKey)
            setKey(newKey)
        end
    }
end


        return Keybind
    end
}

modules["Loader"] = {
    fn = function()
        local Loader = {}
local TweenService = game:GetService("TweenService")
local ThemeManager = LoadModule("ThemeManager")
local Utility = LoadModule("Utility")
local Compatibility = LoadModule("Compatibility")

function Loader:Start(onComplete)
    local gui = Instance.new("ScreenGui")
    gui.Name = "Loader"
    gui.Parent = game:GetService("CoreGui")
    gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    gui.IgnoreGuiInset = true
    
    local main = Instance.new("Frame")
    main.Size = UDim2.new(0, 300, 0, 150)
    main.Position = UDim2.new(0.5, -150, 0.5, -75)
    main.BackgroundColor3 = ThemeManager.Theme.Background
    main.BorderSizePixel = 0
    main.BackgroundTransparency = 1 -- Start hidden
    main.Parent = gui
    
    Utility:AddShadow(main, 40)
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 8)
    corner.Parent = main
    
    local logo = Instance.new("ImageLabel")
    logo.Size = UDim2.new(0, 50, 0, 50)
    logo.Position = UDim2.new(0.5, -25, 0.2, 0)
    logo.BackgroundTransparency = 1
    logo.Image = "rbxassetid://0" -- Placeholder logo
    logo.ImageTransparency = 1
    logo.Parent = main
    
    local status = Instance.new("TextLabel")
    status.Size = UDim2.new(1, 0, 0, 20)
    status.Position = UDim2.new(0, 0, 0.6, 0)
    status.BackgroundTransparency = 1
    status.Text = "Initializing..."
    status.TextColor3 = ThemeManager.Theme.Text
    status.TextTransparency = 1
    status.Font = ThemeManager.Theme.Font
    status.TextSize = 14
    status.Parent = main
    
    local barBg = Instance.new("Frame")
    barBg.Size = UDim2.new(0.8, 0, 0, 4)
    barBg.Position = UDim2.new(0.1, 0, 0.8, 0)
    barBg.BackgroundColor3 = ThemeManager.Theme.Outline
    barBg.BackgroundTransparency = 1
    barBg.Parent = main
    
    local barCorner = Instance.new("UICorner")
    barCorner.CornerRadius = UDim.new(1, 0)
    barCorner.Parent = barBg
    
    local barFill = Instance.new("Frame")
    barFill.Size = UDim2.new(0, 0, 1, 0)
    barFill.BackgroundColor3 = ThemeManager.Theme.Accent
    barFill.Parent = barBg
    
    local barFillCorner = Instance.new("UICorner")
    barFillCorner.CornerRadius = UDim.new(1, 0)
    barFillCorner.Parent = barFill
    
    -- Animate In
    Utility:Tween(main, TweenInfo.new(0.5), {BackgroundTransparency = 0})
    Utility:Tween(logo, TweenInfo.new(0.5), {ImageTransparency = 0})
    Utility:Tween(status, TweenInfo.new(0.5), {TextTransparency = 0})
    Utility:Tween(barBg, TweenInfo.new(0.5), {BackgroundTransparency = 0})
    
    local function updateProgress(text, progress)
        status.Text = text
        Utility:Tween(barFill, TweenInfo.new(0.35, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
            Size = UDim2.new(math.clamp(progress, 0, 1), 0, 1, 0)
        })
    end
    
    spawn(function()
        updateProgress("Preparing environment...", 0.05)
        wait(0.25)
        
        local report = Compatibility:Check(function(step)
            local label = step.Label or "Running tests..."
            if step.Passed ~= nil then
                label = string.format("%s [%s]", label, step.Passed and "OK" or "FAIL")
            end
            updateProgress(label, math.max(0.1, step.Progress or 0))
        end)
        
        updateProgress("Finalizing...", 1)
        wait(0.4)
        
        -- Fade Out
        Utility:Tween(main, TweenInfo.new(0.5), {Size = UDim2.new(0, 350, 0, 180), BackgroundTransparency = 1})
        for _, c in pairs(main:GetDescendants()) do
            if c:IsA("ImageLabel") then Utility:Tween(c, TweenInfo.new(0.5), {ImageTransparency = 1}) end
            if c:IsA("TextLabel") then Utility:Tween(c, TweenInfo.new(0.5), {TextTransparency = 1}) end
            if c:IsA("Frame") then Utility:Tween(c, TweenInfo.new(0.5), {BackgroundTransparency = 1}) end
        end
        
        wait(0.5)
        gui:Destroy()
        if typeof(onComplete) == "function" then
            onComplete(report)
        end
    end)
end


        return Loader
    end
}

modules["Window"] = {
    fn = function()
        local Window = {}
local CoreGui = game:GetService("CoreGui")
local Players = game:GetService("Players")
local Utility = LoadModule("Utility")
local ThemeManager = LoadModule("ThemeManager")
local Acrylic = LoadModule("Acrylic")
local Particles = LoadModule("Particles")
local SearchFeature = LoadModule("Search")
local Watermark = LoadModule("Watermark")
local KeybindList = LoadModule("KeybindList")
local SaveManager = LoadModule("SaveManager")

local function BindTheme(instance, property, key)
    if instance then
        Utility:ThemeBind(instance, property, key)
    end
end

local function Lighten(color, amount)
    return color:Lerp(Color3.new(1, 1, 1), amount)
end

local function Darken(color, amount)
    return color:Lerp(Color3.new(0, 0, 0), amount)
end

function Window.new(options)
    options = options or {}
    local title = options.Title or "Premium Hub"
    local author = options.Author or "User"
    
    if CoreGui:FindFirstChild(title) then
        CoreGui[title]:Destroy()
    end
    
    SaveManager:Init(options.Folder or title)
    
    local gui = Instance.new("ScreenGui")
    gui.Name = title
    gui.Parent = CoreGui
    gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    gui.ResetOnSpawn = false
    gui.Enabled = true
    
    local ambient = Instance.new("Frame")
    ambient.Name = "Ambient"
    ambient.Size = UDim2.fromScale(1, 1)
    ambient.BackgroundColor3 = ThemeManager.Theme.Background
    ambient.BackgroundTransparency = 0.35
    ambient.BorderSizePixel = 0
    ambient.Active = false
    ambient.ZIndex = 0
    ambient.Parent = gui
    BindTheme(ambient, "BackgroundColor3", "Background")
    
    local ambientGradient = Instance.new("UIGradient")
    ambientGradient.Rotation = 35
    ambientGradient.Parent = ambient
    
    local vignette = Instance.new("ImageLabel")
    vignette.Name = "Vignette"
    vignette.Size = UDim2.fromScale(1.3, 1.3)
    vignette.Position = UDim2.new(-0.15, 0, -0.15, 0)
    vignette.BackgroundTransparency = 1
    vignette.Image = "rbxassetid://6014261993"
    vignette.ImageTransparency = 0.6
    vignette.ZIndex = 0
    vignette.Parent = ambient
    
    local glowOrb = Instance.new("ImageLabel")
    glowOrb.Name = "GlowOrb"
    glowOrb.Size = UDim2.new(0, 600, 0, 600)
    glowOrb.Position = UDim2.new(0.2, 0, -0.1, 0)
    glowOrb.BackgroundTransparency = 1
    glowOrb.Image = "rbxassetid://5028857472"
    glowOrb.ImageTransparency = 0.85
    glowOrb.ZIndex = 0
    glowOrb.Parent = ambient
    BindTheme(glowOrb, "ImageColor3", "Accent")
    
    local function updateAmbient()
        ambientGradient.Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, Darken(ThemeManager.Theme.Background, 0.25)),
            ColorSequenceKeypoint.new(1, Lighten(ThemeManager.Theme.Background, 0.15))
        })
        vignette.ImageColor3 = Darken(ThemeManager.Theme.Background, 0.4)
    end
    updateAmbient()
    ThemeManager.ThemeUpdate.Event:Connect(updateAmbient)
    
    local mainFrame = Instance.new("Frame")
    mainFrame.Name = "Main"
    mainFrame.Size = UDim2.new(0, 700, 0, 450)
    mainFrame.Position = UDim2.new(0.5, -350, 0.5, -225)
    mainFrame.BackgroundColor3 = ThemeManager.Theme.Background
    mainFrame.BorderSizePixel = 0
    mainFrame.ZIndex = 2
    mainFrame.Parent = gui
    BindTheme(mainFrame, "BackgroundColor3", "Background")
    
    Utility:AddShadow(mainFrame, 40)
    
    local headerAccent = Instance.new("Frame")
    headerAccent.Name = "HeaderAccent"
    headerAccent.Size = UDim2.new(1, 0, 0, 3)
    headerAccent.BackgroundColor3 = ThemeManager.Theme.Accent
    headerAccent.BorderSizePixel = 0
    headerAccent.Parent = mainFrame
    BindTheme(headerAccent, "BackgroundColor3", "Accent")
    
    local headerGradient = Instance.new("UIGradient")
    headerGradient.Parent = headerAccent
    
    local function updateHeaderGradient()
        local accent = ThemeManager.Theme.Accent
        headerGradient.Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, Lighten(accent, 0.3)),
            ColorSequenceKeypoint.new(0.5, accent),
            ColorSequenceKeypoint.new(1, Lighten(accent, 0.3))
        })
    end
    updateHeaderGradient()
    ThemeManager.ThemeUpdate.Event:Connect(updateHeaderGradient)
    
    local mainBlur = Instance.new("ImageLabel")
    mainBlur.Name = "Glass"
    mainBlur.Size = UDim2.new(1, 0, 1, 0)
    mainBlur.BackgroundTransparency = 1
    mainBlur.Image = "rbxassetid://1095708"
    mainBlur.ImageTransparency = 0.92
    mainBlur.ImageColor3 = ThemeManager.Theme.SectionBackground
    mainBlur.Parent = mainFrame
    BindTheme(mainBlur, "ImageColor3", "SectionBackground")
    local acrylic = Acrylic:CreateAcrylic()
    acrylic:Enable(mainFrame)
    Particles:Create(mainFrame)
    
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 10)
    corner.Parent = mainFrame
    
    local stroke = Instance.new("UIStroke")
    stroke.Color = ThemeManager.Theme.Outline
    stroke.Thickness = 1
    stroke.Parent = mainFrame
    BindTheme(stroke, "Color", "Outline")
    
    -- Title Bar
    local topBar = Instance.new("Frame")
    topBar.Name = "TopBar"
    topBar.Size = UDim2.new(1, 0, 0, 40)
    topBar.BackgroundTransparency = 1
    topBar.Parent = mainFrame
    
    -- Close Button
    local closeButton = Instance.new("TextButton")
    closeButton.Name = "Close"
    closeButton.Size = UDim2.new(0, 40, 0, 40)
    closeButton.Position = UDim2.new(1, -40, 0, 0)
    closeButton.BackgroundTransparency = 1
    closeButton.Text = ""
    closeButton.Parent = topBar
    
    local closeIcon = Instance.new("ImageLabel")
    closeIcon.Size = UDim2.new(0, 16, 0, 16)
    closeIcon.AnchorPoint = Vector2.new(0.5, 0.5)
    closeIcon.Position = UDim2.new(0.5, 0, 0.5, 0)
    closeIcon.BackgroundTransparency = 1
    closeIcon.Image = "rbxassetid://6031094678"
    closeIcon.ImageColor3 = ThemeManager.Theme.SubText
    closeIcon.Parent = closeButton
    BindTheme(closeIcon, "ImageColor3", "SubText")
    
    -- Open Button (Mini)
    local openButton = Instance.new("TextButton")
    openButton.Name = "OpenButton"
    openButton.Size = UDim2.new(0, 50, 0, 50)
    openButton.Position = UDim2.new(0.5, -25, 0, 10)
    openButton.BackgroundColor3 = ThemeManager.Theme.Background
    openButton.BorderColor3 = ThemeManager.Theme.Outline
    openButton.BorderSizePixel = 1
    openButton.Text = "Open"
    openButton.TextColor3 = ThemeManager.Theme.Accent
    openButton.Font = ThemeManager.Theme.FontBold
    openButton.TextSize = 12
    openButton.Visible = false
    openButton.Parent = gui
    BindTheme(openButton, "BackgroundColor3", "Background")
    BindTheme(openButton, "TextColor3", "Accent")
    BindTheme(openButton, "BorderColor3", "Outline")
    
    local openCorner = Instance.new("UICorner")
    openCorner.CornerRadius = UDim.new(0, 8)
    openCorner.Parent = openButton
    Utility:AddShadow(openButton, 20)
    
    local sidebar = Instance.new("Frame")
    sidebar.Name = "Sidebar"
    sidebar.Size = UDim2.new(0, 200, 1, 0)
    sidebar.BackgroundColor3 = ThemeManager.Theme.SectionBackground
    sidebar.BackgroundTransparency = 0.5
    sidebar.BorderSizePixel = 0
    sidebar.ZIndex = 3
    sidebar.Parent = mainFrame
    BindTheme(sidebar, "BackgroundColor3", "SectionBackground")
    
    local sidebarStroke = Instance.new("UIStroke")
    sidebarStroke.Color = ThemeManager.Theme.Outline
    sidebarStroke.Thickness = 1
    sidebarStroke.Transparency = 0.5
    sidebarStroke.Parent = sidebar
    BindTheme(sidebarStroke, "Color", "Outline")
    
    local sidebarGradient = Instance.new("UIGradient")
    sidebarGradient.Rotation = 90
    sidebarGradient.Parent = sidebar
    local function updateSidebarGradient()
        sidebarGradient.Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, Lighten(ThemeManager.Theme.SectionBackground, 0.15)),
            ColorSequenceKeypoint.new(1, ThemeManager.Theme.SectionBackground)
        })
        sidebarGradient.Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 0.2),
            NumberSequenceKeypoint.new(1, 0.75)
        })
    end
    updateSidebarGradient()
    ThemeManager.ThemeUpdate.Event:Connect(updateSidebarGradient)
    
    local sidebarCorner = Instance.new("UICorner")
    sidebarCorner.CornerRadius = UDim.new(0, 10)
    sidebarCorner.Parent = sidebar
    
    local sidebarMask = Instance.new("Frame")
    sidebarMask.Name = "Mask"
    sidebarMask.Size = UDim2.new(0, 10, 1, 0)
    sidebarMask.Position = UDim2.new(1, -10, 0, 0)
    sidebarMask.BackgroundColor3 = ThemeManager.Theme.SectionBackground
    sidebarMask.BackgroundTransparency = 1
    sidebarMask.BorderSizePixel = 0
    sidebarMask.Parent = sidebar
    BindTheme(sidebarMask, "BackgroundColor3", "SectionBackground")
    
    local titleLabel = Instance.new("TextLabel")
    titleLabel.Size = UDim2.new(1, -20, 0, 40)
    titleLabel.Position = UDim2.new(0, 15, 0, 10)
    titleLabel.BackgroundTransparency = 1
    titleLabel.Text = title
    titleLabel.TextColor3 = ThemeManager.Theme.Accent
    titleLabel.Font = ThemeManager.Theme.FontBold
    titleLabel.TextSize = 22
    titleLabel.TextXAlignment = Enum.TextXAlignment.Left
    titleLabel.Parent = sidebar
    BindTheme(titleLabel, "TextColor3", "Accent")
    
    local authorLabel = Instance.new("TextLabel")
    authorLabel.Size = UDim2.new(1, -20, 0, 20)
    authorLabel.Position = UDim2.new(0, 15, 0, 35)
    authorLabel.BackgroundTransparency = 1
    authorLabel.Text = "by " .. author
    authorLabel.TextColor3 = ThemeManager.Theme.SubText
    authorLabel.Font = ThemeManager.Theme.Font
    authorLabel.TextSize = 12
    authorLabel.TextXAlignment = Enum.TextXAlignment.Left
    authorLabel.Parent = sidebar
    BindTheme(authorLabel, "TextColor3", "SubText")
    
    local tabContainer = Instance.new("ScrollingFrame")
    tabContainer.Name = "TabContainer"
    tabContainer.Size = UDim2.new(1, 0, 1, -100)
    tabContainer.Position = UDim2.new(0, 0, 0, 70)
    tabContainer.BackgroundTransparency = 1
    tabContainer.ScrollBarThickness = 2
    tabContainer.ScrollBarImageColor3 = ThemeManager.Theme.Accent
    tabContainer.Parent = sidebar
    BindTheme(tabContainer, "ScrollBarImageColor3", "Accent")
    
    local tabLayout = Instance.new("UIListLayout")
    tabLayout.SortOrder = Enum.SortOrder.LayoutOrder
    tabLayout.Padding = UDim.new(0, 5)
    tabLayout.Parent = tabContainer
    
    local tabPadding = Instance.new("UIPadding")
    tabPadding.PaddingLeft = UDim.new(0, 10)
    tabPadding.PaddingRight = UDim.new(0, 10)
    tabPadding.Parent = tabContainer
    
    local bottomArea = Instance.new("Frame")
    bottomArea.Name = "BottomArea"
    bottomArea.Size = UDim2.new(1, 0, 0, 60)
    bottomArea.Position = UDim2.new(0, 0, 1, -60)
    bottomArea.BackgroundTransparency = 1
    bottomArea.Parent = sidebar
    
    local userProfile = Instance.new("Frame")
    userProfile.Size = UDim2.new(1, -20, 0, 40)
    userProfile.Position = UDim2.new(0, 10, 0, -45)
    userProfile.BackgroundColor3 = ThemeManager.Theme.Background
    userProfile.BackgroundTransparency = 0.2
    userProfile.Parent = bottomArea
    BindTheme(userProfile, "BackgroundColor3", "Background")
    
    local userProfileCorner = Instance.new("UICorner")
    userProfileCorner.CornerRadius = UDim.new(0, 8)
    userProfileCorner.Parent = userProfile
    
    local userProfileStroke = Instance.new("UIStroke")
    userProfileStroke.Color = ThemeManager.Theme.Outline
    userProfileStroke.Transparency = 0.7
    userProfileStroke.Parent = userProfile
    BindTheme(userProfileStroke, "Color", "Outline")
    
    local userThumb = Instance.new("ImageLabel")
    userThumb.Size = UDim2.new(0, 30, 0, 30)
    userThumb.Position = UDim2.new(0, 0, 0.5, -15)
    userThumb.BackgroundTransparency = 1
    userThumb.Image = "rbxassetid://0"
    userThumb.Parent = userProfile
    
    local thumbCorner = Instance.new("UICorner")
    thumbCorner.CornerRadius = UDim.new(1, 0)
    thumbCorner.Parent = userThumb
    
    local userName = Instance.new("TextLabel")
    userName.Size = UDim2.new(1, -40, 0, 20)
    userName.Position = UDim2.new(0, 40, 0.5, -10)
    userName.BackgroundTransparency = 1
    userName.Text = "Loading..."
    userName.TextColor3 = ThemeManager.Theme.Text
    userName.Font = ThemeManager.Theme.FontBold
    userName.TextSize = 12
    userName.TextXAlignment = Enum.TextXAlignment.Left
    userName.Parent = userProfile
    BindTheme(userName, "TextColor3", "Text")
    
    spawn(function()
        local player = Players.LocalPlayer
        if player then
            userName.Text = player.Name
            local success, content = pcall(function()
                return Players:GetUserThumbnailAsync(player.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size48x48)
            end)
            if success then
                userThumb.Image = content
            end
        end
    end)
    
    local searchBar = Instance.new("TextBox")
    searchBar.Name = "SearchBar"
    searchBar.Size = UDim2.new(1, -20, 0, 30)
    searchBar.Position = UDim2.new(0, 10, 0.5, -15)
    searchBar.BackgroundColor3 = ThemeManager.Theme.Background
    searchBar.BackgroundTransparency = 0.5
    searchBar.Text = ""
    searchBar.PlaceholderText = "Search..."
    searchBar.TextColor3 = ThemeManager.Theme.Text
    searchBar.PlaceholderColor3 = ThemeManager.Theme.SubText
    searchBar.Font = ThemeManager.Theme.Font
    searchBar.TextSize = 14
    searchBar.Parent = bottomArea
    BindTheme(searchBar, "BackgroundColor3", "Background")
    BindTheme(searchBar, "TextColor3", "Text")
    BindTheme(searchBar, "PlaceholderColor3", "SubText")
    
    local searchCorner = Instance.new("UICorner")
    searchCorner.CornerRadius = UDim.new(0, 6)
    searchCorner.Parent = searchBar
    
    local searchStroke = Instance.new("UIStroke")
    searchStroke.Color = ThemeManager.Theme.Outline
    searchStroke.Thickness = 1
    searchStroke.Transparency = 0.5
    searchStroke.Parent = searchBar
    BindTheme(searchStroke, "Color", "Outline")
    
    local pageContainer = Instance.new("Frame")
    pageContainer.Name = "PageContainer"
    pageContainer.Size = UDim2.new(1, -210, 1, -20)
    pageContainer.Position = UDim2.new(0, 210, 0, 10)
    pageContainer.BackgroundTransparency = 1
    pageContainer.ClipsDescendants = true
    pageContainer.Parent = mainFrame
    
    local pageSurface = Instance.new("Frame")
    pageSurface.Name = "PageSurface"
    pageSurface.Size = UDim2.new(1, 0, 1, 0)
    pageSurface.BackgroundColor3 = ThemeManager.Theme.SectionBackground
    pageSurface.BackgroundTransparency = 0.1
    pageSurface.BorderSizePixel = 0
    pageSurface.ZIndex = 0
    pageSurface.Parent = pageContainer
    BindTheme(pageSurface, "BackgroundColor3", "SectionBackground")
    
    local pageCorner = Instance.new("UICorner")
    pageCorner.CornerRadius = UDim.new(0, 14)
    pageCorner.Parent = pageSurface
    
    local pageStroke = Instance.new("UIStroke")
    pageStroke.Color = ThemeManager.Theme.Outline
    pageStroke.Thickness = 1
    pageStroke.Transparency = 0.4
    pageStroke.Parent = pageSurface
    BindTheme(pageStroke, "Color", "Outline")
    
    local pageGradient = Instance.new("UIGradient")
    pageGradient.Rotation = 90
    pageGradient.Parent = pageSurface
    local function updatePageGradient()
        pageGradient.Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, Lighten(ThemeManager.Theme.SectionBackground, 0.05)),
            ColorSequenceKeypoint.new(1, ThemeManager.Theme.Background)
        })
    end
    updatePageGradient()
    ThemeManager.ThemeUpdate.Event:Connect(updatePageGradient)

    local dragZone = Instance.new("Frame")
    dragZone.Size = UDim2.new(1, 0, 0, 40)
    dragZone.BackgroundTransparency = 1
    dragZone.Parent = mainFrame
    Utility:EnableDragging(mainFrame, dragZone)
    
    local WindowObj = {
        Gui = gui,
        Main = mainFrame,
        TabContainer = tabContainer,
        PageContainer = pageContainer,
        Tabs = {},
        Options = options,
        IsOpen = true
    }
    
    local isOpen = true
    function WindowObj:Toggle(state)
        if state == nil then
            state = not isOpen
        end
        if state == isOpen then return end
        isOpen = state
        WindowObj.IsOpen = isOpen
        
        if isOpen then
            gui.Enabled = true
            mainFrame.Visible = true
            openButton.Visible = false
            Utility:Tween(mainFrame, TweenInfo.new(0.4, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
                Size = UDim2.new(0, 700, 0, 450),
                BackgroundTransparency = 0
            })
        else
            openButton.Visible = true
            Utility:Tween(mainFrame, TweenInfo.new(0.3, Enum.EasingStyle.Quart, Enum.EasingDirection.In), {
                Size = UDim2.new(0, 700, 0, 0),
                BackgroundTransparency = 1
            })
            task.wait(0.3)
            if not isOpen then
                mainFrame.Visible = false
            end
        end
    end
    
    closeButton.MouseButton1Click:Connect(function()
        WindowObj:Toggle(false)
    end)
    
    openButton.MouseButton1Click:Connect(function()
        WindowObj:Toggle(true)
    end)
    
    local TabModule = LoadModule("Tab")
    
    function WindowObj:AddTab(name, icon)
        return TabModule.new(name, icon, WindowObj)
    end
    
    function WindowObj:AddTabFromSchema(schema, actionResolver)
        return TabModule.FromSchema(WindowObj, schema, actionResolver)
    end
    
    SearchFeature:Init(searchBar, WindowObj)
    Watermark:Init(gui)
    KeybindList:Init(gui)
    
    return WindowObj
end


        return Window
    end
}

modules["Button"] = {
    fn = function()
        local Button = {}
local Utility = LoadModule("Utility")
local ThemeManager = LoadModule("ThemeManager")

function Button.new(options, section)
    options = options or {}
    local text = options.Text or "Button"
    local callback = options.Callback or function() end
    
    local buttonFrame = Instance.new("TextButton")
    buttonFrame.Name = "Button"
    buttonFrame.Size = UDim2.new(1, 0, 0, 32)
    buttonFrame.BackgroundTransparency = 0.6
    buttonFrame.Text = ""
    buttonFrame.AutoButtonColor = false
    buttonFrame.Parent = section.Container
    
    Utility:ThemeBind(buttonFrame, "BackgroundColor3", "Background")
    
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 6)
    corner.Parent = buttonFrame
    
    local stroke = Instance.new("UIStroke")
    stroke.Thickness = 1
    stroke.Parent = buttonFrame
    Utility:ThemeBind(stroke, "Color", "Outline")
    
    local gradient = Instance.new("UIGradient")
    gradient.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.new(1, 1, 1)),
        ColorSequenceKeypoint.new(1, Color3.new(0.9, 0.9, 0.9))
    })
    gradient.Rotation = 90
    gradient.Parent = buttonFrame
    
    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, 0, 1, 0)
    label.BackgroundTransparency = 1
    label.Text = text
    label.Font = ThemeManager.Theme.Font
    label.TextSize = 14
    label.Parent = buttonFrame
    Utility:ThemeBind(label, "TextColor3", "Text")
    
    -- Animations
    buttonFrame.MouseEnter:Connect(function()
        Utility:Tween(buttonFrame, TweenInfo.new(0.2), {BackgroundColor3 = ThemeManager.Theme.Hover})
        Utility:Tween(stroke, TweenInfo.new(0.2), {Color = ThemeManager.Theme.Accent})
    end)
    
    buttonFrame.MouseLeave:Connect(function()
        Utility:Tween(buttonFrame, TweenInfo.new(0.2), {BackgroundColor3 = ThemeManager.Theme.Background})
        Utility:Tween(stroke, TweenInfo.new(0.2), {Color = ThemeManager.Theme.Outline})
    end)
    
    buttonFrame.MouseButton1Click:Connect(function()
        Utility:CreateRipple(buttonFrame)
        callback()
    end)
    
    return {
        Frame = buttonFrame,
        SetText = function(_, newText)
            label.Text = newText
        end
    }
end


        return Button
    end
}

modules["Toggle"] = {
    fn = function()
        local Toggle = {}
local Utility = LoadModule("Utility")
local ThemeManager = LoadModule("ThemeManager")

function Toggle.new(options, section)
    options = options or {}
    local text = options.Text or "Toggle"
    local default = options.Default or false
    local callback = options.Callback or function() end
    
    local state = default
    
    local toggleFrame = Instance.new("TextButton")
    toggleFrame.Name = "Toggle"
    toggleFrame.Size = UDim2.new(1, 0, 0, 32)
    toggleFrame.BackgroundTransparency = 1
    toggleFrame.Text = ""
    toggleFrame.Parent = section.Container
    
    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, -50, 1, 0)
    label.Position = UDim2.new(0, 10, 0, 0)
    label.BackgroundTransparency = 1
    label.Text = text
    label.Font = ThemeManager.Theme.Font
    label.TextSize = 14
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Parent = toggleFrame
    Utility:ThemeBind(label, "TextColor3", "Text")
    
    local switch = Instance.new("Frame")
    switch.Size = UDim2.new(0, 44, 0, 22)
    switch.Position = UDim2.new(1, -54, 0.5, -11)
    switch.BackgroundColor3 = state and ThemeManager.Theme.Accent or ThemeManager.Theme.Outline
    switch.Parent = toggleFrame
    
    -- V8: ThemeBind manually because it switches between Accent/Outline
    ThemeManager.ThemeUpdate.Event:Connect(function()
        local target = state and ThemeManager.Theme.Accent or ThemeManager.Theme.Outline
        switch.BackgroundColor3 = target
    end)
    
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(1, 0)
    corner.Parent = switch
    
    local stroke = Instance.new("UIStroke")
    stroke.Color = ThemeManager.Theme.Outline
    stroke.Thickness = 1
    stroke.Parent = switch
    
    ThemeManager.ThemeUpdate.Event:Connect(function()
        -- Stroke matches BG when active, or Outline when inactive
        stroke.Color = state and ThemeManager.Theme.Accent or ThemeManager.Theme.Outline
    end)
    
    local knob = Instance.new("Frame")
    knob.Size = UDim2.new(0, 18, 0, 18)
    knob.Position = state and UDim2.new(1, -20, 0.5, -9) or UDim2.new(0, 2, 0.5, -9)
    knob.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    knob.Parent = switch
    
    local knobCorner = Instance.new("UICorner")
    knobCorner.CornerRadius = UDim.new(1, 0)
    knobCorner.Parent = knob
    
    local knobGradient = Instance.new("UIGradient")
    knobGradient.Rotation = 90
    knobGradient.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.new(0.9, 0.9, 0.9)),
        ColorSequenceKeypoint.new(1, Color3.new(0.8, 0.8, 0.8))
    })
    knobGradient.Parent = knob
    
    local function toggle()
        state = not state
        callback(state)
        
        local targetColor = state and ThemeManager.Theme.Accent or ThemeManager.Theme.Outline
        local targetPos = state and UDim2.new(1, -20, 0.5, -9) or UDim2.new(0, 2, 0.5, -9)
        
        Utility:Tween(switch, TweenInfo.new(0.2), {BackgroundColor3 = targetColor})
        Utility:Tween(stroke, TweenInfo.new(0.2), {Color = targetColor}) 
        Utility:Tween(knob, TweenInfo.new(0.2, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {Position = targetPos})
    end
    
    toggleFrame.MouseButton1Click:Connect(toggle)
    
    return {
        Frame = toggleFrame,
        Set = function(_, value)
            if value ~= state then
                toggle()
            end
        end,
        GetValue = function() return state end
    }
end


        return Toggle
    end
}

modules["Slider"] = {
    fn = function()
        local Slider = {}
local UserInputService = game:GetService("UserInputService")
local Utility = LoadModule("Utility")
local ThemeManager = LoadModule("ThemeManager")

function Slider.new(options, section)
    options = options or {}
    local text = options.Text or "Slider"
    local min = options.Min or 0
    local max = options.Max or 100
    local default = options.Default or min
    local callback = options.Callback or function() end
    
    local value = default
    
    local sliderFrame = Instance.new("Frame")
    sliderFrame.Name = "Slider"
    sliderFrame.Size = UDim2.new(1, 0, 0, 50)
    sliderFrame.BackgroundTransparency = 1
    sliderFrame.Parent = section.Container
    
    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, 0, 0, 20)
    label.Position = UDim2.new(0, 10, 0, 0)
    label.BackgroundTransparency = 1
    label.Text = text
    label.Font = ThemeManager.Theme.Font
    label.TextSize = 14
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Parent = sliderFrame
    Utility:ThemeBind(label, "TextColor3", "Text")
    
    local valueLabel = Instance.new("TextLabel")
    valueLabel.Size = UDim2.new(0, 50, 0, 20)
    valueLabel.Position = UDim2.new(1, -60, 0, 0)
    valueLabel.BackgroundTransparency = 1
    valueLabel.Text = tostring(default)
    valueLabel.Font = ThemeManager.Theme.FontBold
    valueLabel.TextSize = 14
    valueLabel.TextXAlignment = Enum.TextXAlignment.Right
    valueLabel.Parent = sliderFrame
    Utility:ThemeBind(valueLabel, "TextColor3", "Accent")
    
    local track = Instance.new("TextButton") -- Button for click input
    track.Name = "Track"
    track.Size = UDim2.new(1, -20, 0, 6)
    track.Position = UDim2.new(0, 10, 0, 30)
    track.BackgroundColor3 = ThemeManager.Theme.Outline -- Initial
    track.Text = ""
    track.AutoButtonColor = false
    track.Parent = sliderFrame
    Utility:ThemeBind(track, "BackgroundColor3", "Outline")
    
    local trackCorner = Instance.new("UICorner")
    trackCorner.CornerRadius = UDim.new(1, 0)
    trackCorner.Parent = track
    
    local fill = Instance.new("Frame")
    fill.Size = UDim2.new((default - min) / (max - min), 0, 1, 0)
    fill.BackgroundColor3 = ThemeManager.Theme.Accent -- Initial
    fill.Parent = track
    Utility:ThemeBind(fill, "BackgroundColor3", "Accent")
    
    local fillCorner = Instance.new("UICorner")
    fillCorner.CornerRadius = UDim.new(1, 0)
    fillCorner.Parent = fill
    
    local fillGradient = Instance.new("UIGradient")
    fillGradient.Color = ColorSequence.new({
         ColorSequenceKeypoint.new(0, Color3.new(1, 1, 1)),
         ColorSequenceKeypoint.new(1, Color3.new(0.8, 0.8, 1)) -- Slight shift
    })
    fillGradient.Parent = fill
    
    -- Glow on the handle
    local knob = Instance.new("Frame")
    knob.Size = UDim2.new(0, 14, 0, 14)
    knob.AnchorPoint = Vector2.new(0.5, 0.5)
    knob.Position = UDim2.new(1, 0, 0.5, 0)
    knob.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    knob.Parent = fill
    
    local knobCorner = Instance.new("UICorner")
    knobCorner.CornerRadius = UDim.new(1, 0)
    knobCorner.Parent = knob
    
    local knobShadow = Utility:AddShadow(knob, 10)
    knobShadow.ImageTransparency = 0.5
    knobShadow.ImageColor3 = ThemeManager.Theme.Accent -- Initial
    
    ThemeManager.ThemeUpdate.Event:Connect(function()
        knobShadow.ImageColor3 = ThemeManager.Theme.Accent
    end)
    
    local dragging = false
    
    local function update(input)
        local pos = math.clamp((input.Position.X - track.AbsolutePosition.X) / track.AbsoluteSize.X, 0, 1)
        local newValue = math.floor(min + ((max - min) * pos))
        
        if newValue ~= value then
            value = newValue
            valueLabel.Text = tostring(value)
            fill.Size = UDim2.new(pos, 0, 1, 0)
            callback(value)
        end
    end
    
    track.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            update(input)
            Utility:Tween(knob, TweenInfo.new(0.1), {Size = UDim2.new(0, 18, 0, 18)})
        end
    end)
    
    UserInputService.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            update(input)
        end
    end)
    
    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = false
            Utility:Tween(knob, TweenInfo.new(0.1), {Size = UDim2.new(0, 14, 0, 14)})
        end
    end)
    
    return {
        Frame = sliderFrame,
        SetValue = function(_, newValue)
            newValue = math.clamp(newValue, min, max)
            value = newValue
            valueLabel.Text = tostring(value)
            fill.Size = UDim2.new((value - min) / (max - min), 0, 1, 0)
            callback(value)
        end
    }
end


        return Slider
    end
}

modules["Search"] = {
    fn = function()
        local Search = {}

function Search:Init(input, window)
    input:GetPropertyChangedSignal("Text"):Connect(function()
        local query = input.Text:lower()
        
        for _, tab in pairs(window.Tabs) do
            for _, child in pairs(tab.Page:GetDescendants()) do
                if child:IsA("TextLabel") and child.Name == "Title" and child.Parent.Name:find("Section") == nil then
                    -- It's an element label
                    local elementFrame = child.Parent
                    if elementFrame:IsA("Frame") or elementFrame:IsA("TextButton") then
                        if child.Text:lower():find(query) then
                            elementFrame.Visible = true
                        else
                            elementFrame.Visible = false
                        end
                    end
                end
            end
            
            -- V7 Smart Search: Hide sections if all elements are hidden
            for _, sectionFrame in pairs(tab.Page:GetChildren()) do
                if sectionFrame.Name:find("Section") and sectionFrame:IsA("Frame") then
                    local container = sectionFrame:FindFirstChild("Container")
                    if container then
                        local hasVisible = false
                        for _, elem in pairs(container:GetChildren()) do
                            if elem:IsA("Frame") or elem:IsA("TextButton") then
                                if elem.Visible then
                                    hasVisible = true
                                    break
                                end
                            end
                        end
                        sectionFrame.Visible = hasVisible
                    end
                end
            end
        end
    end)
end


        return Search
    end
}

modules["Tab"] = {
    fn = function()
        local Tab = {}
local Utility = LoadModule("Utility")
local ThemeManager = LoadModule("ThemeManager")
local SectionModule = LoadModule("Section")

function Tab.new(name, icon, window)
    -- Tab Button (Sidebar Item)
    local tabButton = Instance.new("TextButton")
    tabButton.Name = name .. "Button"
    tabButton.Size = UDim2.new(1, 0, 0, 40)
    tabButton.BackgroundTransparency = 1
    tabButton.Text = ""
    tabButton.AutoButtonColor = false
    tabButton.Parent = window.TabContainer
    
    local tabCorner = Instance.new("UICorner")
    tabCorner.CornerRadius = UDim.new(0, 6)
    tabCorner.Parent = tabButton
    
    local tabStroke = Instance.new("UIStroke")
    tabStroke.Thickness = 1
    tabStroke.Transparency = 0.9
    tabStroke.Color = ThemeManager.Theme.Outline
    tabStroke.Parent = tabButton
    
    local tabGradient = Instance.new("UIGradient")
    tabGradient.Rotation = 0
    tabGradient.Parent = tabButton

    -- Icon (Left)
    local iconImage
    if icon then
        iconImage = Instance.new("ImageLabel")
        iconImage.Name = "Icon"
        iconImage.Size = UDim2.new(0, 20, 0, 20)
        iconImage.Position = UDim2.new(0, 10, 0.5, -10)
        iconImage.BackgroundTransparency = 1
        iconImage.Image = icon
        iconImage.ImageColor3 = ThemeManager.Theme.SubText
        iconImage.Parent = tabButton
    end
    
    local textPos = icon and UDim2.new(0, 40, 0, 0) or UDim2.new(0, 15, 0, 0)
    
    local tabLabel = Instance.new("TextLabel")
    tabLabel.Size = UDim2.new(1, -50, 1, 0)
    tabLabel.Position = textPos
    tabLabel.BackgroundTransparency = 1
    tabLabel.Text = name
    tabLabel.TextColor3 = ThemeManager.Theme.SubText
    tabLabel.Font = ThemeManager.Theme.Font
    tabLabel.TextSize = 14
    tabLabel.TextXAlignment = Enum.TextXAlignment.Left
    tabLabel.Parent = tabButton
    
    -- Active Indicator (Left vertical pill)
    local indicator = Instance.new("Frame")
    indicator.Size = UDim2.new(0, 3, 0.6, 0)
    indicator.Position = UDim2.new(0, 0, 0.2, 0)
    indicator.BackgroundColor3 = ThemeManager.Theme.Accent
    indicator.BackgroundTransparency = 1 -- Hidden by default
    indicator.BorderSizePixel = 0
    indicator.Parent = tabButton
    
    local indCorner = Instance.new("UICorner")
    indCorner.CornerRadius = UDim.new(0, 2)
    indCorner.Parent = indicator
    
    -- Page Content
    local page = Instance.new("ScrollingFrame")
    page.Name = name .. "Page"
    page.Size = UDim2.new(1, 0, 1, 0)
    page.BackgroundTransparency = 1
    page.ScrollBarThickness = 2
    page.ScrollBarImageColor3 = ThemeManager.Theme.Accent
    page.ZIndex = 2
    page.Visible = false 
    -- page.CanvasTransparency = 0 -- REMOVED: Causing crash on some executors
    page.Parent = window.PageContainer
    
    local pageLayout = Instance.new("UIListLayout")
    pageLayout.SortOrder = Enum.SortOrder.LayoutOrder
    pageLayout.Padding = UDim.new(0, 10)
    pageLayout.Parent = page
    
    local pagePadding = Instance.new("UIPadding")
    pagePadding.PaddingTop = UDim.new(0, 5)
    pagePadding.PaddingBottom = UDim.new(0, 5)
    pagePadding.PaddingLeft = UDim.new(0, 5)
    pagePadding.PaddingRight = UDim.new(0, 5)
    pagePadding.Parent = page
    
    local TabObj = {
        Button = tabButton,
        Page = page,
        Sections = {},
        Active = false
    }
    
    local function blend(base, accent, alpha)
        return base:Lerp(accent, alpha)
    end
    
    local function applyState(instant)
        local info = TweenInfo.new(instant and 0 or 0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
        local targetBg = TabObj.Active and blend(ThemeManager.Theme.SectionBackground, ThemeManager.Theme.Accent, 0.25) or ThemeManager.Theme.SectionBackground
        local targetTransparency = TabObj.Active and 0.8 or 1
        Utility:Tween(tabButton, info, {
            BackgroundTransparency = targetTransparency,
            BackgroundColor3 = targetBg
        })
        Utility:Tween(tabLabel, info, {
            TextColor3 = TabObj.Active and ThemeManager.Theme.Text or ThemeManager.Theme.SubText
        })
        if iconImage then
            Utility:Tween(iconImage, info, {
                ImageColor3 = TabObj.Active and ThemeManager.Theme.Text or ThemeManager.Theme.SubText
            })
        end
        Utility:Tween(indicator, info, {
            BackgroundTransparency = TabObj.Active and 0 or 1
        })
        tabStroke.Color = ThemeManager.Theme.Outline
        tabGradient.Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, ThemeManager.Theme.SectionBackground),
            ColorSequenceKeypoint.new(1, ThemeManager.Theme.SectionBackground:Lerp(ThemeManager.Theme.Background, 0.3))
        })
    end
    
    function TabObj:Activate()
        -- Deactivate others
        for _, t in pairs(window.Tabs) do
            t:Deactivate()
        end
        
        TabObj.Active = true
        
        -- Visual Active State
        applyState(false)
        
        -- Show Page
        page.Visible = true
        -- Optional: Add Layout/FadeIn manually if needed, but avoid CanvasTransparency for safety
    end
    
    function TabObj:Deactivate()
        TabObj.Active = false
        
        applyState(false)
        
        page.Visible = false
    end
    
    tabButton.MouseButton1Click:Connect(function()
        TabObj:Activate()
    end)
    
    tabButton.MouseEnter:Connect(function()
        if not TabObj.Active then
            Utility:Tween(tabLabel, TweenInfo.new(0.2), {TextColor3 = ThemeManager.Theme.Text})
            Utility:Tween(tabButton, TweenInfo.new(0.2), {
                BackgroundTransparency = 0.93,
                BackgroundColor3 = ThemeManager.Theme.SectionBackground:Lerp(ThemeManager.Theme.Accent, 0.15)
            })
        end
    end)
    
    tabButton.MouseLeave:Connect(function()
        if not TabObj.Active then
            Utility:Tween(tabLabel, TweenInfo.new(0.2), {TextColor3 = ThemeManager.Theme.SubText})
            Utility:Tween(tabButton, TweenInfo.new(0.2), {
                BackgroundTransparency = 1,
                BackgroundColor3 = ThemeManager.Theme.SectionBackground
            })
        end
    end)
    
    ThemeManager.ThemeUpdate.Event:Connect(function()
        indicator.BackgroundColor3 = ThemeManager.Theme.Accent
        page.ScrollBarImageColor3 = ThemeManager.Theme.Accent
        tabStroke.Color = ThemeManager.Theme.Outline
        applyState(true)
    end)
    
    table.insert(window.Tabs, TabObj)
    
    if #window.Tabs == 1 then
        TabObj:Activate()
    end
    
    function TabObj:AddSection(title)
        return SectionModule.new(title, TabObj)
    end
    
    return TabObj
end

function Tab.FromSchema(window, schema, actionResolver)
    local tab = Tab.new(schema.Name or schema.Title or "Tab", schema.Icon, window)
    if schema.Sections then
        for _, sectionSchema in ipairs(schema.Sections) do
            SectionModule.FromSchema(tab, sectionSchema, actionResolver)
        end
    end
    return tab
end


        return Tab
    end
}

    return LoadModule("Library")
end

-- --- EXAMPLE USAGE ---


local Library = LibraryBundle()
local Loader = Library.Loader
local Compatibility = Library.Compatibility

Loader:Start(function(report)
    if report and not report.FileIO then
        warn("This script requires FileIO support for Configs.")
    end
    local ActionBinder = Library.ActionBinder
    
    local Window = Library.Window.new({
        Title = "Premium Hub",
        Author = "ScriptUser",
        Folder = "PremiumHub"
    })
    
    local configFolder = (Window.Options and (Window.Options.Folder or Window.Options.Title)) or "PremiumHub"
    local configKey = configFolder .. "_Config"
    
    --// Layout helpers -----------------------------------------------------------
    local function wrapAction(handler)
        return ActionBinder:Resolve(handler)
    end
    
    local function registerAction(name, callback)
        ActionBinder:Register(name, callback)
    end
    
    local function captureLayout()
        local layout = {}
        if Library.Watermark and Library.Watermark.GetPosition then
            layout.Watermark = Library.Watermark:GetPosition()
        end
        if Library.KeybindList and Library.KeybindList.GetPosition then
            layout.KeybindList = Library.KeybindList:GetPosition()
        end
        return layout
    end
    
    local function applyLayout(data)
        if not data then return end
        if data.Watermark and Library.Watermark and Library.Watermark.SetPosition then
            Library.Watermark:SetPosition(data.Watermark)
        end
        if data.KeybindList and Library.KeybindList and Library.KeybindList.SetPosition then
            Library.KeybindList:SetPosition(data.KeybindList)
        end
    end
    
    local function themeSnapshot()
        local copy = {}
        for key, value in pairs(Library.ThemeManager.Theme) do
            copy[key] = value
        end
        return copy
    end
    
    --// Main Tab -----------------------------------------------------------------
    local function addScriptedButton(section, props)
        section:AddButton({
            Text = props.Text,
            Callback = wrapAction(props.Action or props.Callback)
        })
    end
    
    local function addScriptedToggle(section, props)
        section:AddToggle({
            Text = props.Text,
            Default = props.Default or false,
            Callback = wrapAction(props.Action or props.Callback)
        })
    end
    
    local function addScriptedSlider(section, props)
        section:AddSlider({
            Text = props.Text,
            Min = props.Min or 0,
            Max = props.Max or 100,
            Default = props.Default or props.Min or 0,
            Callback = wrapAction(props.Action or props.Callback)
        })
    end
    
    local function buildMainTab(window)
        local tab = window:AddTab("Main", "rbxassetid://6031763426")
        local combat = tab:AddSection("Combat")
        
        addScriptedButton(combat, {
            Text = "Kill Aura",
            Action = "KillAura"
        })
        
        addScriptedToggle(combat, {
            Text = "Auto Farm",
            Action = "AutoFarmToggle"
        })
        
        addScriptedSlider(combat, {
            Text = "WalkSpeed",
            Min = 16,
            Max = 100,
            Default = 16,
            Action = "WalkSpeed"
        })
        
        local visuals = tab:AddSection("Visuals")
        visuals:AddColorPicker({
            Text = "ESP Color",
            Default = Color3.fromRGB(255, 0, 0),
            Callback = function(color)
                print("New Color:", color)
            end
        })
    end
    
    --// Theme + Config -----------------------------------------------------------
    local function buildThemeSection(section)
        local currentTheme = Library.ThemeManager.Theme
        
        section:AddDropdown({
            Text = "Theme Presets",
            Options = {"Default", "Ocean", "Midnight", "Forest", "Crimson", "Neon", "Sunset", "Sakura", "Royal"},
            Default = "Default",
            Callback = function(val)
                Library.ThemeManager:ApplyPreset(val)
            end
        })
        
        local function addThemeColorPicker(label, key)
            section:AddColorPicker({
                Text = label,
                Default = currentTheme[key],
                Callback = function(color)
                    Library.ThemeManager:SetTheme({ [key] = color })
                end
            })
        end
        
        addThemeColorPicker("Accent Color", "Accent")
        addThemeColorPicker("Background Color", "Background")
        addThemeColorPicker("Panel Color", "SectionBackground")
        addThemeColorPicker("Outline Color", "Outline")
        addThemeColorPicker("Text Color", "Text")
        addThemeColorPicker("Subtext Color", "SubText")
        
        section:AddSlider({
            Text = "Animation Speed",
            Min = 0,
            Max = 20,
            Default = 4,
            Callback = function(val)
                Library.ThemeManager.AnimationSpeed = val / 10
            end
        })
        
        section:AddToggle({
            Text = "Rainbow Mode",
            Default = false,
            Callback = function(val)
                if val then
                    Library.ThemeManager:StartRainbow()
                end
            end
        })
    end
    
    local function buildConfigSection(section)
        section:AddKeybind({
            Text = "Toggle UI",
            Default = Enum.KeyCode.K,
            Callback = function()
                Window:Toggle(not Window.IsOpen)
            end
        })
        
        section:AddButton({
            Text = "Unload UI",
            Callback = function()
                Window:Toggle(false)
                Library.Notifications:Notify({Title = "Unloading", Content = "Cleaning up UI...", Duration = 1})
                task.delay(1, function()
                    if Window.Gui then Window.Gui:Destroy() end
                end)
            end
        })
        
        section:AddButton({
            Text = "Save Config",
            Callback = function()
                local layoutSuccess, layoutErr = Library.SaveManager:SaveLayout(configFolder, captureLayout())
                local configSuccess, configErr = Library.SaveManager:Save(configKey, {
                    Theme = themeSnapshot(),
                    Timestamp = os.time()
                })
                
                if layoutSuccess and configSuccess then
                    Library.Notifications:Notify({Title = "Config", Content = "Settings & layout saved.", Duration = 3})
                else
                    local message = layoutErr or configErr or "Unknown error"
                    Library.Notifications:Notify({Title = "Config", Content = "Save failed: " .. message, Duration = 5})
                end
            end
        })
        
        section:AddButton({
            Text = "Load Config",
            Callback = function()
                local layout = Library.SaveManager:LoadLayout(configFolder)
                if layout then
                    applyLayout(layout)
                end
                
                local data = Library.SaveManager:Load(configKey)
                if data and data.Theme then
                    Library.ThemeManager:SetTheme(data.Theme)
                end
                
                Library.Notifications:Notify({Title = "Config", Content = "Applied saved configuration.", Duration = 3})
            end
        })
    end
    
    --// Compatibility ------------------------------------------------------------
    local function buildCompatibilitySection(section)
        local card = Instance.new("Frame")
        card.Name = "CompatibilityCard"
        card.AutomaticSize = Enum.AutomaticSize.Y
        card.Size = UDim2.new(1, -10, 0, 60)
        card.BackgroundTransparency = 0.35
        card.Parent = section.Container
        
        local corner = Instance.new("UICorner")
        corner.CornerRadius = UDim.new(0, 6)
        corner.Parent = card
        
        local stroke = Instance.new("UIStroke")
        stroke.Thickness = 1
        stroke.Parent = card
        
        local padding = Instance.new("UIPadding")
        padding.PaddingTop = UDim.new(0, 10)
        padding.PaddingBottom = UDim.new(0, 10)
        padding.PaddingLeft = UDim.new(0, 12)
        padding.PaddingRight = UDim.new(0, 12)
        padding.Parent = card
        
        local label = Instance.new("TextLabel")
        label.BackgroundTransparency = 1
        label.Size = UDim2.new(1, 0, 0, 0)
        label.AutomaticSize = Enum.AutomaticSize.Y
        label.TextWrapped = true
        label.RichText = true
        label.Font = Library.ThemeManager.Theme.Font
        label.TextSize = 13
        label.TextXAlignment = Enum.TextXAlignment.Left
        label.Parent = card
        
        local function applyTheme()
            local theme = Library.ThemeManager.Theme
            card.BackgroundColor3 = theme.SectionBackground
            stroke.Color = theme.Outline
            label.TextColor3 = theme.Text
        end
        applyTheme()
        Library.ThemeManager.ThemeUpdate.Event:Connect(applyTheme)
        
        local function renderCompatibility(data)
            local lines = Library.Compatibility:GetReportLines(data)
            label.Text = table.concat(lines, "\n")
        end
        
        section:AddButton({
            Text = "Re-run Compatibility Tests",
            Callback = function()
                local latest = Library.Compatibility:Check()
                renderCompatibility(latest)
                Library.Notifications:Notify({Title = "Compatibility", Content = "Tests re-ran successfully.", Duration = 3})
            end
        })
        
        section:AddButton({
            Text = "Run sUNC Suite",
            Callback = function()
                Library.Notifications:Notify({Title = "sUNC", Content = "Attempting to fetch suite...", Duration = 3})
                task.spawn(function()
                    local success, source = Library.Compatibility:RunSUNC()
                    if success then
                        Library.Notifications:Notify({Title = "sUNC", Content = "External suite executed.", Duration = 4})
                    else
                        Library.Notifications:Notify({Title = "sUNC", Content = source or "No sources configured.", Duration = 5})
                    end
                end)
            end
        })
        
        -- Initial render
        local report = Library.Compatibility:Check()
        renderCompatibility(report)
    end
    
    --// Settings Tab -------------------------------------------------------------
    local function buildSettingsTab(window)
        local tab = window:AddTab("Settings", "rbxassetid://6031280882")
        local config = tab:AddSection("Configuration")
        local theme = tab:AddSection("Theme")
        local compatibility = tab:AddSection("Compatibility")
        
        buildConfigSection(config)
        buildThemeSection(theme)
        buildCompatibilitySection(compatibility)
    end
    
    local MetadataTabs = {
        {
            Name = "Automation",
            Icon = "rbxassetid://6034789973",
            Sections = {
                {
                    Title = "Farming",
                    Elements = {
                        {Type = "Toggle", Text = "Auto Farm", Action = "AutoFarmToggle"},
                        {Type = "Slider", Text = "Farm Radius", Min = 25, Max = 200, Default = 75, Action = "SetFarmRadius"},
                        {Type = "Button", Text = "Start Macro", Action = "StartMacro"}
                    }
                },
                {
                    Title = "Teleporters",
                    Elements = {
                        {Type = "Dropdown", Text = "Teleport Target", Options = {"Base", "Spawn", "Boss"}, Default = "Base", Action = "TeleportTo"},
                        {Type = "Button", Text = "Save Location", Action = "SaveLocation"}
                    }
                }
            }
        },
        {
            Name = "Scripts",
            Icon = "rbxassetid://6031265976",
            Sections = {
                {
                    Title = "Executors",
                    Elements = {
                        {Type = "TextBox", Text = "Execute Script", Placeholder = "paste script body", Action = "ExecuteScript"},
                        {Type = "Button", Text = "Clear Output", Action = "ClearConsole"}
                    }
                },
                {
                    Title = "Visuals",
                    Elements = {
                        {Type = "ColorPicker", Text = "Glow Accent", Action = "SetGlowAccent"}
                    }
                }
            }
        }
    }
    
    --// Entry point --------------------------------------------------------------
    buildMainTab(Window)
    buildSettingsTab(Window)
    for _, schema in ipairs(MetadataTabs) do
        Window:AddTabFromSchema(schema)
    end
    
    -- Demo actions ---------------------------------------------------------------
    registerAction("KillAura", function()
        Library.Notifications:Notify({Title = "Success", Content = "Enabled Kill Aura", Duration = 2})
    end)
    
    registerAction("AutoFarmToggle", function(isEnabled)
        print("Auto Farm:", isEnabled)
    end)
    
    registerAction("WalkSpeed", function(value)
        local character = game.Players.LocalPlayer.Character
        if character then
            character.Humanoid.WalkSpeed = value
        end
    end)
    
    registerAction("SetFarmRadius", function(radius)
        print("[Automation] Farm radius set to:", radius)
    end)
    
    registerAction("StartMacro", function()
        Library.Notifications:Notify({Title = "Macro", Content = "Macro started!", Duration = 2})
    end)
    
    registerAction("TeleportTo", function(target)
        print("[Teleport] Jumping to:", target)
    end)
    
    registerAction("SaveLocation", function()
        Library.Notifications:Notify({Title = "Teleport", Content = "Saved current location.", Duration = 2})
    end)
    
    registerAction("ExecuteScript", function(source)
        if not source or source == "" then
            Library.Notifications:Notify({Title = "Executor", Content = "Paste a script first.", Duration = 3})
            return
        end
        local fn, err = loadstring(source)
        if not fn then
            Library.Notifications:Notify({Title = "Executor", Content = err, Duration = 4})
            return
        end
        fn()
    end)
    
    registerAction("ClearConsole", function()
        for _ = 1, 5 do
            print("")
        end
        Library.Notifications:Notify({Title = "Console", Content = "Output cleared.", Duration = 2})
    end)
    
    registerAction("SetGlowAccent", function(color)
        if typeof(color) == "Color3" then
            Library.ThemeManager:SetTheme({ Accent = color })
        end
    end)

    Library.Notifications:Init(Window.Gui)
    
    -- Show Compatibility Report
    if report and not report.UNC then
        Library.Notifications:Notify({Title = "Warning", Content = "Your executor does not support UNC standard.", Duration = 10})
    end
end)
