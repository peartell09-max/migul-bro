--[[
    MIGUL PRO – Bounty Hunter (Blox Fruits • Delta VNG Mobile)
    Phong cách iOS • Hỗ trợ Sáng/Tối • Kéo thả • Logo 48x48px (0.25s)
]]

local Players           = game:GetService("Players")
local RunService        = game:GetService("RunService")
local UserInputService  = game:GetService("UserInputService")
local TweenService      = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local VirtualInputManager = game:GetService("VirtualInputManager")

local LP     = Players.LocalPlayer
local Camera = workspace.CurrentCamera

local FOV_PALETTE = {
    { Name = "Xanh dương", Color = Color3.fromRGB(10, 132, 255) },
    { Name = "Đỏ",         Color = Color3.fromRGB(255, 69, 58)  },
    { Name = "Xanh ngọc",  Color = Color3.fromRGB(48, 209, 178) },
    { Name = "Tím",        Color = Color3.fromRGB(150, 95, 255) },
    { Name = "Vàng",       Color = Color3.fromRGB(255, 204, 0)  },
}

local DefaultConfig = {
    -- ESP
    ESP_Enabled  = false,
    ESP_Name     = true,
    ESP_Level    = true,
    ESP_Bounty   = true,
    ESP_Health   = true,
    ESP_Distance = true,
    ESP_Box      = true,
    ESP_Line     = false,
    ESP_Counter  = true,

    -- AIM
    Aim_Enabled  = false,
    Aim_Melee    = true,
    Aim_Sword    = true,
    Aim_Fruit    = true,
    Aim_Gun      = true,
    Aim_Lock     = true,
    FOV_Visible  = false,
    FOV_Radius   = 130,
    FOV_ColorIdx = 1,

    -- MOVE
    Move_Enabled   = false,
    Move_WalkSpeed = 16,
    Move_JumpPower = 50,

    -- AUTO
    Auto_Ken  = false,
    Auto_Buso = false,
    Auto_V4   = false,

    -- SETTINGS
    DarkMode         = false,
    MenuScale        = 1.0,
    MenuTransparency = 0.04,
}

local Config = {}
for k, v in pairs(DefaultConfig) do
    Config[k] = v
end

local Themes = {
    Light = {
        Bg        = Color3.fromRGB(242, 244, 248),
        Sidebar   = Color3.fromRGB(255, 255, 255),
        Card      = Color3.fromRGB(255, 255, 255),
        Text      = Color3.fromRGB(24, 28, 36),
        SubText   = Color3.fromRGB(112, 120, 136),
        Accent    = Color3.fromRGB(10, 132, 255),
        OnColor   = Color3.fromRGB(52, 199, 89),
        OffColor  = Color3.fromRGB(209, 213, 222),
        Border    = Color3.fromRGB(218, 223, 232),
    },
    Dark = {
        Bg        = Color3.fromRGB(20, 23, 29),
        Sidebar   = Color3.fromRGB(27, 31, 38),
        Card      = Color3.fromRGB(35, 40, 49),
        Text      = Color3.fromRGB(244, 246, 250),
        SubText   = Color3.fromRGB(148, 156, 172),
        Accent    = Color3.fromRGB(10, 132, 255),
        OnColor   = Color3.fromRGB(48, 209, 88),
        OffColor  = Color3.fromRGB(64, 70, 84),
        Border    = Color3.fromRGB(52, 58, 72),
    },
}

local function Theme()
    return Config.DarkMode and Themes.Dark or Themes.Light
end

local function CurrentFOVColor()
    local item = FOV_PALETTE[Config.FOV_ColorIdx] or FOV_PALETTE[1]
    return item.Color, item.Name
end

-- Tìm nơi gắn GUI an toàn trên Delta VNG
local function ResolveGuiRoot()
    local ok, hg = pcall(function() return gethui and gethui() end)
    if ok and typeof(hg) == "Instance" then return hg end

    ok, cg = pcall(function() return game:GetService("CoreGui") end)
    if ok and typeof(cg) == "Instance" then return cg end

    return LP:WaitForChild("PlayerGui")
end

local GuiRoot = ResolveGuiRoot()
for _, obj in ipairs(GuiRoot:GetChildren()) do
    if obj.Name == "MigulProBountyUI" then
        pcall(function() obj:Destroy() end)
    end
end

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "MigulProBountyUI"
ScreenGui.ResetOnSpawn = false
ScreenGui.IgnoreGuiInset = true
ScreenGui.DisplayOrder = 9999
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.Parent = GuiRoot

local function AddCorner(inst, pxOrScale)
    local c = Instance.new("UICorner")
    if typeof(pxOrScale) == "UDim" then
        c.CornerRadius = pxOrScale
    else
        c.CornerRadius = UDim.new(0, pxOrScale or 12)
    end
    c.Parent = inst
    return c
end

local function AddStroke(inst, color, thickness, trans)
    local s = Instance.new("UIStroke")
    s.Color = color
    s.Thickness = thickness or 1.2
    s.Transparency = trans or 0.25
    s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    s.Parent = inst
    return s
end

-- Hàm kéo thả hỗ trợ cả Touch và Mouse
local function EnableDrag(target, handle)
    handle = handle or target
    local dragging = false
    local startInputPos = Vector2.zero
    local startFramePos = target.Position
    local movedFar = false

    handle.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            movedFar = false
            startInputPos = Vector2.new(input.Position.X, input.Position.Y)
            startFramePos = target.Position
        end
    end)

    UserInputService.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            local cur = Vector2.new(input.Position.X, input.Position.Y)
            local delta = cur - startInputPos
            if delta.Magnitude > 5 then
                movedFar = true
            end
            target.Position = UDim2.new(
                startFramePos.X.Scale,
                startFramePos.X.Offset + delta.X,
                startFramePos.Y.Scale,
                startFramePos.Y.Offset + delta.Y
            )
        end
    end)

    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end)

    return function()
        return movedFar
    end
