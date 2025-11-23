local Library = LibraryBundle()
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
    
    section:AddSlider({
        Text = "Ambient Overlay",
        Min = 0,
        Max = 100,
        Default = math.floor((currentTheme.AmbientOpacity or 0) * 100),
        Callback = function(val)
            Library.ThemeManager:SetTheme({ AmbientOpacity = val / 100 })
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
