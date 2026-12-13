--[[
    MIGUL PRO – Bounty Hunter V1.0
    Blox Fruits • Delta VNG • iOS Style UI
]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Lighting = game:GetService("Lighting")

local LP = Players.LocalPlayer
local camera = workspace.CurrentCamera

-- ==========================================================
--  CẤU HÌNH / STATE
-- ==========================================================
local State = {
    Theme = "Dark",         -- "Dark" | "Light"
    Size  = 1.0,
    Alpha = 1.0,
    FOV   = 120,

    ESP = {
        Enabled     = true,
        Name        = true,
        Level       = true,
        Bounty      = true,
        Health      = true,
        Distance    = true,
        Box         = true,
        Line        = true,
        Count       = true,
    },
    AIM = {
        Enabled = false,
        Melee   = true,
        Sword   = true,
        Fruit   = true,
        Gun     = true,
        Lock    = false,
        ShowFOV = true,
    },
    AUTO = {
        Ken     = false,
        Buso    = false,
        RaceV4  = false,
    },
    Defaults = {
        Theme = "Dark", Size = 1.0, Alpha = 1.0, FOV = 120,
    }
}

-- ==========================================================
--  THEME
-- ==========================================================
local Themes = {
    Dark = {
        Bg       = Color3.fromRGB(24, 26, 32),
        BgTab    = Color3.fromRGB(32, 35, 43),
        BgCard   = Color3.fromRGB(40, 44, 54),
        Stroke   = Color3.fromRGB(70, 76, 90),
        Text     = Color3.fromRGB(240, 242, 248),
        SubText  = Color3.fromRGB(160, 168, 184),
        Accent   = Color3.fromRGB(90, 140, 255),
        Accent2  = Color3.fromRGB(120, 200, 255),
        ToggleOn = Color3.fromRGB(80, 220, 140),
        ToggleOff= Color3.fromRGB(70, 76, 90),
    },
    Light = {
        Bg       = Color3.fromRGB(244, 245, 248),
        BgTab    = Color3.fromRGB(232, 234, 240),
        BgCard   = Color3.fromRGB(255, 255, 255),
        Stroke   = Color3.fromRGB(210, 214, 224),
        Text     = Color3.fromRGB(30, 34, 44),
        SubText  = Color3.fromRGB(110, 118, 134),
        Accent   = Color3.fromRGB(70, 120, 240),
        Accent2  = Color3.fromRGB(50, 170, 255),
        ToggleOn = Color3.fromRGB(60, 200, 120),
        ToggleOff= Color3.fromRGB(180, 186, 200),
    }
}
local function C() return Themes[State.Theme] end

-- ==========================================================
--  GUI CHA
-- ==========================================================
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "MigulPro"
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.IgnoreGuiInset = true
pcall(function() ScreenGui.Parent = game:GetService("CoreGui") end)
if not ScreenGui.Parent then ScreenGui.Parent = LP:WaitForChild("PlayerGui") end

-- ==========================================================
--  HELPER TẠO INSTANCE
-- ==========================================================
local function New(class, props, parent)
    local inst = Instance.new(class)
    for k, v in pairs(props or {}) do inst[k] = v end
    if parent then inst.Parent = parent end
    return inst
end
local function Corner(inst, r)
    New("UICorner", { CornerRadius = UDim.new(0, r or 12) }, inst)
end
local function Stroke(inst, color, thickness)
    return New("UIStroke", {
        Color = color or C().Stroke,
        Thickness = thickness or 1,
        Transparency = 0.3,
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
    }, inst)
end
local function Pad(inst, all)
    New("UIPadding", {
        PaddingTop    = UDim.new(0, all),
        PaddingBottom = UDim.new(0, all),
        PaddingLeft   = UDim.new(0, all),
        PaddingRight  = UDim.new(0, all),
    }, inst)
end

-- ==========================================================
--  FRAME CHÍNH
-- ==========================================================
local MainFrame = New("Frame", {
    Name = "MainFrame",
    Parent = ScreenGui,
    BackgroundColor3 = C().Bg,
    BorderSizePixel = 0,
    Size = UDim2.fromOffset(360, 470),
    Position = UDim2.new(0.5, -180, 0.5, -235),
    ClipsDescendants = true,
    Active = true,
}, ScreenGui)
Corner(MainFrame, 22)
local MainStroke = Stroke(MainFrame, C().Stroke, 1.5)
MainStroke.Transparency = 0.1

-- Title bar (drag)
local TitleBar = New("Frame", {
    Name = "TitleBar",
    Parent = MainFrame,
    BackgroundColor3 = C().BgTab,
    BorderSizePixel = 0,
    Size = UDim2.new(1, 0, 0, 56),
}, MainFrame)
Corner(TitleBar, 22)
-- che phía dưới để không bo góc dưới
New("Frame", {
    Parent = TitleBar,
    BackgroundColor3 = C().BgTab,
    BorderSizePixel = 0,
    Size = UDim2.new(1, 0, 0, 12),
    Position = UDim2.new(0, 0, 1, -12),
})

local TitleLogo = New("TextLabel", {
    Parent = TitleBar,
    BackgroundColor3 = Color3.fromRGB(10, 24, 40),
    Size = UDim2.fromOffset(34, 34),
    Position = UDim2.new(0, 14, 0.5, -17),
    Text = "m",
    Font = Enum.Font.GothamBlack,
    TextColor3 = Color3.fromRGB(255, 255, 255),
    TextSize = 22,
    BorderSizePixel = 0,
}, TitleBar)
Corner(TitleLogo, 17)
Stroke(TitleLogo, C().Accent2, 1).Transparency = 0.4

New("TextLabel", {
    Parent = TitleBar,
    BackgroundTransparency = 1,
    Size = UDim2.new(0.6, 0, 0, 18),
    Position = UDim2.new(0, 56, 0, 12),
    Text = "MIGUL PRO",
    Font = Enum.Font.GothamBold,
    TextColor3 = C().Text,
    TextSize = 14,
    TextXAlignment = Enum.TextXAlignment.Left,
})
New("TextLabel", {
    Parent = TitleBar,
    BackgroundTransparency = 1,
    Size = UDim2.new(0.6, 0, 0, 14),
    Position = UDim2.new(0, 56, 0, 30),
    Text = "BOUNTY HUNTER • V1.0",
    Font = Enum.Font.Gotham,
    TextColor3 = C().SubText,
    TextSize = 10,
    TextXAlignment = Enum.TextXAlignment.Left,
})

-- Nút thu nhỏ
local MinBtn = New("TextButton", {
    Parent = TitleBar,
    BackgroundColor3 = C().BgCard,
    Size = UDim2.fromOffset(30, 30),
    Position = UDim2.new(1, -42, 0.5, -15),
    Text = "−",
    Font = Enum.Font.GothamBold,
    TextColor3 = C().Text,
    TextSize = 16,
    BorderSizePixel = 0,
    AutoButtonColor = false,
}, TitleBar)
Corner(MinBtn, 15)

-- ==========================================================
--  SIDEBAR TRÁI (tabs)
-- ==========================================================
local Sidebar = New("Frame", {
    Parent = MainFrame,
    BackgroundColor3 = C().BgTab,
    BorderSizePixel = 0,
    Size = UDim2.new(0, 78, 1, -56),
    Position = UDim2.new(0, 0, 0, 56),
}, MainFrame)

local TabList = {}
local function AddTab(id, icon, label)
    local btn = New("TextButton", {
        Parent = Sidebar,
        BackgroundColor3 = C().BgCard,
        Size = UDim2.new(1, -16, 0, 46),
        Position = UDim2.new(0, 8, 0, 8 + (#TabList * 54)),
        Text = "",
        BorderSizePixel = 0,
        AutoButtonColor = false,
    })
    Corner(btn, 14)
    Stroke(btn, C().Stroke, 1).Transparency = 0.5
    local ic = New("TextLabel", {
        Parent = btn,
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 20),
        Position = UDim2.new(0, 0, 0, 6),
        Text = icon,
        Font = Enum.Font.GothamBold,
        TextColor3 = C().Text,
        TextSize = 15,
    })
    local lb = New("TextLabel", {
        Parent = btn,
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 14),
        Position = UDim2.new(0, 0, 0, 26),
        Text = label,
        Font = Enum.Font.Gotham,
        TextColor3 = C().SubText,
        TextSize = 10,
    })
    table.insert(TabList, {btn = btn, id = id, icon = ic, label = lb})
    return btn
end

AddTab("ESP", "◎", "ESP")
AddTab("AIM", "❖", "AIM")
AddTab("AUTO", "⟳", "AUTO")
AddTab("SETTINGS", "⚙", "CÀI ĐẶT")

-- ==========================================================
--  PANEL NỘI DUNG BÊN PHẢI
-- ==========================================================
local Panel = New("Frame", {
    Parent = MainFrame,
    BackgroundColor3 = C().Bg,
    BorderSizePixel = 0,
    Size = UDim2.new(1, -78, 1, -56),
    Position = UDim2.new(0, 78, 0, 56),
    ClipsDescendants = true,
}, MainFrame)

local Scroll = New("ScrollingFrame", {
    Parent = Panel,
    BackgroundTransparency = 1,
    Size = UDim2.new(1, -16, 1, -16),
    Position = UDim2.new(0, 8, 0, 8),
    CanvasSize = UDim2.new(0, 0, 0, 0),
    AutomaticCanvasSize = Enum.AutomaticSize.Y,
    ScrollBarThickness = 4,
    ScrollBarImageColor3 = C().Accent,
    BorderSizePixel = 0,
}, Panel)
local ListLayout = New("UIListLayout", {
    Padding = UDim.new(0, 8),
    SortOrder = Enum.SortOrder.LayoutOrder,
}, Scroll)

-- Container cho tab
local Pages = {}
local function NewPage(id)
    local f = New("Frame", {
        Parent = Scroll,
        BackgroundTransparency = 1,
        Size = UDim2.new(1, -4, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        Visible = false,
    })
    New("UIListLayout", { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }, f)
    Pages[id] = f
    return f
end
NewPage("ESP") NewPage("AIM") NewPage("AUTO") NewPage("SETTINGS")

local function ShowPage(id)
    for k, v in pairs(Pages) do v.Visible = (k == id) end
    for _, t in ipairs(TabList) do
        local active = (t.id == id)
        t.btn.BackgroundColor3 = active and C().Accent or C().BgCard
        t.icon.TextColor3 = active and Color3.new(1,1,1) or C().Text
        t.label.TextColor3 = active and Color3.new(1,1,1) or C().SubText
    end
end

-- ==========================================================
--  WIDGET: CARD + TOGGLE ROW
-- ==========================================================
local function Card(page, title)
    local c = New("Frame", {
        Parent = page,
        BackgroundColor3 = C().BgCard,
        BorderSizePixel = 0,
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
    })
    Corner(c, 14)
    Stroke(c, C().Stroke, 1).Transparency = 0.6
    local pad = New("Frame", {
        Parent = c, BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
    })
    Pad(pad, 10)
    New("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, pad)
    if title then
        New("TextLabel", {
            Parent = pad,
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 16),
            Text = title,
            Font = Enum.Font.GothamBold,
            TextColor3 = C().SubText,
            TextSize = 10,
            TextXAlignment = Enum.TextXAlignment.Left,
        })
    end
    return pad
end

local function ToggleRow(parent, labelText, get, set)
    local row = New("Frame", {
        Parent = parent,
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 30),
    })
    New("TextLabel", {
        Parent = row,
        BackgroundTransparency = 1,
        Size = UDim2.new(1, -50, 1, 0),
        Text = labelText,
        Font = Enum.Font.Gotham,
        TextColor3 = C().Text,
        TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left,
    })
    local track = New("TextButton", {
        Parent = row,
        BackgroundColor3 = get() and C().ToggleOn or C().ToggleOff,
        Size = UDim2.fromOffset(40, 22),
        Position = UDim2.new(1, -40, 0.5, -11),
        Text = "",
        BorderSizePixel = 0,
        AutoButtonColor = false,
    })
    Corner(track, 11)
    local knob = New("Frame", {
        Parent = track,
        BackgroundColor3 = Color3.new(1,1,1),
        Size = UDim2.fromOffset(18, 18),
        Position = get() and UDim2.new(1, -19, 0.5, -9) or UDim2.new(0, 1, 0.5, -9),
        BorderSizePixel = 0,
    })
    Corner(knob, 9)

    local function refresh()
        local on = get()
        track.BackgroundColor3 = on and C().ToggleOn or C().ToggleOff
        knob:TweenPosition(on and UDim2.new(1, -19, 0.5, -9) or UDim2.new(0, 1, 0.5, -9),
            Enum.EasingDirection.Out, Enum.EasingStyle.Quad, 0.2, true)
    end
    track.MouseButton1Click:Connect(function()
        set(not get())
        refresh()
    end)
    return row
end

-- ==========================================================
--  WIDGET: SLIDER
-- ==========================================================
local function SliderRow(parent, labelText, minV, maxV, get, set)
    local row = New("Frame", {
        Parent = parent, BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 46),
    })
    local lbl = New("TextLabel", {
        Parent = row, BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 16),
        Text = labelText .. ": " .. tostring(math.floor(get())),
        Font = Enum.Font.Gotham, TextColor3 = C().Text, TextSize = 11,
        TextXAlignment = Enum.TextXAlignment.Left,
    })
    local bar = New("Frame", {
        Parent = row, BackgroundColor3 = C().ToggleOff,
        Size = UDim2.new(1, 0, 0, 8),
        Position = UDim2.new(0, 0, 0, 26),
        BorderSizePixel = 0,
    })
    Corner(bar, 4)
    local fill = New("Frame", {
        Parent = bar, BackgroundColor3 = C().Accent,
        Size = UDim2.fromScale((get() - minV) / (maxV - minV), 1),
        BorderSizePixel = 0,
    })
    Corner(fill, 4)

    local dragging = false
    local function setFromX(x)
        local abs = bar.AbsolutePosition.X
        local w = bar.AbsoluteSize.X
        if w == 0 then return end
        local t = math.clamp((x - abs) / w, 0, 1)
        local v = math.floor(minV + (maxV - minV) * t)
        set(v)
        fill.Size = UDim2.new(t, 0, 1, 0)
        lbl.Text = labelText .. ": " .. v
    end
    bar.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1
        or i.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            setFromX(i.Position.X)
        end
    end)
    UserInputService.InputChanged:Connect(function(i)
        if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement
            or i.UserInputType == Enum.UserInputType.Touch) then
            setFromX(i.Position.X)
        end
    end)
    UserInputService.InputEnded:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1
        or i.UserInputType == Enum.UserInputType.Touch then dragging = false end
    end)
    return row