end

-- ==========================================================
--  LOGO THU NHỎ (48 x 48 px)
-- ==========================================================
local MiniLogo = Instance.new("TextButton")
MiniLogo.Name = "MigulMiniLogo"
MiniLogo.Size = UDim2.fromOffset(48, 48)
MiniLogo.Position = UDim2.new(0.08, 0, 0.25, 0)
MiniLogo.BackgroundColor3 = Color3.fromRGB(11, 22, 40)
MiniLogo.BackgroundTransparency = 0
MiniLogo.Text = "migul"
MiniLogo.Font = Enum.Font.GothamBoldItalic
MiniLogo.TextSize = 13
MiniLogo.TextColor3 = Color3.fromRGB(255, 255, 255)
MiniLogo.AutoButtonColor = false
MiniLogo.Visible = false
MiniLogo.ZIndex = 20
MiniLogo.Parent = ScreenGui

AddCorner(MiniLogo, UDim.new(1, 0))
local MiniLogoStroke = AddStroke(MiniLogo, Color3.fromRGB(110, 180, 255), 1.8, 0.15)
local MiniLogoScale = Instance.new("UIScale")
MiniLogoScale.Scale = 1
MiniLogoScale.Parent = MiniLogo

local wasLogoDragged = EnableDrag(MiniLogo, MiniLogo)

-- ==========================================================
--  KHUNG MENU CHÍNH (PHONG CÁCH iOS)
-- ==========================================================
local MENU_W, MENU_H = 368, 256

local MainFrame = Instance.new("Frame")
MainFrame.Name = "MainFrame"
MainFrame.Size = UDim2.fromOffset(MENU_W, MENU_H)
MainFrame.Position = UDim2.new(0.5, -MENU_W / 2, 0.5, -MENU_H / 2)
MainFrame.BackgroundColor3 = Theme().Bg
MainFrame.BackgroundTransparency = Config.MenuTransparency
MainFrame.BorderSizePixel = 0
MainFrame.Active = true
MainFrame.Visible = true
MainFrame.ZIndex = 10
MainFrame.Parent = ScreenGui

AddCorner(MainFrame, 18)
local MainStroke = AddStroke(MainFrame, Theme().Border, 1.3, 0.2)

local MenuScaleObj = Instance.new("UIScale")
MenuScaleObj.Scale = Config.MenuScale
MenuScaleObj.Parent = MainFrame

-- Thanh tiêu đề
local Header = Instance.new("Frame")
Header.Name = "Header"
Header.Size = UDim2.new(1, 0, 0, 42)
Header.Position = UDim2.fromOffset(0, 0)
Header.BackgroundColor3 = Theme().Sidebar
Header.BackgroundTransparency = 0.15
Header.BorderSizePixel = 0
Header.ZIndex = 12
Header.Parent = MainFrame
AddCorner(Header, 18)
EnableDrag(MainFrame, Header)

local TitleLbl = Instance.new("TextLabel")
TitleLbl.Size = UDim2.new(0, 140, 0, 18)
TitleLbl.Position = UDim2.fromOffset(14, 5)
TitleLbl.BackgroundTransparency = 1
TitleLbl.Text = "migul pro"
TitleLbl.Font = Enum.Font.GothamBoldItalic
TitleLbl.TextSize = 15
TitleLbl.TextColor3 = Theme().Text
TitleLbl.TextXAlignment = Enum.TextXAlignment.Left
TitleLbl.ZIndex = 13
TitleLbl.Parent = Header

local SubLbl = Instance.new("TextLabel")
SubLbl.Size = UDim2.new(0, 190, 0, 14)
SubLbl.Position = UDim2.fromOffset(14, 23)
SubLbl.BackgroundTransparency = 1
SubLbl.Text = "BOUNTY HUNTER • V1.2"
SubLbl.Font = Enum.Font.GothamBold
SubLbl.TextSize = 9.5
SubLbl.TextColor3 = Theme().Accent
SubLbl.TextXAlignment = Enum.TextXAlignment.Left
SubLbl.ZIndex = 13
SubLbl.Parent = Header

local MinBtn = Instance.new("TextButton")
MinBtn.Name = "MinimizeBtn"
MinBtn.Size = UDim2.fromOffset(26, 26)
MinBtn.Position = UDim2.new(1, -38, 0, 8)
MinBtn.BackgroundColor3 = Theme().Card
MinBtn.BackgroundTransparency = 0
MinBtn.Text = "−"
MinBtn.Font = Enum.Font.GothamBold
MinBtn.TextSize = 16
MinBtn.TextColor3 = Theme().Text
MinBtn.AutoButtonColor = false
MinBtn.ZIndex = 14
MinBtn.Parent = Header
AddCorner(MinBtn, UDim.new(1, 0))
local MinBtnStroke = AddStroke(MinBtn, Theme().Border, 1, 0.25)

-- Hiệu ứng thu nhỏ & mở rộng trong 0.25 giây
local isAnimating = false

MinBtn.MouseButton1Click:Connect(function()
    if isAnimating then return end
    isAnimating = true

    local tOut = TweenService:Create(MenuScaleObj, TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
        Scale = 0.01
    })
    tOut:Play()
    tOut.Completed:Connect(function()
        MainFrame.Visible = false
        MenuScaleObj.Scale = Config.MenuScale

        MiniLogoScale.Scale = 0.01
        MiniLogo.Visible = true
        local tLogo = TweenService:Create(MiniLogoScale, TweenInfo.new(0.25, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
            Scale = 1
        })
        tLogo:Play()
        tLogo.Completed:Connect(function()
            isAnimating = false
        end)
    end)
end)

