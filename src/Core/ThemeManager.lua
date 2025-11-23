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
    AmbientOpacity = 0,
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
        SubText = Color3.fromRGB(170, 170, 170),
        AmbientOpacity = 0
    },
    Ocean = {
        Accent = Color3.fromRGB(0, 214, 255),
        Background = Color3.fromRGB(5, 16, 24),
        SectionBackground = Color3.fromRGB(13, 32, 48),
        Hover = Color3.fromRGB(20, 40, 60),
        Outline = Color3.fromRGB(0, 170, 200),
        Text = Color3.fromRGB(215, 242, 255),
        SubText = Color3.fromRGB(140, 185, 210),
        AmbientOpacity = 0
    },
    Midnight = {
        Accent = Color3.fromRGB(170, 120, 255),
        Background = Color3.fromRGB(8, 8, 16),
        SectionBackground = Color3.fromRGB(18, 16, 28),
        Hover = Color3.fromRGB(28, 22, 45),
        Outline = Color3.fromRGB(90, 70, 140),
        Text = Color3.fromRGB(240, 230, 255),
        SubText = Color3.fromRGB(180, 170, 210),
        AmbientOpacity = 0
    },
    Forest = {
        Accent = Color3.fromRGB(65, 220, 130),
        Background = Color3.fromRGB(10, 20, 12),
        SectionBackground = Color3.fromRGB(20, 35, 22),
        Hover = Color3.fromRGB(28, 46, 30),
        Outline = Color3.fromRGB(70, 120, 75),
        Text = Color3.fromRGB(230, 245, 230),
        SubText = Color3.fromRGB(170, 205, 170),
        AmbientOpacity = 0
    },
    Crimson = {
        Accent = Color3.fromRGB(255, 70, 70),
        Background = Color3.fromRGB(28, 8, 8),
        SectionBackground = Color3.fromRGB(44, 14, 14),
        Hover = Color3.fromRGB(60, 20, 20),
        Outline = Color3.fromRGB(150, 50, 50),
        Text = Color3.fromRGB(255, 235, 235),
        SubText = Color3.fromRGB(210, 150, 150),
        AmbientOpacity = 0
    },
    Neon = {
        Accent = Color3.fromRGB(255, 0, 255),
        Background = Color3.fromRGB(5, 5, 10),
        SectionBackground = Color3.fromRGB(15, 15, 30),
        Hover = Color3.fromRGB(35, 0, 45),
        Outline = Color3.fromRGB(255, 0, 200),
        Text = Color3.fromRGB(255, 240, 255),
        SubText = Color3.fromRGB(200, 160, 210),
        AmbientOpacity = 0
    },
    Sunset = {
        Accent = Color3.fromRGB(255, 170, 70),
        Background = Color3.fromRGB(20, 10, 8),
        SectionBackground = Color3.fromRGB(40, 18, 12),
        Hover = Color3.fromRGB(60, 24, 16),
        Outline = Color3.fromRGB(255, 120, 80),
        Text = Color3.fromRGB(255, 235, 220),
        SubText = Color3.fromRGB(220, 180, 150),
        AmbientOpacity = 0
    },
    Sakura = {
        Accent = Color3.fromRGB(255, 120, 170),
        Background = Color3.fromRGB(16, 6, 12),
        SectionBackground = Color3.fromRGB(30, 12, 24),
        Hover = Color3.fromRGB(40, 16, 30),
        Outline = Color3.fromRGB(255, 150, 200),
        Text = Color3.fromRGB(255, 240, 245),
        SubText = Color3.fromRGB(220, 170, 190),
        AmbientOpacity = 0
    },
    Royal = {
        Accent = Color3.fromRGB(110, 160, 255),
        Background = Color3.fromRGB(10, 12, 20),
        SectionBackground = Color3.fromRGB(18, 22, 34),
        Hover = Color3.fromRGB(24, 30, 45),
        Outline = Color3.fromRGB(60, 90, 150),
        Text = Color3.fromRGB(235, 240, 255),
        SubText = Color3.fromRGB(170, 190, 230),
        AmbientOpacity = 0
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