end

-- ==========================================================
--  WIDGET: BUTTON
-- ==========================================================
local function ButtonRow(parent, text, cb)
    local btn = New("TextButton", {
        Parent = parent,
        BackgroundColor3 = C().Accent,
        Size = UDim2.new(1, 0, 0, 32),
        Text = text,
        Font = Enum.Font.GothamBold,
        TextColor3 = Color3.new(1,1,1),
        TextSize = 12,
        BorderSizePixel = 0,
        AutoButtonColor = false,
    })
    Corner(btn, 10)
    btn.MouseButton1Click:Connect(function()
        cb()
    end)
    return btn
end

-- ==========================================================
--  TAB ESP
-- ==========================================================
local espPage = Pages["ESP"]
do
    local c = Card(espPage, "ĐỊNH VỊ")
    ToggleRow(c, "Bật ESP",        function() return State.ESP.Enabled  end, function(v) State.ESP.Enabled  = v end)
    ToggleRow(c, "Hiện tên",       function() return State.ESP.Name     end, function(v) State.ESP.Name     = v end)
    ToggleRow(c, "Hiện Level",     function() return State.ESP.Level    end, function(v) State.ESP.Level    = v end)
    ToggleRow(c, "Hiện Bounty",    function() return State.ESP.Bounty   end, function(v) State.ESP.Bounty   = v end)
    ToggleRow(c, "Hiện máu",       function() return State.ESP.Health   end, function(v) State.ESP.Health   = v end)
    ToggleRow(c, "Hiện khoảng cách",function() return State.ESP.Distance end, function(v) State.ESP.Distance = v end)
    ToggleRow(c, "Khung đối thủ",  function() return State.ESP.Box      end, function(v) State.ESP.Box      = v end)
    ToggleRow(c, "Đường định vị",  function() return State.ESP.Line     end, function(v) State.ESP.Line     = v end)
    ToggleRow(c, "Đếm đối thủ",    function() return State.ESP.Count    end, function(v) State.ESP.Count    = v end)