MiniLogo.MouseButton1Click:Connect(function()
    if isAnimating or wasLogoDragged() then return end
    isAnimating = true

    local tLogoOut = TweenService:Create(MiniLogoScale, TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
        Scale = 0.01
    })
    tLogoOut:Play()
    tLogoOut.Completed:Connect(function()
        MiniLogo.Visible = false
        MiniLogoScale.Scale = 1

        MenuScaleObj.Scale = 0.01
        MainFrame.Visible = true
        local tIn = TweenService:Create(MenuScaleObj, TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
            Scale = Config.MenuScale
        })
        tIn:Play()
        tIn.Completed:Connect(function()
            isAnimating = false
        end)
    end)
end)

-- Thanh biểu tượng chuyển tab bên trái
local Sidebar = Instance.new("Frame")
Sidebar.Name = "Sidebar"
Sidebar.Size = UDim2.new(0, 86, 1, -66)
Sidebar.Position = UDim2.fromOffset(10, 48)
Sidebar.BackgroundColor3 = Theme().Sidebar
Sidebar.BackgroundTransparency = 0.1
Sidebar.BorderSizePixel = 0
Sidebar.ZIndex = 12
Sidebar.Parent = MainFrame
AddCorner(Sidebar, 14)
local SidebarStroke = AddStroke(Sidebar, Theme().Border, 1, 0.25)

-- Khung nội dung bên phải
local ContentArea = Instance.new("Frame")
ContentArea.Name = "ContentArea"
ContentArea.Size = UDim2.new(1, -112, 1, -66)
ContentArea.Position = UDim2.fromOffset(102, 48)
ContentArea.BackgroundTransparency = 1
ContentArea.ZIndex = 12
ContentArea.Parent = MainFrame

-- Footer
local FooterLbl = Instance.new("TextLabel")
FooterLbl.Size = UDim2.new(1, 0, 0, 16)
FooterLbl.Position = UDim2.new(0, 0, 1, -18)
FooterLbl.BackgroundTransparency = 1
FooterLbl.Text = "MIGUL PRO • PREMIUM UI"
FooterLbl.Font = Enum.Font.GothamMedium
FooterLbl.TextSize = 9.5
FooterLbl.TextColor3 = Theme().SubText
FooterLbl.ZIndex = 13
FooterLbl.Parent = MainFrame

-- Hệ thống quản lý giao diện & cập nhật widget
local VisualSyncList = {}
local ActiveTabName = "ESP"
local TabPages = {}
local TabButtons = {}

local function SyncAllVisuals()
    local t = Theme()
    MainFrame.BackgroundColor3 = t.Bg
    MainFrame.BackgroundTransparency = Config.MenuTransparency
    MainStroke.Color = t.Border
    Header.BackgroundColor3 = t.Sidebar
    TitleLbl.TextColor3 = t.Text
    SubLbl.TextColor3 = t.Accent
    MinBtn.BackgroundColor3 = t.Card
    MinBtn.TextColor3 = t.Text
    MinBtnStroke.Color = t.Border
    Sidebar.BackgroundColor3 = t.Sidebar
    SidebarStroke.Color = t.Border
    FooterLbl.TextColor3 = t.SubText
    if not isAnimating then
        MenuScaleObj.Scale = Config.MenuScale
    end

    for name, page in pairs(TabPages) do
        page.Visible = (name == ActiveTabName)
        local btnInfo = TabButtons[name]
        if btnInfo then
            local selected = (name == ActiveTabName)
            btnInfo.Button.BackgroundColor3 = selected and t.Accent or t.Card
            btnInfo.Button.BackgroundTransparency = selected and 0 or 0.4
            btnInfo.Label.TextColor3 = selected and Color3.new(1, 1, 1) or t.Text
            btnInfo.Stroke.Color = selected and t.Accent or t.Border
        end
    end

    for _, fn in ipairs(VisualSyncList) do
        pcall(fn)
    end
end

local function SelectTab(name)
    ActiveTabName = name
    SyncAllVisuals()
end

local function CreateTab(name, icon, index)
    local btn = Instance.new("TextButton")
    btn.Name = "Tab_" .. name
    btn.Size = UDim2.new(1, -10, 0, 34)
    btn.Position = UDim2.fromOffset(5, 6 + (index - 1) * 39)
    btn.BackgroundColor3 = Theme().Card
    btn.BackgroundTransparency = 0.4
    btn.Text = icon .. " " .. name
    btn.Font = Enum.Font.GothamBold
    btn.TextSize = 11
    btn.TextColor3 = Theme().Text
    btn.AutoButtonColor = false
    btn.ZIndex = 13
    btn.Parent = Sidebar
    AddCorner(btn, 10)
    local st = AddStroke(btn, Theme().Border, 1, 0.3)

    local scroll = Instance.new("ScrollingFrame")
    scroll.Name = "Page_" .. name
    scroll.Size = UDim2.fromScale(1, 1)
    scroll.Position = UDim2.fromOffset(0, 0)
    scroll.BackgroundTransparency = 1
    scroll.BorderSizePixel = 0
    scroll.ScrollBarThickness = 3
    scroll.ScrollBarImageColor3 = Theme().Accent
    scroll.CanvasSize = UDim2.fromOffset(0, 300)
    scroll.Visible = false
    scroll.ZIndex = 13
    scroll.Parent = ContentArea

    TabPages[name] = scroll
    TabButtons[name] = { Button = btn, Label = scroll, Stroke = st }
    TabButtons[name].Label = btn

    btn.MouseButton1Click:Connect(function()
        SelectTab(name)
    end)

    table.insert(VisualSyncList, function()
        scroll.ScrollBarImageColor3 = Theme().Accent
    end)

    return scroll
end

local function SetCanvasHeight(scroll, totalHeight)
    scroll.CanvasSize = UDim2.fromOffset(0, math.max(totalHeight + 12, 180))
