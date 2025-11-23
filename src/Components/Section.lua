local Section = {}
local ThemeManager = require(script.Parent.Parent.Core.ThemeManager)
local Utility = require(script.Parent.Parent.Core.Utility)
local ActionBinder = require(script.Parent.Parent.Core.ActionBinder)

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
        return require(script.Parent.Elements.Button).new(options, SectionObj)
    end
    
    function SectionObj:AddToggle(options)
        return require(script.Parent.Elements.Toggle).new(options, SectionObj)
    end

    function SectionObj:AddSlider(options)
        return require(script.Parent.Elements.Slider).new(options, SectionObj)
    end
    
    function SectionObj:AddDropdown(options)
        return require(script.Parent.Elements.Dropdown).new(options, SectionObj)
    end

    function SectionObj:AddColorPicker(options)
        return require(script.Parent.Elements.ColorPicker).new(options, SectionObj)
    end

    function SectionObj:AddKeybind(options)
        return require(script.Parent.Elements.Keybind).new(options, SectionObj)
    end
    
    function SectionObj:AddTextBox(options)
        return require(script.Parent.Elements.TextBox).new(options, SectionObj)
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