end

-- ==========================================================
--  TAB AIM
-- ==========================================================
local aimPage = Pages["AIM"]
do
    local c = Card(aimPage, "HỖ TRỢ NGẮM")
    ToggleRow(c, "Bật Aim Skill",  function() return State.AIM.Enabled end, function(v) State.AIM.Enabled = v end)
    ToggleRow(c, "Aim võ (Melee)", function() return State.AIM.Melee   end, function(v) State.AIM.Melee   = v end)
    ToggleRow(c, "Aim kiếm (Sword)",function() return State.AIM.Sword  end, function(v) State.AIM.Sword  = v end)
    ToggleRow(c, "Aim trái (Fruit)",function() return State.AIM.Fruit  end, function(v) State.AIM.Fruit  = v end)
    ToggleRow(c, "Aim súng (Gun)", function() return State.AIM.Gun     end, function(v) State.AIM.Gun     = v end)
    ToggleRow(c, "Khóa mục tiêu",  function() return State.AIM.Lock    end, function(v) State.AIM.Lock    = v end)
    local c2 = Card(aimPage, "VÒNG FOV")
    ToggleRow(c2, "Hiện vòng FOV", function() return State.AIM.ShowFOV end, function(v) State.AIM.ShowFOV = v end)
    SliderRow(c2, "Bán kính FOV", 40, 400,
        function() return State.FOV end,
        function(v) State.FOV = v end)