end

local function MakeSectionLabel(parent, text, yPos)
    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, -6, 0, 16)
    lbl.Position = UDim2.fromOffset(2, yPos)
    lbl.BackgroundTransparency = 1
    lbl.Text = string.upper(text)
    lbl.Font = Enum.Font.GothamBold
    lbl.TextSize = 9.5
    lbl.TextColor3 = Theme().SubText
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.ZIndex = 14
    lbl.Parent = parent

    table.insert(VisualSyncList, function()
        lbl.TextColor3 = Theme().SubText
    end)
end

local function MakeToggle(parent, text, yPos, getter, setter)
    local card = Instance.new("Frame")
    card.Size = UDim2.new(1, -6, 0, 34)
    card.Position = UDim2.fromOffset(2, yPos)
    card.BackgroundColor3 = Theme().Card
    card.BackgroundTransparency = 0
    card.BorderSizePixel = 0
    card.ZIndex = 14
    card.Parent = parent
    AddCorner(card, 11)
    local st = AddStroke(card, Theme().Border, 1, 0.25)

    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, -62, 1, 0)
    lbl.Position = UDim2.fromOffset(10, 0)
    lbl.BackgroundTransparency = 1
    lbl.Text = text
    lbl.Font = Enum.Font.GothamMedium
    lbl.TextSize = 11.5
    lbl.TextColor3 = Theme().Text
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.ZIndex = 15
    lbl.Parent = card

    local switch = Instance.new("TextButton")
    switch.Size = UDim2.fromOffset(40, 22)
    switch.Position = UDim2.new(1, -48, 0.5, -11)
    switch.BackgroundColor3 = getter() and Theme().OnColor or Theme().OffColor
    switch.Text = ""
    switch.AutoButtonColor = false
    switch.ZIndex = 15
    switch.Parent = card
    AddCorner(switch, UDim.new(1, 0))

    local knob = Instance.new("Frame")
    knob.Size = UDim2.fromOffset(18, 18)
    knob.Position = getter() and UDim2.new(1, -20, 0.5, -9) or UDim2.fromOffset(2, 2)
    knob.BackgroundColor3 = Color3.new(1, 1, 1)
    knob.BorderSizePixel = 0
    knob.ZIndex = 16
    knob.Parent = switch
    AddCorner(knob, UDim.new(1, 0))

    local function sync()
        local on = getter()
        card.BackgroundColor3 = Theme().Card
        st.Color = Theme().Border
        lbl.TextColor3 = Theme().Text
        switch.BackgroundColor3 = on and Theme().OnColor or Theme().OffColor
        TweenService:Create(knob, TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
            Position = on and UDim2.new(1, -20, 0.5, -9) or UDim2.fromOffset(2, 2)
        }):Play()
    end

    switch.MouseButton1Click:Connect(function()
        setter(not getter())
        sync()
    end)

    table.insert(VisualSyncList, sync)
end

local ActiveSliderApply = nil

local function MakeSlider(parent, text, yPos, minVal, maxVal, step, getter, setter, onAfterChange)
    local card = Instance.new("Frame")
    card.Size = UDim2.new(1, -6, 0, 44)
    card.Position = UDim2.fromOffset(2, yPos)
    card.BackgroundColor3 = Theme().Card
    card.BackgroundTransparency = 0
    card.BorderSizePixel = 0
    card.ZIndex = 14
    card.Parent = parent
    AddCorner(card, 11)
    local st = AddStroke(card, Theme().Border, 1, 0.25)

    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, -20, 0, 16)
    lbl.Position = UDim2.fromOffset(10, 4)
    lbl.BackgroundTransparency = 1
    lbl.Text = text .. ": " .. tostring(getter())
    lbl.Font = Enum.Font.GothamMedium
    lbl.TextSize = 11
    lbl.TextColor3 = Theme().Text
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.ZIndex = 15
    lbl.Parent = card

    local hitZone = Instance.new("TextButton")
    hitZone.Size = UDim2.new(1, -20, 0, 20)
    hitZone.Position = UDim2.fromOffset(10, 20)
    hitZone.BackgroundTransparency = 1
    hitZone.Text = ""
    hitZone.AutoButtonColor = false
    hitZone.ZIndex = 16
    hitZone.Parent = card

    local track = Instance.new("Frame")
    track.Size = UDim2.new(1, 0, 0, 6)
    track.Position = UDim2.new(0, 0, 0.5, -3)
    track.BackgroundColor3 = Theme().OffColor
    track.BorderSizePixel = 0
    track.ZIndex = 15
    track.Parent = hitZone
    AddCorner(track, 3)

    local fill = Instance.new("Frame")
    fill.Size = UDim2.fromScale(math.clamp((getter() - minVal) / math.max(maxVal - minVal, 0.001), 0, 1), 1)
    fill.BackgroundColor3 = Theme().Accent
    fill.BorderSizePixel = 0
    fill.ZIndex = 16
    fill.Parent = track
    AddCorner(fill, 3)

    local function sync()
        local val = getter()
        local pct = math.clamp((val - minVal) / math.max(maxVal - minVal, 0.001), 0, 1)
        card.BackgroundColor3 = Theme().Card
        st.Color = Theme().Border
        lbl.TextColor3 = Theme().Text
        track.BackgroundColor3 = Theme().OffColor
        fill.BackgroundColor3 = Theme().Accent
        fill.Size = UDim2.fromScale(pct, 1)
        if step < 1 then
            lbl.Text = string.format("%s: %.2f", text, val)
        else
            lbl.Text = string.format("%s: %d", text, math.floor(val + 0.5))
        end
    end

    local function applyPosX(x)
        local absX = track.AbsolutePosition.X
        local width = track.AbsoluteSize.X
        if width <= 0 then return end
        local pct = math.clamp((x - absX) / width, 0, 1)
        local raw = minVal + (maxVal - minVal) * pct
        local snapped = math.floor(raw / step + 0.5) * step
        snapped = math.clamp(snapped, minVal, maxVal)
        setter(snapped)
        sync()
        if onAfterChange then onAfterChange(snapped) end
    end

    hitZone.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            applyPosX(input.Position.X)
            ActiveSliderApply = applyPosX
        end
    end)

    table.insert(VisualSyncList, sync)
