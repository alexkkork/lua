local Window = {}
local CoreGui = game:GetService("CoreGui")
local Players = game:GetService("Players")
local Utility = require(script.Parent.Parent.Core.Utility)
local ThemeManager = require(script.Parent.Parent.Core.ThemeManager)
local Acrylic = require(script.Parent.Parent.Core.Acrylic)
local Particles = require(script.Parent.Parent.Core.Particles)
local SearchFeature = require(script.Parent.Parent.Features.Search)
local Watermark = require(script.Parent.Parent.Features.Watermark)
local KeybindList = require(script.Parent.Parent.Features.KeybindList)
local SaveManager = require(script.Parent.Parent.Core.SaveManager)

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

local function getAmbientLevel()
    local opacity = ThemeManager.Theme.AmbientOpacity
    if typeof(opacity) ~= "number" then
        opacity = 0.25
    end
    return math.clamp(opacity, 0, 1)
end

local function getAmbientTransparency()
    return 1 - getAmbientLevel()
end

function Window.new(options)
    options = options or {}
    local title = options.Title or "Premium Hub"
    local author = options.Author or "User"
    
    if CoreGui:FindFirstChild(title) then
        CoreGui[title]:Destroy()
    end
    
    SaveManager:Init(options.Folder or title)
    local isOpen = true
    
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
    ambient.BackgroundTransparency = getAmbientTransparency()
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
        local level = getAmbientLevel()
        local shouldShow = isOpen and level > 0
        ambient.Visible = shouldShow
        if not shouldShow then
            return
        end
        ambientGradient.Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, Darken(ThemeManager.Theme.Background, 0.25)),
            ColorSequenceKeypoint.new(1, Lighten(ThemeManager.Theme.Background, 0.15))
        })
        vignette.ImageColor3 = Darken(ThemeManager.Theme.Background, 0.4)
        ambient.BackgroundTransparency = 1 - level
        if glowOrb then
            glowOrb.Visible = level > 0
            glowOrb.ImageTransparency = math.clamp(1 - (level * 0.85), 0, 1)
        end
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
        Ambient = ambient,
        TabContainer = tabContainer,
        PageContainer = pageContainer,
        Tabs = {},
        Options = options,
        IsOpen = true
    }
    
    function WindowObj:Toggle(state)
        if state == nil then
            state = not isOpen
        end
        if state == isOpen then return end
        isOpen = state
        WindowObj.IsOpen = isOpen
        updateAmbient()
        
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
    
    local TabModule = require(script.Parent.Tab)
    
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