end

-- ==========================================================
--  TAB AUTO
-- ==========================================================
local autoPage = Pages["AUTO"]
do
    local c = Card(autoPage, "TỰ ĐỘNG")
    ToggleRow(c, "Haki quan sát (Ken)",   function() return State.AUTO.Ken    end, function(v) State.AUTO.Ken = v end)
    ToggleRow(c, "Haki vũ trang (Buso)",  function() return State.AUTO.Buso   end, function(v) State.AUTO.Buso = v end)
    ToggleRow(c, "Kích hoạt tộc V4",      function() return State.AUTO.RaceV4 end, function(v) State.AUTO.RaceV4 = v end)
end

-- ==========================================================
--  TAB SETTINGS
-- ==========================================================
local setPage = Pages["SETTINGS"]
do
    local c = Card(setPage, "GIAO DIỆN")
    ToggleRow(c, "Chế độ tối",
        function() return State.Theme == "Dark" end,
        function(v) State.Theme = v and "Dark" or "Light"; ApplyTheme() end)
    SliderRow(c, "Kích thước menu (%)", 70, 130,
        function() return State.Size * 100 end,
        function(v) State.Size = v / 100; ApplyScale() end)
    SliderRow(c, "Độ trong suốt (%)", 40, 100,
        function() return State.Alpha * 100 end,
        function(v) State.Alpha = v / 100; ApplyAlpha() end)
    SliderRow(c, "Bán kính FOV", 40, 400,
        function() return State.FOV end,
        function(v) State.FOV = v end)
    ButtonRow(c, "Khôi phục mặc định", function()
        State.Theme = State.Defaults.Theme
        State.Size  = State.Defaults.Size
        State.Alpha = State.Defaults.Alpha
        State.FOV   = State.Defaults.FOV
        ApplyTheme(); ApplyScale(); ApplyAlpha()
    end)