end

UserInputService.InputChanged:Connect(function(input)
    if ActiveSliderApply and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
        ActiveSliderApply(input.Position.X)
    end
end)

UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        ActiveSliderApply = nil
    end
end)

local function MakeActionButton(parent, text, yPos, onClick)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, -6, 0, 34)
    btn.Position = UDim2.fromOffset(2, yPos)
    btn.BackgroundColor3 = Theme().Accent
    btn.Text = text
    btn.Font = Enum.Font.GothamBold
    btn.TextSize = 11.5
    btn.TextColor3 = Color3.new(1, 1, 1)
    btn.AutoButtonColor = false
    btn.ZIndex = 15
    btn.Parent = parent
    AddCorner(btn, 11)

    btn.MouseButton1Click:Connect(onClick)
    table.insert(VisualSyncList, function()
        btn.BackgroundColor3 = Theme().Accent
    end)
    return btn
end

-- ==========================================================
--  TẠO CÁC TAB & TÍNH NĂNG
-- ==========================================================
local PageESP  = CreateTab("ESP",     "👁", 1)
local PageAIM  = CreateTab("AIM",     "🎯", 2)
local PageAUTO = CreateTab("AUTO",    "⚡", 3)
local PageSET  = CreateTab("CÀI ĐẶT", "⚙", 4)

-- Tab ESP
do
    local y = 2
    MakeSectionLabel(PageESP, "ĐỊNH VỊ", y); y = y + 20
    MakeToggle(PageESP, "Bật ESP",         y, function() return Config.ESP_Enabled  end, function(v) Config.ESP_Enabled  = v end); y = y + 39
    MakeToggle(PageESP, "Hiện tên",        y, function() return Config.ESP_Name     end, function(v) Config.ESP_Name     = v end); y = y + 39
    MakeToggle(PageESP, "Hiện Level",      y, function() return Config.ESP_Level    end, function(v) Config.ESP_Level    = v end); y = y + 39
    MakeToggle(PageESP, "Hiện Bounty",     y, function() return Config.ESP_Bounty   end, function(v) Config.ESP_Bounty   = v end); y = y + 39
    MakeToggle(PageESP, "Hiện máu",        y, function() return Config.ESP_Health   end, function(v) Config.ESP_Health   = v end); y = y + 39
    MakeToggle(PageESP, "Hiện khoảng cách",y, function() return Config.ESP_Distance end, function(v) Config.ESP_Distance = v end); y = y + 39
    MakeToggle(PageESP, "Khung đối thủ",   y, function() return Config.ESP_Box      end, function(v) Config.ESP_Box      = v end); y = y + 39
    MakeToggle(PageESP, "Đường định vị",   y, function() return Config.ESP_Line     end, function(v) Config.ESP_Line     = v end); y = y + 39
    MakeToggle(PageESP, "Đếm đối thủ",     y, function() return Config.ESP_Counter  end, function(v) Config.ESP_Counter  = v end); y = y + 39
    SetCanvasHeight(PageESP, y)
end

-- Tab AIM
local FOVRing
local FOVRingStroke