end

-- ==========================================================
--  APPLY: THEME / SCALE / ALPHA
-- ==========================================================
function ApplyTheme()
    local c = C()
    MainFrame.BackgroundColor3 = c.Bg
    TitleBar.BackgroundColor3  = c.BgTab
    Sidebar.BackgroundColor3   = c.BgTab
    Panel.BackgroundColor3     = c.Bg
    MainStroke.Color = c.Stroke
    -- Với mỗi tab có màu, cập nhật lại
    for _, t in ipairs(TabList) do
        t.btn.BackgroundColor3 = (t.btn.BackgroundColor3 == Color3.new(1,1,1) and c.Accent) or c.BgCard
    end
end

function ApplyScale()
    MainFrame.Size = UDim2.fromOffset(360 * State.Size, 470 * State.Size)
end
function ApplyAlpha()
    MainFrame.BackgroundTransparency = 1 - State.Alpha
end

-- ==========================================================
--  KÉO THẢ MAIN FRAME (drag title bar)
-- ==========================================================
local function MakeDraggable(frame, handle)
    local dragging, dragStart, startPos
    handle.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1
        or i.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = i.Position
            startPos = frame.Position
        end
    end)
    UserInputService.InputChanged:Connect(function(i)
        if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement
        or i.UserInputType == Enum.UserInputType.Touch) then
            local delta = i.Position - dragStart
            frame.Position = UDim2.new(
                startPos.X.Scale, startPos.X.Offset + delta.X,
                startPos.Y.Scale, startPos.Y.Offset + delta.Y)
        end
    end)
    UserInputService.InputEnded:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1
        or i.UserInputType == Enum.UserInputType.Touch then dragging = false end
    end)
end
MakeDraggable(MainFrame, TitleBar)

-- ==========================================================
--  LOGO THU NHỎ
-- ==========================================================
local MiniLogo = New("TextButton", {
    Parent = ScreenGui,
    BackgroundColor3 = Color3.fromRGB(10, 24, 40),
    Size = UDim2.fromOffset(48, 48),
    Position = UDim2.new(0, 60, 0, 120),
    Text = "migul",
    Font = Enum.Font.GothamBlack,
    TextColor3 = Color3.new(1,1,1),
    TextSize = 12,
    BorderSizePixel = 0,
    Visible = false,
})
Corner(MiniLogo, 24)
Stroke(MiniLogo, Color3.fromRGB(120, 200, 255), 1.5).Transparency = 0.3
MakeDraggable(MiniLogo, MiniLogo)

local function OpenMenu()
    MiniLogo.Visible = false
    MainFrame.Visible = true
    MainFrame.Size = UDim2.fromOffset(0, 0)
    MainFrame:TweenSize(UDim2.fromOffset(360 * State.Size, 470 * State.Size),
        Enum.EasingDirection.Out, Enum.EasingStyle.Quad, 0.25, true)
end

local function CloseMenu()
    MainFrame:TweenSize(UDim2.fromOffset(0, 0),
        Enum.EasingDirection.In, Enum.EasingStyle.Quad, 0.25, true)
    task.delay(0.25, function()
        MainFrame.Visible = false
        MiniLogo.Visible = true
    end)
end

MinBtn.MouseButton1Click:Connect(CloseMenu)
MiniLogo.MouseButton1Click:Connect(OpenMenu)

-- ==========================================================
--  TAB SWITCH
-- ==========================================================
for _, t in ipairs(TabList) do
    t.btn.MouseButton1Click:Connect(function() ShowPage(t.id) end)
end
ShowPage("ESP")

-- ==========================================================
--  ESP RENDERER
-- ==========================================================
local ESPFolder = New("Folder", { Name = "MigulESP", Parent = ScreenGui })
local ESPCache = {}

local function CreateESP(player)
    local draw = {}
    draw.Box = New("Frame", {
        Parent = ESPFolder, BackgroundTransparency = 1,
        BorderSizePixel = 0, Visible = false,
        BackgroundColor3 = Color3.new(0,0,0),
    })
    draw.BoxStroke = New("UIStroke", { Color = Color3.fromRGB(255,60,60), Thickness = 1.5, Parent = draw.Box })
    draw.Name = New("TextLabel", {
        Parent = ESPFolder, BackgroundTransparency = 1, Size = UDim2.fromOffset(200, 16),
        Font = Enum.Font.GothamBold, TextSize = 12, TextColor3 = Color3.new(1,1,1),
        TextStrokeTransparency = 0.4, Visible = false, Text = "",
    })
    draw.Info = New("TextLabel", {
        Parent = ESPFolder, BackgroundTransparency = 1, Size = UDim2.fromOffset(200, 14),
        Font = Enum.Font.Gotham, TextSize = 10, TextColor3 = Color3.fromRGB(230,230,230),
        TextStrokeTransparency = 0.4, Visible = false, Text = "",
    })
    draw.HealthBg = New("Frame", {
        Parent = ESPFolder, BackgroundColor3 = Color3.fromRGB(40,40,40),
        BorderSizePixel = 0, Visible = false,
    })
    draw.HealthBar = New("Frame", {
        Parent = draw.HealthBg, BackgroundColor3 = Color3.fromRGB(50,220,120),
        BorderSizePixel = 0, Size = UDim2.fromScale(1, 1),
    })
    draw.Line = New("Frame", {
        Parent = ESPFolder, BackgroundColor3 = Color3.fromRGB(255,80,80),
        BorderSizePixel = 0, Size = UDim2.new(0, 1, 0, 0), Visible = false,
    })
    ESPCache[player] = draw
    return draw
end

local function RemoveESP(player)
    local d = ESPCache[player]
    if d then
        for _, v in pairs(d) do if v and v.Destroy then v:Destroy() end end
        ESPCache[player] = nil
    end