do
    local y = 2
    MakeSectionLabel(PageAIM, "HỖ TRỢ NGẮM", y); y = y + 20
    MakeToggle(PageAIM, "Bật Aim Skill",       y, function() return Config.Aim_Enabled end, function(v) Config.Aim_Enabled = v end); y = y + 39
    MakeToggle(PageAIM, "Aim võ (Melee)",      y, function() return Config.Aim_Melee   end, function(v) Config.Aim_Melee   = v end); y = y + 39
    MakeToggle(PageAIM, "Aim kiếm (Sword)",    y, function() return Config.Aim_Sword   end, function(v) Config.Aim_Sword   = v end); y = y + 39
    MakeToggle(PageAIM, "Aim trái ác quỷ",     y, function() return Config.Aim_Fruit   end, function(v) Config.Aim_Fruit   = v end); y = y + 39
    MakeToggle(PageAIM, "Aim súng (Gun)",      y, function() return Config.Aim_Gun     end, function(v) Config.Aim_Gun     = v end); y = y + 39
    MakeToggle(PageAIM, "Khóa mục tiêu FOV",   y, function() return Config.Aim_Lock    end, function(v) Config.Aim_Lock    = v end); y = y + 39
    MakeToggle(PageAIM, "Hiển thị vòng FOV", y, function() return Config.FOV_Visible end, function(v) Config.FOV_Visible = v end); y = y + 39
    MakeSlider(PageAIM, "Bán kính vòng FOV", y, 40, 320, 5,
        function() return Config.FOV_Radius end,
        function(v) Config.FOV_Radius = v end,
        function(v)
            if FOVRing then
                FOVRing.Size = UDim2.fromOffset(v * 2, v * 2)
            end
        end); y = y + 49

    MakeActionButton(PageAIM, "Đổi màu FOV: " .. select(2, CurrentFOVColor()), y, function(btn)
        Config.FOV_ColorIdx = (Config.FOV_ColorIdx % #FOV_PALETTE) + 1
        local col, name = CurrentFOVColor()
        if FOVRingStroke then FOVRingStroke.Color = col end
        if typeof(btn) == "Instance" and btn:IsA("TextButton") then
            btn.Text = "Đổi màu FOV: " .. name
        end
    end); y = y + 39

    SetCanvasHeight(PageAIM, y)
end

-- Tab AUTO
do
    local y = 2
    MakeSectionLabel(PageAUTO, "TỰ ĐỘNG CHIẾN ĐẤU", y); y = y + 20
    MakeToggle(PageAUTO, "Tự động bật Haki quan sát",  y, function() return Config.Auto_Ken  end, function(v) Config.Auto_Ken  = v end); y = y + 39
    MakeToggle(PageAUTO, "Tự động bật Haki vũ trang", y, function() return Config.Auto_Buso end, function(v) Config.Auto_Buso = v end); y = y + 39
    MakeToggle(PageAUTO, "Tự động kích hoạt tộc V4",   y, function() return Config.Auto_V4   end, function(v) Config.Auto_V4   = v end); y = y + 39
    MakeSectionLabel(PageAUTO, "DI CHUYỂN CƠ BẢN", y); y = y + 20
    MakeToggle(PageAUTO, "Bật tốc chạy & nhảy",       y, function() return Config.Move_Enabled end, function(v)
        Config.Move_Enabled = v
        if not v and LP.Character then
            local hum = LP.Character:FindFirstChildOfClass("Humanoid")
            if hum then
                pcall(function()
                    hum.WalkSpeed = 16
                    hum.JumpPower = 50
                end)
            end
        end
    end); y = y + 39
    MakeSlider(PageAUTO, "Tốc độ chạy", y, 16, 100, 1,
        function() return Config.Move_WalkSpeed end,
        function(v) Config.Move_WalkSpeed = v end); y = y + 49
    MakeSlider(PageAUTO, "Độ cao nhảy", y, 50, 180, 5,
        function() return Config.Move_JumpPower end,
        function(v) Config.Move_JumpPower = v end); y = y + 49
    SetCanvasHeight(PageAUTO, y)
end

-- Tab CÀI ĐẶT
do
    local y = 2
    MakeSectionLabel(PageSET, "GIAO DIỆN & HỆ THỐNG", y); y = y + 20
    MakeToggle(PageSET, "Chế độ tối (Dark Mode)", y, function() return Config.DarkMode end, function(v)
        Config.DarkMode = v
        SyncAllVisuals()
    end); y = y + 39
    MakeSlider(PageSET, "Kích thước menu", y, 0.75, 1.25, 0.05,
        function() return Config.MenuScale end,
        function(v) Config.MenuScale = v end,
        function() SyncAllVisuals() end); y = y + 49
    MakeSlider(PageSET, "Độ trong suốt", y, 0, 0.65, 0.05,
        function() return Config.MenuTransparency end,
        function(v) Config.MenuTransparency = v end,
        function() SyncAllVisuals() end); y = y + 49
    MakeSlider(PageSET, "Bán kính vòng FOV", y, 40, 320, 5,
        function() return Config.FOV_Radius end,
        function(v) Config.FOV_Radius = v end,
        function(v)
            if FOVRing then FOVRing.Size = UDim2.fromOffset(v * 2, v * 2) end
            SyncAllVisuals()
        end); y = y + 49
    MakeActionButton(PageSET, "Khôi phục cài đặt mặc định", y, function()
        for k, v in pairs(DefaultConfig) do
            Config[k] = v
        end
        if FOVRing then
            FOVRing.Size = UDim2.fromOffset(Config.FOV_Radius * 2, Config.FOV_Radius * 2)
        end
        if FOVRingStroke then
            FOVRingStroke.Color = select(1, CurrentFOVColor())
        end
        SyncAllVisuals()
    end); y = y + 39
    SetCanvasHeight(PageSET, y)
end

-- ==========================================================
--  VÒNG FOV & BỘ ĐẾM ĐỐI THỦ
-- ==========================================================
FOVRing = Instance.new("Frame")
FOVRing.Name = "FOVRing"
FOVRing.AnchorPoint = Vector2.new(0.5, 0.5)
FOVRing.Position = UDim2.fromScale(0.5, 0.5)
FOVRing.Size = UDim2.fromOffset(Config.FOV_Radius * 2, Config.FOV_Radius * 2)
FOVRing.BackgroundTransparency = 1
FOVRing.Visible = false
FOVRing.ZIndex = 5
FOVRing.Parent = ScreenGui
AddCorner(FOVRing, UDim.new(1, 0))
FOVRingStroke = AddStroke(FOVRing, select(1, CurrentFOVColor()), 1.8, 0.15)

local EnemyCounterLbl = Instance.new("TextLabel")
EnemyCounterLbl.Name = "EnemyCounter"
EnemyCounterLbl.Size = UDim2.fromOffset(210, 26)
EnemyCounterLbl.Position = UDim2.new(0.5, -105, 0, 10)
EnemyCounterLbl.BackgroundColor3 = Color3.fromRGB(16, 20, 28)
EnemyCounterLbl.BackgroundTransparency = 0.25
EnemyCounterLbl.TextColor3 = Color3.new(1, 1, 1)
EnemyCounterLbl.Font = Enum.Font.GothamBold
EnemyCounterLbl.TextSize = 11.5
EnemyCounterLbl.Text = "Đối thủ trên màn hình: 0"
EnemyCounterLbl.Visible = false
EnemyCounterLbl.ZIndex = 8
EnemyCounterLbl.Parent = ScreenGui
AddCorner(EnemyCounterLbl, UDim.new(1, 0))

-- ==========================================================
--  ESP ĐỐI THỦ
-- ==========================================================
local ESPMap = {}

local function FormatBounty(val)
    local num = tonumber(val)
    if not num then return nil end
    if num >= 1000000 then
        return string.format("%.1fM", num / 1000000)
    elseif num >= 1000 then
        return string.format("%.1fK", num / 1000)
    end
    return tostring(math.floor(num))
end

local function ReadPlayerMeta(plr)
    local lvStr, bountyStr = nil, nil
    local data = plr:FindFirstChild("Data")
    if data and data:FindFirstChild("Level") then
        lvStr = "Lv." .. tostring(data.Level.Value)
    end
    local ls = plr:FindFirstChild("leaderstats")
    if ls then
        local bObj = ls:FindFirstChild("Bounty/Honor") or ls:FindFirstChild("Bounty") or ls:FindFirstChild("Honor")
        if bObj then
            bountyStr = FormatBounty(bObj.Value)
        end
    end
    return lvStr, bountyStr
end

local function AttachESP(plr)
    if plr == LP or ESPMap[plr] then return end

    local bb = Instance.new("BillboardGui")
    bb.Name = "MigulESP_" .. plr.Name
    bb.Size = UDim2.fromOffset(136, 66)
    bb.StudsOffset = Vector3.new(0, 3.2, 0)
    bb.AlwaysOnTop = true
    bb.Enabled = false
    bb.Parent = ScreenGui

    local box = Instance.new("Frame")
    box.Size = UDim2.fromOffset(60, 74)
    box.Position = UDim2.new(0.5, -30, 0, 14)
    box.BackgroundTransparency = 1
    box.Visible = false
    box.Parent = bb
    AddStroke(box, Color3.fromRGB(255, 75, 85), 1.5, 0.1)

    local hpTrack = Instance.new("Frame")
    hpTrack.Size = UDim2.fromOffset(5, 74)
    hpTrack.Position = UDim2.new(0.5, -38, 0, 14)
    hpTrack.BackgroundColor3 = Color3.fromRGB(25, 28, 36)
    hpTrack.BackgroundTransparency = 0.25
    hpTrack.BorderSizePixel = 0
    hpTrack.Visible = false
    hpTrack.Parent = bb
    AddCorner(hpTrack, 2)

    local hpFill = Instance.new("Frame")
    hpFill.Size = UDim2.fromScale(1, 1)
    hpFill.BackgroundColor3 = Color3.fromRGB(52, 199, 89)
    hpFill.BorderSizePixel = 0
    hpFill.Parent = hpTrack
    AddCorner(hpFill, 2)

    local nameLbl = Instance.new("TextLabel")
    nameLbl.Size = UDim2.new(1, 0, 0, 14)
    nameLbl.Position = UDim2.fromOffset(0, -2)
    nameLbl.BackgroundTransparency = 1
    nameLbl.Font = Enum.Font.GothamBold
    nameLbl.TextSize = 11
    nameLbl.TextColor3 = Color3.new(1, 1, 1)
    nameLbl.TextStrokeTransparency = 0.25
    nameLbl.Text = plr.DisplayName
    nameLbl.Parent = bb

    local metaLbl = Instance.new("TextLabel")
    metaLbl.Size = UDim2.new(1, 0, 0, 12)
    metaLbl.Position = UDim2.new(0, 0, 1, 24)
    metaLbl.BackgroundTransparency = 1
    metaLbl.Font = Enum.Font.GothamMedium
    metaLbl.TextSize = 10
    metaLbl.TextColor3 = Color3.fromRGB(235, 240, 250)
    metaLbl.TextStrokeTransparency = 0.25
    metaLbl.Text = ""
    metaLbl.Parent = bb

    local line = Instance.new("Frame")
    line.BackgroundColor3 = Color3.fromRGB(255, 85, 95)
    line.BackgroundTransparency = 0.25
    line.BorderSizePixel = 0
    line.Size = UDim2.fromOffset(1, 1)
    line.Visible = false
    line.ZIndex = 4
    line.Parent = ScreenGui

    ESPMap[plr] = {
        bb = bb,
        box = box,
        hpTrack = hpTrack,
        hpFill = hpFill,
        nameLbl = nameLbl,
        metaLbl = metaLbl,
        line = line,
    }
end

local function DetachESP(plr)
    local item = ESPMap[plr]
    if item then
        pcall(function() item.bb:Destroy() end)
        pcall(function() item.line:Destroy() end)
        ESPMap[plr] = nil
    end
end

for _, p in ipairs(Players:GetPlayers()) do AttachESP(p) end
Players.PlayerAdded:Connect(AttachESP)
Players.PlayerRemoving:Connect(DetachESP)

-- ==========================================================
--  AIM SKILL (CHỈ TUNG CHIÊU KHI CÓ MỤC TIÊU TRONG FOV)
-- ==========================================================
local LockedPlr = nil

local function PickTargetInFOV()
    local vp = Camera.ViewportSize
    local mid = Vector2.new(vp.X * 0.5, vp.Y * 0.5)

    if Config.Aim_Lock and LockedPlr and LockedPlr.Character then
        local lhrp = LockedPlr.Character:FindFirstChild("HumanoidRootPart")
        local lhum = LockedPlr.Character:FindFirstChildOfClass("Humanoid")
        if lhrp and lhum and lhum.Health > 0 then
            local sp, onScr = Camera:WorldToViewportPoint(lhrp.Position)
            if onScr and (Vector2.new(sp.X, sp.Y) - mid).Magnitude <= Config.FOV_Radius then
                return LockedPlr
            end
        end
    end

    local chosen, bestD = nil, Config.FOV_Radius
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LP and p.Character then
            local hrp = p.Character:FindFirstChild("HumanoidRootPart")
            local hum = p.Character:FindFirstChildOfClass("Humanoid")
            if hrp and hum and hum.Health > 0 then
                local sp, onScr = Camera:WorldToViewportPoint(hrp.Position)
                if onScr then
                    local d = (Vector2.new(sp.X, sp.Y) - mid).Magnitude
                    if d <= bestD then
                        bestD = d
                        chosen = p
                    end
                end
            end
        end
    end

    LockedPlr = chosen
    return chosen
end

local function PressKeyOnce(keyCode)
    pcall(function()
        VirtualInputManager:SendKeyEvent(true, keyCode, false, game)
        task.wait(0.04)
        VirtualInputManager:SendKeyEvent(false, keyCode, false, game)
    end)
end

local function ToolMatchesAim()
    local char = LP.Character
    local tool = char and char:FindFirstChildOfClass("Tool")
    if not tool then return false end
    local tip = tostring(tool.ToolTip or "")
    if tip == "Melee" then return Config.Aim_Melee end
    if tip == "Sword" then return Config.Aim_Sword end
    if tip == "Blox Fruit" then return Config.Aim_Fruit end
    if tip == "Gun" then return Config.Aim_Gun end
    return true
end

local lastAimFire = 0
task.spawn(function()
    while task.wait(0.2) do
        if Config.Aim_Enabled and ToolMatchesAim() and (tick() - lastAimFire) >= 0.5 then
            local tgt = PickTargetInFOV()
            if tgt then
                lastAimFire = tick()
                PressKeyOnce(Enum.KeyCode.Z)
                task.wait(0.12)
                PressKeyOnce(Enum.KeyCode.X)
            end
        end
    end
end)

-- ==========================================================
--  AUTO HAKI (KEN, BUSO) & TỘC V4 + TỐC ĐỘ
-- ==========================================================
local lastKenTick = 0
task.spawn(function()
    while task.wait(1.2) do
        local char = LP.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        if not char or not hum or hum.Health <= 0 then continue end

        if Config.Move_Enabled then
            pcall(function()
                hum.UseJumpPower = true
                hum.WalkSpeed = Config.Move_WalkSpeed
                hum.JumpPower = Config.Move_JumpPower
            end)
        end

        if Config.Auto_Buso and not char:FindFirstChild("HasBuso") then
            pcall(function()
                ReplicatedStorage.Remotes.CommF_:InvokeServer("Buso")
            end)
        end

        if Config.Auto_Ken and (tick() - lastKenTick) >= 6 then
            lastKenTick = tick()
            pcall(function()
                ReplicatedStorage.Remotes.CommE:FireServer("Ken", true)
            end)
        end

        if Config.Auto_V4 then
            pcall(function()
                local energy = char:FindFirstChild("RaceEnergy")
                local transformed = char:FindFirstChild("RaceTransformed")
                if energy and energy.Value >= 1 and (not transformed or not transformed.Value) then
                    PressKeyOnce(Enum.KeyCode.Y)
                end
            end)
        end
    end
end)

-- ==========================================================
--  VÒNG LẶP RENDER ESP & FOV
-- ==========================================================
RunService.RenderStepped:Connect(function()
    if FOVRing then
        FOVRing.Visible = Config.FOV_Visible
        FOVRing.Size = UDim2.fromOffset(Config.FOV_Radius * 2, Config.FOV_Radius * 2)
    end

    local vp = Camera.ViewportSize
    local myHrp = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
    local shownEnemies = 0

    for plr, item in pairs(ESPMap) do
        local char = plr.Character
        local hrp = char and char:FindFirstChild("HumanoidRootPart")
        local hum = char and char:FindFirstChildOfClass("Humanoid")

        if Config.ESP_Enabled and hrp and hum and hum.Health > 0 then
            local sp, onScreen = Camera:WorldToViewportPoint(hrp.Position)
            item.bb.Adornee = hrp
            item.bb.Enabled = onScreen

            if onScreen then
                shownEnemies = shownEnemies + 1
                item.nameLbl.Visible = Config.ESP_Name
                item.nameLbl.Text = plr.DisplayName
                item.box.Visible = Config.ESP_Box
                item.hpTrack.Visible = Config.ESP_Health

                local hpRatio = math.clamp(hum.Health / math.max(hum.MaxHealth, 1), 0, 1)
                item.hpFill.Size = UDim2.fromScale(1, hpRatio)
                item.hpFill.Position = UDim2.fromScale(0, 1 - hpRatio)
                item.hpFill.BackgroundColor3 = Color3.fromRGB(
                    math.floor(255 * (1 - hpRatio)),
                    math.floor(215 * hpRatio),
                    85
                )

                local lvStr, bountyStr = ReadPlayerMeta(plr)
                local distStr = myHrp and (tostring(math.floor((hrp.Position - myHrp.Position).Magnitude)) .. "m") or nil
                local infoList = {}
                if Config.ESP_Level and lvStr then table.insert(infoList, lvStr) end
                if Config.ESP_Bounty and bountyStr then table.insert(infoList, "$" .. bountyStr) end
                if Config.ESP_Distance and distStr then table.insert(infoList, distStr) end

                item.metaLbl.Visible = (#infoList > 0)
                item.metaLbl.Text = table.concat(infoList, " • ")

                if Config.ESP_Line then
                    local origin = Vector2.new(vp.X * 0.5, vp.Y - 8)
                    local dest = Vector2.new(sp.X, sp.Y)
                    local delta = dest - origin
                    local len = delta.Magnitude
                    item.line.Visible = (len > 4)
                    item.line.Position = UDim2.fromOffset(origin.X, origin.Y)
                    item.line.Size = UDim2.fromOffset(len, 1.5)
                    item.line.Rotation = math.deg(math.atan2(delta.Y, delta.X))
                else
                    item.line.Visible = false
                end
            else
                item.line.Visible = false
            end
        else
            item.bb.Enabled = false
            item.line.Visible = false
        end
    end

    EnemyCounterLbl.Visible = (Config.ESP_Enabled and Config.ESP_Counter)
    EnemyCounterLbl.Text = "Đối thủ trên màn hình: " .. tostring(shownEnemies)
end)

SelectTab("ESP")