end

for _, p in ipairs(Players:GetPlayers()) do if p ~= LP then CreateESP(p) end end
Players.PlayerAdded:Connect(function(p) if p ~= LP then CreateESP(p) end end)
Players.PlayerRemoving:Connect(function(p) RemoveESP(p) end)

local function GetCharacter(p)
    return p.Character or p.CharacterAdded:Wait()
end

local CountLabel = New("TextLabel", {
    Parent = ScreenGui,
    BackgroundColor3 = Color3.fromRGB(0,0,0),
    BackgroundTransparency = 0.4,
    Size = UDim2.fromOffset(160, 24),
    Position = UDim2.new(0.5, -80, 0, 10),
    Font = Enum.Font.GothamBold, TextSize = 11, TextColor3 = Color3.new(1,1,1),
    Text = "Đối thủ: 0", Visible = false,
})
Corner(CountLabel, 12)

local function GetLevelAndBounty(char)
    local level, bounty = "?", "?"
    local leaderstats = char:FindFirstChild("leaderstats")
    if leaderstats then
        local lv = leaderstats:FindFirstChild("Level")
        local bt = leaderstats:FindFirstChild("Bounty") or leaderstats:FindFirstChild("Belis")
        if lv then level = lv.Value end
        if bt then bounty = bt.Value end
    end
    return tostring(level), tostring(bounty)
end

local function WorldToScreen(pos)
    local sp, onScreen = camera:WorldToViewportPoint(pos)
    return Vector2.new(sp.X, sp.Y), onScreen, sp.Z
end

RunService.RenderStepped:Connect(function()
    local count = 0
    local enabled = State.ESP.Enabled

    if not enabled then
        CountLabel.Visible = false
        for _, d in pairs(ESPCache) do
            for _, v in pairs(d) do
                if v and v.Visible ~= nil then v.Visible = false end
            end
        end
        return
    end

    for player, draw in pairs(ESPCache) do
        local char = player.Character
        local hrp = char and char:FindFirstChild("HumanoidRootPart")
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        if hrp and hum and hum.Health > 0 then
            local head = char:FindFirstChild("Head") or hrp
            local topPos, onScreen1 = WorldToScreen(head.Position + Vector3.new(0, 1.2, 0))
            local botPos, onScreen2 = WorldToScreen(hrp.Position - Vector3.new(0, 3, 0))
            local myChar = LP.Character
            local myHRP = myChar and myChar:FindFirstChild("HumanoidRootPart")
            local dist = myHRP and (myHRP.Position - hrp.Position).Magnitude or 0

            if onScreen1 or onScreen2 then
                count = count + 1
                local height = math.abs(botPos.Y - topPos.Y)
                local width = height * 0.55
                local posX = topPos.X - width / 2
                local posY = topPos.Y

                -- Box
                draw.Box.Visible = State.ESP.Box
                draw.Box.Position = UDim2.fromOffset(posX, posY)
                draw.Box.Size = UDim2.fromOffset(width, height)

                -- Health
                draw.HealthBg.Visible = State.ESP.Health
                draw.HealthBg.Position = UDim2.fromOffset(posX - 6, posY)
                draw.HealthBg.Size = UDim2.fromOffset(4, height)
                local pct = hum.Health / math.max(hum.MaxHealth, 1)
                draw.HealthBar.Size = UDim2.new(1, 0, pct, 0)
                draw.HealthBar.Position = UDim2.new(0, 0, 1 - pct, 0)

                -- Name
                draw.Name.Visible = State.ESP.Name
                draw.Name.Position = UDim2.fromOffset(posX + width/2 - 100, posY - 18)
                draw.Name.Text = player.Name

                -- Info
                if State.ESP.Level or State.ESP.Bounty or State.ESP.Distance then
                    local lv, bt = GetLevelAndBounty(char)
                    local arr = {}
                    if State.ESP.Level then table.insert(arr, "Lv " .. lv) end
                    if State.ESP.Bounty then table.insert(arr, "$" .. bt) end
                    if State.ESP.Distance then table.insert(arr, math.floor(dist) .. "m") end
                    draw.Info.Text = table.concat(arr, " • ")
                    draw.Info.Visible = true
                    draw.Info.Position = UDim2.fromOffset(posX + width/2 - 100, posY + height + 2)
                else
                    draw.Info.Visible = false
                end

                -- Line
                draw.Line.Visible = State.ESP.Line
                if State.ESP.Line then
                    local vp = camera.ViewportSize
                    local from = Vector2.new(vp.X/2, vp.Y)
                    local to = Vector2.new(topPos.X, posY + height)
                    local diff = to - from
                    local len = diff.Magnitude
                    local angle = math.deg(math.atan2(diff.Y, diff.X))
                    draw.Line.Position = UDim2.fromOffset(from.X, from.Y)
                    draw.Line.Size = UDim2.new(0, len, 0, 1)
                    draw.Line.Rotation = angle
                end
            else
                for _, v in pairs(draw) do
                    if v and v.Visible ~= nil then v.Visible = false end
                end
            end
        else
            for _, v in pairs(draw) do
                if v and v.Visible ~= nil then v.Visible = false end
            end
        end
    end

    if State.ESP.Count then
        CountLabel.Visible = true
        CountLabel.Text = "Đối thủ: " .. count
    else
        CountLabel.Visible = false
    end
end)

-- ==========================================================
--  FOV CIRCLE
-- ==========================================================
local FOVCircle = New("Frame", {
    Parent = ScreenGui,
    BackgroundTransparency = 1,
    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.fromScale(0.5, 0.5),
    Size = UDim2.fromOffset(240, 240),
    Visible = false,
})
local FOVCorner = New("UICorner", { CornerRadius = UDim.new(1, 0) }, FOVCircle)
local FOVStroke = New("UIStroke", { Color = Color3.fromRGB(90,140,255), Thickness = 1.5, Transparency = 0.2 }, FOVCircle)

RunService.RenderStepped:Connect(function()
    if State.AIM.Enabled and State.AIM.ShowFOV then
        FOVCircle.Visible = true
        FOVCircle.Size = UDim2.fromOffset(State.FOV, State.FOV)
    else
        FOVCircle.Visible = false
    end
end)

-- ==========================================================
--  AIM LOGIC (đơn giản: khóa camera vào mục tiêu gần nhất trong FOV)
-- ==========================================================
local function GetNearestTargetInFOV()
    local myChar = LP.Character
    local myHRP = myChar and myChar:FindFirstChild("HumanoidRootPart")
    if not myHRP then return nil end
    local vp = camera.ViewportSize
    local center = Vector2.new(vp.X/2, vp.Y/2)
    local best, bestDist = nil, State.FOV / 2
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LP and p.Character then
            local hrp = p.Character:FindFirstChild("HumanoidRootPart")
            local hum = p.Character:FindFirstChildOfClass("Humanoid")
            if hrp and hum and hum.Health > 0 then
                local sp, onScreen = camera:WorldToViewportPoint(hrp.Position)
                if onScreen then
                    local d = (Vector2.new(sp.X, sp.Y) - center).Magnitude
                    if d < bestDist then
                        best, bestDist = p, d
                    end
                end
            end
        end
    end
    return best
end

RunService.RenderStepped:Connect(function()
    if not State.AIM.Enabled then return end
    local target = GetNearestTargetInFOV()
    if target then
        local hrp = target.Character and target.Character:FindFirstChild("HumanoidRootPart")
        if hrp then
            camera.CFrame = CFrame.lookAt(camera.CFrame.Position, hrp.Position)
        end
    end
end)

-- ==========================================================
--  AUTO: Haki / Race V4 (mô phỏng trigger, không gắn item)
-- ==========================================================
task.spawn(function()
    while true do
        task.wait(0.5)
        if State.AUTO.Ken or State.AUTO.Buso or State.AUTO.RaceV4 then
            local vim = game:GetService("VirtualInputManager")
            local function pressKey(k)
                pcall(function()
                    vim:SendKeyEvent(true, k, false, game)
                    task.wait(0.05)
                    vim:SendKeyEvent(false, k, false, game)
                end)
            end
            if State.AUTO.Ken    then pressKey(Enum.KeyCode.Z) end
            if State.AUTO.Buso   then pressKey(Enum.KeyCode.X) end
            if State.AUTO.RaceV4 then pressKey(Enum.KeyCode.Y) end
        end
    end
end)

-- ==========================================================
--  KHỞI TẠO
-- ==========================================================
ApplyTheme()
ApplyScale()
ApplyAlpha()
print("[MIGUL PRO] Đã load – Bounty Hunter V1.0")
