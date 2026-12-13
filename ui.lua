--[[
    MIGUL PRO – Bounty Hunter V1.1
    Blox Fruits • Delta VNG • White iOS Style
]]

local Players           = game:GetService("Players")
local RunService        = game:GetService("RunService")
local UserInputService  = game:GetService("UserInputService")
local VirtualUser       = game:GetService("VirtualUser")
local TweenService      = game:GetService("TweenService")

local LP     = Players.LocalPlayer
local camera = workspace.CurrentCamera

-- ==========================================================
--  STATE
-- ==========================================================
local State = {
    Theme = "Light",
    Size  = 1.0,
    Alpha = 1.0,
    FOV   = 150,

    ESP = {
        Enabled = true, Name = true, Level = true, Bounty = true,
        Health  = true, Distance = true, Box = true, Line = true, Count = true,
    },
    AIM = {
        Enabled = false, Melee = true, Sword = true, Fruit = true, Gun = true,
        ShowFOV = true, LockInFOV = true, AutoSkill = true,
    },
    MOVE = {
        WalkSpeed  = 16, JumpPower = 50, Enabled = false,
        AutoFly    = false, FlyHeight = 60,
    },
    COMBAT = {
        FastPunch  = false, PunchSpeed = 0.05,
        LongPunch  = false, RangeMulti = 2.5,
    },
    AUTO = { Ken = false, Buso = false, RaceV4 = false },
    Defaults = { Theme = "Light", Size = 1.0, Alpha = 1.0, FOV = 150 },
}

-- ==========================================================
--  THEME TRẮNG PASTEL
-- ==========================================================
local Themes = {
    Light = {
        Bg        = Color3.fromRGB(250, 251, 253),
        BgTab     = Color3.fromRGB(240, 242, 248),
        BgCard    = Color3.fromRGB(255, 255, 255),
        Stroke    = Color3.fromRGB(220, 224, 234),
        Text      = Color3.fromRGB(28, 32, 42),
        SubText   = Color3.fromRGB(120, 128, 145),
        Accent    = Color3.fromRGB(120, 160, 255),
        AccentDim = Color3.fromRGB(220, 232, 255),
        ToggleOn  = Color3.fromRGB(90, 200, 150),
        ToggleOff = Color3.fromRGB(210, 214, 224),
        CardBorder= Color3.fromRGB(235, 238, 245),
    },
    Dark = {
        Bg        = Color3.fromRGB(22, 24, 30),
        BgTab     = Color3.fromRGB(30, 33, 40),
        BgCard    = Color3.fromRGB(38, 42, 52),
        Stroke    = Color3.fromRGB(60, 66, 80),
        Text      = Color3.fromRGB(240, 242, 248),
        SubText   = Color3.fromRGB(160, 168, 184),
        Accent    = Color3.fromRGB(110, 150, 255),
        AccentDim = Color3.fromRGB(50, 80, 160),
        ToggleOn  = Color3.fromRGB(80, 220, 140),
        ToggleOff = Color3.fromRGB(70, 76, 90),
        CardBorder= Color3.fromRGB(52, 58, 70),
    },
}
local function C() return Themes[State.Theme] end

-- ==========================================================
--  SCREEN GUI
-- ==========================================================
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "MigulPro"
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.IgnoreGuiInset = true
pcall(function() ScreenGui.Parent = game:GetService("CoreGui") end)
if not ScreenGui.Parent then ScreenGui.Parent = LP:WaitForChild("PlayerGui") end

-- ==========================================================
--  HELPERS
-- ==========================================================
local function New(class, props, parent)
    local inst = Instance.new(class)
    for k, v in pairs(props or {}) do inst[k] = v end
    if parent then inst.Parent = parent end
    return inst
end
local function Corner(inst, r) New("UICorner", { CornerRadius = UDim.new(0, r or 12) }, inst) end
local function Stroke(inst, color, thickness, transparency)
    return New("UIStroke", {
        Color = color or C().Stroke,
        Thickness = thickness or 1,
        Transparency = transparency or 0.3,
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
    }, inst)
end
local function Pad(inst, all, all2)
    local v = all2 or all
    New("UIPadding", {
        PaddingTop    = UDim.new(0, all),
        PaddingBottom = UDim.new(0, v),
        PaddingLeft   = UDim.new(0, all),
        PaddingRight  = UDim.new(0, v),
    }, inst)
end

-- ==========================================================
--  MAIN FRAME (gọn hơn, đẹp hơn)
-- ==========================================================
local MainFrame = New("Frame", {
    Name = "MainFrame", Parent = ScreenGui,
    BackgroundColor3 = C().Bg, BorderSizePixel = 0,
    Size = UDim2.fromOffset(330, 430),
    Position = UDim2.new(0.5, -165, 0.5, -215),
    ClipsDescendants = true, Active = true,
}, ScreenGui)
Corner(MainFrame, 20)
local MainStroke = Stroke(MainFrame, C().Stroke, 1.5, 0.2)

-- shadow mềm
New("ImageLabel", {
    Parent = ScreenGui,
    BackgroundTransparency = 1,
    Image = "rbxassetid://1316045217",
    ImageColor3 = Color3.fromRGB(0,0,0),
    ImageTransparency = 0.75,
    ScaleType = Enum.ScaleType.Slice,
    SliceCenter = Rect.new(10, 10, 118, 118),
    Size = UDim2.new(1, 20, 1, 20),
    Position = UDim2.new(0, -10, 0, -10),
    ZIndex = MainFrame.ZIndex - 1,
})

-- Titlebar
local TitleBar = New("Frame", {
    Parent = MainFrame, BackgroundColor3 = C().BgTab,
    BorderSizePixel = 0, Size = UDim2.new(1, 0, 0, 52),
}, MainFrame)
Corner(TitleBar, 20)
New("Frame", { Parent = TitleBar, BackgroundColor3 = C().BgTab,
    BorderSizePixel = 0, Size = UDim2.new(1, 0, 0, 12), Position = UDim2.new(0,0,1,-12) })

local TitleLogo = New("TextLabel", {
    Parent = TitleBar, BackgroundColor3 = Color3.fromRGB(10, 24, 40),
    Size = UDim2.fromOffset(32, 32), Position = UDim2.new(0, 12, 0.5, -16),
    Text = "m", Font = Enum.Font.GothamBlack, TextColor3 = Color3.new(1,1,1),
    TextSize = 20, BorderSizePixel = 0,
}, TitleBar)
Corner(TitleLogo, 16)
Stroke(TitleLogo, C().Accent, 1, 0.5)

New("TextLabel", {
    Parent = TitleBar, BackgroundTransparency = 1,
    Size = UDim2.new(0.6, 0, 0, 16), Position = UDim2.new(0, 52, 0, 12),
    Text = "MIGUL PRO", Font = Enum.Font.GothamBold,
    TextColor3 = C().Text, TextSize = 13, TextXAlignment = Enum.TextXAlignment.Left,
})
New("TextLabel", {
    Parent = TitleBar, BackgroundTransparency = 1,
    Size = UDim2.new(0.6, 0, 0, 12), Position = UDim2.new(0, 52, 0, 28),
    Text = "BOUNTY HUNTER • V1.1", Font = Enum.Font.Gotham,
    TextColor3 = C().SubText, TextSize = 9, TextXAlignment = Enum.TextXAlignment.Left,
})

local MinBtn = New("TextButton", {
    Parent = TitleBar, BackgroundColor3 = C().BgCard,
    Size = UDim2.fromOffset(28, 28), Position = UDim2.new(1, -38, 0.5, -14),
    Text = "−", Font = Enum.Font.GothamBold, TextColor3 = C().Text,
    TextSize = 15, BorderSizePixel = 0, AutoButtonColor = false,
}, TitleBar)
Corner(MinBtn, 14)

-- ==========================================================
--  SIDEBAR
-- ==========================================================
local Sidebar = New("Frame", {
    Parent = MainFrame, BackgroundColor3 = C().BgTab,
    BorderSizePixel = 0, Size = UDim2.new(0, 68, 1, -52),
    Position = UDim2.new(0, 0, 0, 52),
}, MainFrame)

local TabList = {}
local function AddTab(id, icon, label)
    local btn = New("TextButton", {
        Parent = Sidebar, BackgroundColor3 = C().BgCard,
        Size = UDim2.new(1, -12, 0, 44),
        Position = UDim2.new(0, 6, 0, 6 + (#TabList * 50)),
        Text = "", BorderSizePixel = 0, AutoButtonColor = false,
    })
    Corner(btn, 12)
    Stroke(btn, C().Stroke, 1, 0.55)
    local ic = New("TextLabel", {
        Parent = btn, BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 20), Position = UDim2.new(0, 0, 0, 6),
        Text = icon, Font = Enum.Font.GothamBold, TextColor3 = C().Text, TextSize = 14,
    })
    local lb = New("TextLabel", {
        Parent = btn, BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 12), Position = UDim2.new(0, 0, 0, 26),
        Text = label, Font = Enum.Font.Gotham, TextColor3 = C().SubText, TextSize = 9,
    })
    table.insert(TabList, {btn = btn, id = id, icon = ic, label = lb})
end

AddTab("ESP",      "◎", "ESP")
AddTab("AIM",      "❖", "AIM")
AddTab("MOVE",     "➤", "DI CHUYỂN")
AddTab("COMBAT",   "⚔", "ĐẤM")
AddTab("AUTO",     "⟳", "AUTO")
AddTab("SETTINGS", "⚙", "CÀI ĐẶT")

-- ==========================================================
--  PANEL
-- ==========================================================
local Panel = New("Frame", {
    Parent = MainFrame, BackgroundColor3 = C().Bg,
    BorderSizePixel = 0, Size = UDim2.new(1, -68, 1, -52),
    Position = UDim2.new(0, 68, 0, 52), ClipsDescendants = true,
}, MainFrame)

local Scroll = New("ScrollingFrame", {
    Parent = Panel, BackgroundTransparency = 1,
    Size = UDim2.new(1, -12, 1, -12), Position = UDim2.new(0, 6, 0, 6),
    CanvasSize = UDim2.new(0, 0, 0, 0),
    AutomaticCanvasSize = Enum.AutomaticSize.Y,
    ScrollBarThickness = 3, ScrollBarImageColor3 = C().Accent,
    BorderSizePixel = 0,
}, Panel)
New("UIListLayout", { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }, Scroll)

local Pages = {}
local function NewPage(id)
    local f = New("Frame", {
        Parent = Scroll, BackgroundTransparency = 1,
        Size = UDim2.new(1, -4, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, Visible = false,
    })
    New("UIListLayout", { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }, f)
    Pages[id] = f
end
for _, id in ipairs({"ESP","AIM","MOVE","COMBAT","AUTO","SETTINGS"}) do NewPage(id) end

local function ShowPage(id)
    for k, v in pairs(Pages) do v.Visible = (k == id) end
    for _, t in ipairs(TabList) do
        local a = (t.id == id)
        t.btn.BackgroundColor3 = a and C().Accent or C().BgCard
        t.icon.TextColor3 = a and Color3.new(1,1,1) or C().Text
        t.label.TextColor3 = a and Color3.new(1,1,1) or C().SubText
    end
end

-- ==========================================================
--  WIDGETS
-- ==========================================================
local function Card(page, title)
    local c = New("Frame", {
        Parent = page, BackgroundColor3 = C().BgCard,
        BorderSizePixel = 0, Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
    })
    Corner(c, 14)
    Stroke(c, C().CardBorder, 1, 0.2)
    local pad = New("Frame", {
        Parent = c, BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
    })
    Pad(pad, 10)
    New("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, pad)
    if title then
        New("TextLabel", {
            Parent = pad, BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 14), Text = title,
            Font = Enum.Font.GothamBold, TextColor3 = C().SubText, TextSize = 9,
            TextXAlignment = Enum.TextXAlignment.Left,
        })
    end
    return pad
end

local function ToggleRow(parent, labelText, get, set)
    local row = New("Frame", { Parent = parent, BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 28) })
    New("TextLabel", {
        Parent = row, BackgroundTransparency = 1,
        Size = UDim2.new(1, -50, 1, 0), Text = labelText,
        Font = Enum.Font.Gotham, TextColor3 = C().Text, TextSize = 11,
        TextXAlignment = Enum.TextXAlignment.Left,
    })
    local track = New("TextButton", {
        Parent = row,
        BackgroundColor3 = get() and C().ToggleOn or C().ToggleOff,
        Size = UDim2.fromOffset(38, 20), Position = UDim2.new(1, -38, 0.5, -10),
        Text = "", BorderSizePixel = 0, AutoButtonColor = false,
    })
    Corner(track, 10)
    local knob = New("Frame", {
        Parent = track, BackgroundColor3 = Color3.new(1,1,1),
        Size = UDim2.fromOffset(16, 16),
        Position = get() and UDim2.new(1, -17, 0.5, -8) or UDim2.new(0, 1, 0.5, -8),
        BorderSizePixel = 0,
    })
    Corner(knob, 8)
    local function refresh()
        local on = get()
        track.BackgroundColor3 = on and C().ToggleOn or C().ToggleOff
        knob:TweenPosition(on and UDim2.new(1, -17, 0.5, -8) or UDim2.new(0, 1, 0.5, -8),
            Enum.EasingDirection.Out, Enum.EasingStyle.Quad, 0.2, true)
    end
    track.MouseButton1Click:Connect(function() set(not get()); refresh() end)
    return row
end

local function SliderRow(parent, labelText, minV, maxV, get, set)
    local row = New("Frame", { Parent = parent, BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 42) })
    local lbl = New("TextLabel", {
        Parent = row, BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 14),
        Text = labelText .. ": " .. tostring(math.floor(get())),
        Font = Enum.Font.Gotham, TextColor3 = C().Text, TextSize = 10,
        TextXAlignment = Enum.TextXAlignment.Left,
    })
    local bar = New("Frame", {
        Parent = row, BackgroundColor3 = C().ToggleOff,
        Size = UDim2.new(1, 0, 0, 6), Position = UDim2.new(0, 0, 0, 22),
        BorderSizePixel = 0,
    })
    Corner(bar, 3)
    local fill = New("Frame", {
        Parent = bar, BackgroundColor3 = C().Accent,
        Size = UDim2.fromScale((get() - minV) / (maxV - minV), 1),
        BorderSizePixel = 0,
    })
    Corner(fill, 3)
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
            dragging = true; setFromX(i.Position.X)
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

local function ButtonRow(parent, text, cb)
    local btn = New("TextButton", {
        Parent = parent, BackgroundColor3 = C().Accent,
        Size = UDim2.new(1, 0, 0, 30), Text = text,
        Font = Enum.Font.GothamBold, TextColor3 = Color3.new(1,1,1),
        TextSize = 11, BorderSizePixel = 0, AutoButtonColor = false,
    })
    Corner(btn, 10)
    btn.MouseButton1Click:Connect(cb)
    return btn
end

-- ==========================================================
--  TAB ESP
-- ==========================================================
do
    local c = Card(Pages["ESP"], "ĐỊNH VỊ")
    ToggleRow(c, "Bật ESP",         function() return State.ESP.Enabled  end, function(v) State.ESP.Enabled  = v end)
    ToggleRow(c, "Hiện tên",        function() return State.ESP.Name     end, function(v) State.ESP.Name     = v end)
    ToggleRow(c, "Hiện Level",      function() return State.ESP.Level    end, function(v) State.ESP.Level    = v end)
    ToggleRow(c, "Hiện Bounty",     function() return State.ESP.Bounty   end, function(v) State.ESP.Bounty   = v end)
    ToggleRow(c, "Hiện máu",        function() return State.ESP.Health   end, function(v) State.ESP.Health   = v end)
    ToggleRow(c, "Hiện khoảng cách",function() return State.ESP.Distance end, function(v) State.ESP.Distance = v end)
    ToggleRow(c, "Khung đối thủ",   function() return State.ESP.Box      end, function(v) State.ESP.Box      = v end)
    ToggleRow(c, "Đường định vị",   function() return State.ESP.Line     end, function(v) State.ESP.Line     = v end)
    ToggleRow(c, "Đếm đối thủ",     function() return State.ESP.Count    end, function(v) State.ESP.Count    = v end)
end

-- ==========================================================
--  TAB AIM
-- ==========================================================
do
    local c = Card(Pages["AIM"], "HỖ TRỢ NGẮM")
    ToggleRow(c, "Bật Aim Skill",  function() return State.AIM.Enabled  end, function(v) State.AIM.Enabled  = v end)
    ToggleRow(c, "Aim võ",         function() return State.AIM.Melee    end, function(v) State.AIM.Melee    = v end)
    ToggleRow(c, "Aim kiếm",       function() return State.AIM.Sword    end, function(v) State.AIM.Sword    = v end)
    ToggleRow(c, "Aim trái",       function() return State.AIM.Fruit    end, function(v) State.AIM.Fruit    = v end)
    ToggleRow(c, "Aim súng",       function() return State.AIM.Gun      end, function(v) State.AIM.Gun      = v end)
    ToggleRow(c, "Auto chiêu khi trong FOV", function() return State.AIM.AutoSkill end, function(v) State.AIM.AutoSkill = v end)
    ToggleRow(c, "Chỉ khóa trong FOV", function() return State.AIM.LockInFOV end, function(v) State.AIM.LockInFOV = v end)
    local c2 = Card(Pages["AIM"], "VÒNG FOV")
    ToggleRow(c2, "Hiện vòng FOV", function() return State.AIM.ShowFOV end, function(v) State.AIM.ShowFOV = v end)
    SliderRow(c2, "Bán kính FOV", 60, 500,
        function() return State.FOV end, function(v) State.FOV = v end)
end

-- ==========================================================
--  TAB DI CHUYỂN
-- ==========================================================
do
    local c = Card(Pages["MOVE"], "DI CHUYỂN")
    ToggleRow(c, "Bật Speed",    function() return State.MOVE.Enabled end, function(v) State.MOVE.Enabled = v; ApplySpeed() end)
    SliderRow(c, "Tốc chạy",       16, 200,
        function() return State.MOVE.WalkSpeed end,
        function(v) State.MOVE.WalkSpeed = v; ApplySpeed() end)
    SliderRow(c, "Độ nhảy cao",    50, 300,
        function() return State.MOVE.JumpPower end,
        function(v) State.MOVE.JumpPower = v; ApplyJump() end)
    local c2 = Card(Pages["MOVE"], "TỰ BAY (khi bị đánh)")
    ToggleRow(c2, "Bật Auto Fly",  function() return State.MOVE.AutoFly end, function(v) State.MOVE.AutoFly = v end)
    SliderRow(c2, "Độ cao bay",    20, 150,
        function() return State.MOVE.FlyHeight end,
        function(v) State.MOVE.FlyHeight = v end)
end

-- ==========================================================
--  TAB ĐẤM
-- ==========================================================
do
    local c = Card(Pages["COMBAT"], "ĐẤM")
    ToggleRow(c, "Đấm nhanh",      function() return State.COMBAT.FastPunch end, function(v) State.COMBAT.FastPunch = v end)
    SliderRow(c, "Tốc đấm (giây)", 1, 20,
        function() return math.floor(State.COMBAT.PunchSpeed * 100) end,
        function(v) State.COMBAT.PunchSpeed = v / 100 end)
    local c2 = Card(Pages["COMBAT"], "ĐẤM XA")
    ToggleRow(c2, "Bật đấm xa",   function() return State.COMBAT.LongPunch end, function(v) State.COMBAT.LongPunch = v; ApplyPunchRange() end)
    SliderRow(c2, "Hệ số tầm xa", 10, 60,
        function() return math.floor(State.COMBAT.RangeMulti * 10) end,
        function(v) State.COMBAT.RangeMulti = v / 10; ApplyPunchRange() end)
end

-- ==========================================================
--  TAB AUTO
-- ==========================================================
do
    local c = Card(Pages["AUTO"], "HAKI & TỘC")
    ToggleRow(c, "Haki quan sát (Ken)",  function() return State.AUTO.Ken    end, function(v) State.AUTO.Ken = v end)
    ToggleRow(c, "Haki vũ trang (Buso)", function() return State.AUTO.Buso   end, function(v) State.AUTO.Buso = v end)
    ToggleRow(c, "Tộc V4 (Awaken)",      function() return State.AUTO.RaceV4 end, function(v) State.AUTO.RaceV4 = v end)
end

-- ==========================================================
--  TAB SETTINGS
-- ==========================================================
do
    local c = Card(Pages["SETTINGS"], "GIAO DIỆN")
    ToggleRow(c, "Chế độ tối",
        function() return State.Theme == "Dark" end,
        function(v) State.Theme = v and "Dark" or "Light"; ApplyTheme() end)
    SliderRow(c, "Kích thước menu", 70, 130,
        function() return State.Size * 100 end,
        function(v) State.Size = v / 100; ApplyScale() end)
    SliderRow(c, "Độ trong suốt", 40, 100,
        function() return State.Alpha * 100 end,
        function(v) State.Alpha = v / 100; ApplyAlpha() end)
    ButtonRow(c, "Khôi phục mặc định", function()
        for k, v in pairs(State.Defaults) do State[k] = v end
        ApplyTheme(); ApplyScale(); ApplyAlpha()
    end)
end

-- ==========================================================
--  APPLY FUNCTIONS
-- ==========================================================
function ApplyTheme()
    local c = C()
    MainFrame.BackgroundColor3 = c.Bg
    TitleBar.BackgroundColor3  = c.BgTab
    Sidebar.BackgroundColor3   = c.BgTab
    Panel.BackgroundColor3     = c.Bg
    MainStroke.Color = c.Stroke
    for _, t in ipairs(TabList) do
        local isActive = Pages[t.id] and Pages[t.id].Visible
        t.btn.BackgroundColor3 = isActive and c.Accent or c.BgCard
        t.icon.TextColor3  = isActive and Color3.new(1,1,1) or c.Text
        t.label.TextColor3 = isActive and Color3.new(1,1,1) or c.SubText
    end
end

function ApplyScale()
    MainFrame.Size = UDim2.fromOffset(330 * State.Size, 430 * State.Size)
end

function ApplyAlpha()
    MainFrame.BackgroundTransparency = 1 - State.Alpha
end

function ApplySpeed()
    local char = LP.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if hum and State.MOVE.Enabled then
        pcall(function() hum.WalkSpeed = State.MOVE.WalkSpeed end)
    end
end

function ApplyJump()
    local char = LP.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if hum and State.MOVE.Enabled then
        pcall(function() hum.JumpPower = State.MOVE.JumpPower end)
    end
end

function ApplyPunchRange()
    local char = LP.Character
    if not char then return end
    local tool = char:FindFirstChildOfClass("Tool")
    if tool and State.COMBAT.LongPunch then
        local handle = tool:FindFirstChild("Handle")
        if handle then
            pcall(function()
                handle.Size = Vector3.new(
                    handle.Size.X * State.COMBAT.RangeMulti,
                    handle.Size.Y * State.COMBAT.RangeMulti,
                    handle.Size.Z * State.COMBAT.RangeMulti
                )
                handle.Transparency = 1
                handle.CanCollide = false
            end)
        end
    end
end

-- ==========================================================
--  DRAG
-- ==========================================================
local function MakeDraggable(frame, handle)
    local dragging, dragStart, startPos
    handle.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1
        or i.UserInputType == Enum.UserInputType.Touch then
            dragging = true; dragStart = i.Position; startPos = frame.Position
        end
    end)
    UserInputService.InputChanged:Connect(function(i)
        if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement
        or i.UserInputType == Enum.UserInputType.Touch) then
            local d = i.Position - dragStart
            frame.Position = UDim2.new(
                startPos.X.Scale, startPos.X.Offset + d.X,
                startPos.Y.Scale, startPos.Y.Offset + d.Y)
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
    Parent = ScreenGui, BackgroundColor3 = Color3.fromRGB(10, 24, 40),
    Size = UDim2.fromOffset(48, 48), Position = UDim2.new(0, 40, 0, 100),
    Text = "migul", Font = Enum.Font.GothamBlack,
    TextColor3 = Color3.new(1,1,1), TextSize = 11, BorderSizePixel = 0, Visible = false,
})
Corner(MiniLogo, 24)
Stroke(MiniLogo, C().Accent, 1.5, 0.3)
MakeDraggable(MiniLogo, MiniLogo)

local function OpenMenu()
    MiniLogo.Visible = false
    MainFrame.Visible = true
    MainFrame.Size = UDim2.fromOffset(0, 0)
    MainFrame:TweenSize(UDim2.fromOffset(330 * State.Size, 430 * State.Size),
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

for _, t in ipairs(TabList) do
    t.btn.MouseButton1Click:Connect(function() ShowPage(t.id) end)
end
ShowPage("ESP")

-- ==========================================================
--  BỘ ĐẾM ĐỐI THỦ (TRÊN CÙNG MÀN HÌNH)
-- ==========================================================
local CountLabel = New("TextLabel", {
    Parent = ScreenGui, BackgroundColor3 = Color3.fromRGB(255, 255, 255),
    BackgroundTransparency = 0.15, Size = UDim2.fromOffset(200, 28),
    Position = UDim2.new(0.5, -100, 0, 12),
    Font = Enum.Font.GothamBold, TextSize = 12, TextColor3 = Color3.fromRGB(30, 34, 44),
    Text = "◎ Đối thủ gần: 0", Visible = true,
})
Corner(CountLabel, 14)
Stroke(CountLabel, Color3.fromRGB(200, 210, 230), 1, 0.3)

-- ==========================================================
--  ESP RENDERER (BillboardGui)
-- ==========================================================
local ESPCache = {}

local function CreateESP(plr)
    if plr == LP then return end
    local draw = {}
    draw.Billboard = New("BillboardGui", {
        Name = "MigulESP_" .. plr.Name, Parent = ScreenGui,
        Size = UDim2.fromOffset(180, 80), StudsOffset = Vector3.new(0, 3, 0),
        AlwaysOnTop = true, Enabled = true, Adornee = nil,
        MaxDistance = 500,
    })
    draw.Box = New("Frame", {
        Parent = draw.Billboard, BackgroundTransparency = 1,
        Size = UDim2.fromScale(1, 1), Position = UDim2.fromScale(0, 0),
    })
    draw.BoxStroke = New("UIStroke", { Color = Color3.fromRGB(255,90,90), Thickness = 1.5, Parent = draw.Box })

    draw.Name = New("TextLabel", {
        Parent = draw.Billboard, BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 14), Position = UDim2.new(0, 0, 0, -16),
        Font = Enum.Font.GothamBold, TextSize = 11, TextColor3 = Color3.new(1,1,1),
        TextStrokeTransparency = 0.3, Text = plr.Name,
    })
    draw.Info = New("TextLabel", {
        Parent = draw.Billboard, BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 12), Position = UDim2.new(0, 0, 1, 4),
        Font = Enum.Font.Gotham, TextSize = 10, TextColor3 = Color3.fromRGB(230,230,230),
        TextStrokeTransparency = 0.3, Text = "",
    })
    draw.HealthBill = New("BillboardGui", {
        Parent = ScreenGui, Size = UDim2.fromOffset(60, 6),
        StudsOffset = Vector3.new(0, 2.3, 0), AlwaysOnTop = true, MaxDistance = 500,
    })
    draw.HealthBg = New("Frame", {
        Parent = draw.HealthBill, BackgroundColor3 = Color3.fromRGB(30,30,30),
        Size = UDim2.fromScale(1, 1), BorderSizePixel = 0,
    })
    Corner(draw.HealthBg, 3)
    draw.HealthFill = New("Frame", {
        Parent = draw.HealthBg, BackgroundColor3 = Color3.fromRGB(60, 220, 120),
        Size = UDim2.fromScale(1, 1), BorderSizePixel = 0,
    })
    Corner(draw.HealthFill, 3)

    draw.Line = New("Frame", {
        Parent = ScreenGui, BackgroundColor3 = Color3.fromRGB(255,120,120),
        BorderSizePixel = 0, Size = UDim2.new(0, 1, 0, 0), Visible = false,
    })

    ESPCache[plr] = draw
end

local function RemoveESP(plr)
    local d = ESPCache[plr]
    if d then
        for _, v in pairs(d) do if v and v.Destroy then v:Destroy() end end
        ESPCache[plr] = nil
    end
end

for _, p in ipairs(Players:GetPlayers()) do CreateESP(p) end
Players.PlayerAdded:Connect(CreateESP)
Players.PlayerRemoving:Connect(RemoveESP)

local function WorldToScreen(pos)
    local sp, onScreen = camera:WorldToViewportPoint(pos)
    return Vector2.new(sp.X, sp.Y), onScreen, sp.Z
end

local function GetLevelAndBounty(char)
    local level, bounty = "?", "?"
    local ls = char:FindFirstChild("leaderstats")
    if ls then
        local lv = ls:FindFirstChild("Level")
        local bt = ls:FindFirstChild("Bounty") or ls:FindFirstChild("Belis")
        if lv then level = lv.Value end
        if bt then bounty = bt.Value end
    end
    return tostring(level), tostring(bounty)
end

RunService.RenderStepped:Connect(function()
    local count = 0
    if not State.ESP.Enabled then
        for _, d in pairs(ESPCache) do
            if d.Billboard then d.Billboard.Enabled = false end
            if d.HealthBill then d.HealthBill.Enabled = false end
            if d.Line then d.Line.Visible = false end
        end
        CountLabel.Text = "◎ Đối thủ gần: 0"
        return
    end

    local vp = camera.ViewportSize
    local center = Vector2.new(vp.X/2, vp.Y/2)

    for plr, d in pairs(ESPCache) do
        local char = plr.Character
        local hrp  = char and char:FindFirstChild("HumanoidRootPart")
        local hum  = char and char:FindFirstChildOfClass("Humanoid")
        if hrp and hum and hum.Health > 0 then
            local dist = (camera.CFrame.Position - hrp.Position).Magnitude
            d.Billboard.Adornee = hrp
            d.HealthBill.Adornee = hrp
            d.Billboard.Enabled = true
            d.HealthBill.Enabled = State.ESP.Health

            d.Name.Visible = State.ESP.Name
            d.Name.Text = plr.Name
            d.Box.Visible = State.ESP.Box

            local lv, bt = GetLevelAndBounty(char)
            local arr = {}
            if State.ESP.Level    then table.insert(arr, "Lv " .. lv) end
            if State.ESP.Bounty   then table.insert(arr, "$" .. bt) end
            if State.ESP.Distance then table.insert(arr, math.floor(dist) .. "m") end
            d.Info.Text = table.concat(arr, " • ")
            d.Info.Visible = #arr > 0

            local pct = math.clamp(hum.Health / math.max(hum.MaxHealth, 1), 0, 1)
            d.HealthFill.Size = UDim2.fromScale(pct, 1)
            d.HealthFill.BackgroundColor3 = Color3.fromRGB(
                math.floor(255 * (1 - pct)), math.floor(220 * pct), 90)

            -- Line
            if State.ESP.Line then
                local sp, on = WorldToScreen(hrp.Position)
                if on then
                    local from = Vector2.new(vp.X/2, vp.Y)
                    local diff = sp - from
                    local len = diff.Magnitude
                    local ang = math.deg(math.atan2(diff.Y, diff.X))
                    d.Line.Position = UDim2.fromOffset(from.X, from.Y)
                    d.Line.Size = UDim2.new(0, len, 0, 1)
                    d.Line.Rotation = ang
                    d.Line.Visible = true
                else
                    d.Line.Visible = false
                end
            else
                d.Line.Visible = false
            end

            if dist <= State.FOV / 2 then count = count + 1 end
        else
            d.Billboard.Enabled = false
            d.HealthBill.Enabled = false
            d.Line.Visible = false
        end
    end

    if State.ESP.Count then
        CountLabel.Visible = true
        CountLabel.Text = "◎ Đối thủ trong FOV: " .. count
    else
        CountLabel.Visible = false
    end
end)

-- ==========================================================
--  FOV CIRCLE
-- ==========================================================
local FOVCircle = New("Frame", {
    Parent = ScreenGui, BackgroundTransparency = 1,
    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.fromScale(0.5, 0.5),
    Size = UDim2.fromOffset(240, 240), Visible = false,
})
New("UICorner", { CornerRadius = UDim.new(1, 0) }, FOVCircle)
New("UIStroke", { Color = Color3.fromRGB(120,160,255), Thickness = 1.5, Transparency = 0.2 }, FOVCircle)

RunService.RenderStepped:Connect(function()
    if State.AIM.Enabled and State.AIM.ShowFOV then
        FOVCircle.Visible = true
        FOVCircle.Size = UDim2.fromOffset(State.FOV, State.FOV)
    else
        FOVCircle.Visible = false
    end
end)

-- ==========================================================
--  AIM (xoay camera trong FOV, KHÔNG khóa)
-- ==========================================================
local function GetNearestTargetInFOV()
    local vp = camera.ViewportSize
    local center = Vector2.new(vp.X/2, vp.Y/2)
    local best, bestDist = nil, State.FOV / 2
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LP and p.Character then
            local hrp = p.Character:FindFirstChild("HumanoidRootPart")
            local hum = p.Character:FindFirstChildOfClass("Humanoid")
            if hrp and hum and hum.Health > 0 then
                local sp, on = camera:WorldToViewportPoint(hrp.Position)
                if on then
                    local d = (Vector2.new(sp.X, sp.Y) - center).Magnitude
                    if d < bestDist then best, bestDist = p, d end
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
            -- Xoay mềm camera về hướng mục tiêu, KHÔNG khóa cứng
            local goalCF = CFrame.lookAt(camera.CFrame.Position, hrp.Position)
            camera.CFrame = camera.CFrame:Lerp(goalCF, 0.15)
        end
    end
end)

-- ==========================================================
--  AUTO CHIÊU KHI MỤC TIÊU TRONG FOV (AIM SKILL)
-- ==========================================================
local vim = game:GetService("VirtualInputManager")
local function PressKey(code)
    pcall(function()
        vim:SendKeyEvent(true,  code, false, game); task.wait(0.05)
        vim:SendKeyEvent(false, code, false, game)
    end)
end
local function ClickMouse()
    pcall(function()
        vim:SendMouseButtonEvent(0, 0, 0, true,  game, 0)
        task.wait(0.02)
        vim:SendMouseButtonEvent(0, 0, 0, false, game, 0)
    end)
end

task.spawn(function()
    while task.wait(0.15) do
        if not State.AIM.Enabled or not State.AIM.AutoSkill then continue end
        local target = GetNearestTargetInFOV()
        if not target then continue end
        local char = LP.Character
        local tool = char and char:FindFirstChildOfClass("Tool")
        if not tool then continue end
        local isMelee = (tool.ToolType == Enum.ToolType.Melee)
        local isGun   = (tool.ToolType == Enum.ToolType.ShortRange
                      or tool.ToolType == Enum.ToolType.Ranged)
        if (isMelee and State.AIM.Melee) or (isGun and State.AIM.Gun)
        or (not isMelee and not isGun and (State.AIM.Sword or State.AIM.Fruit)) then
            ClickMouse()
            for _, k in ipairs({Enum.KeyCode.Z, Enum.KeyCode.X, Enum.KeyCode.C}) do
                PressKey(k)
            end
        end
    end
end)

-- ==========================================================
--  AUTO HAKI / TỘC V4
-- ==========================================================
task.spawn(function()
    while task.wait(0.5) do
        local char = LP.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        if not hum or hum.Health <= 0 then continue end
        if State.AUTO.Ken then
            PressKey(Enum.KeyCode.Z)
        end
        if State.AUTO.Buso then
            PressKey(Enum.KeyCode.X)
        end
        if State.AUTO.RaceV4 then
            -- chuỗi awaken: V -> chờ -> Y
            PressKey(Enum.KeyCode.V)
            task.wait(1.5)
            PressKey(Enum.KeyCode.Y)
        end
    end
end)

-- ==========================================================
--  SPEED / JUMP / AUTO FLY
-- ==========================================================
local flying = false
local flyBodyVel, flyBodyGyro

local function StopFly()
    flying = false
    if flyBodyVel then flyBodyVel:Destroy(); flyBodyVel = nil end
    if flyBodyGyro then flyBodyGyro:Destroy(); flyBodyGyro = nil end
end

local function StartFly()
    local char = LP.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    if not hrp then return end
    flying = true
    flyBodyVel = Instance.new("BodyVelocity")
    flyBodyVel.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
    flyBodyVel.Velocity = Vector3.new(0, 0, 0)
    flyBodyVel.Parent = hrp
    flyBodyGyro = Instance.new("BodyGyro")
    flyBodyGyro.MaxTorque = Vector3.new(math.huge, math.huge, math.huge)
    flyBodyGyro.D = 50
    flyBodyGyro.P = 1000
    flyBodyGyro.CFrame = hrp.CFrame
    flyBodyGyro.Parent = hrp
    local baseY = hrp.Position.Y
    task.spawn(function()
        while flying and hrp.Parent do
            task.wait(0.05)
            hrp.CFrame = CFrame.new(hrp.Position.X, baseY + State.MOVE.FlyHeight, hrp.Position.Z)
        end
    end)
end

-- Auto fly khi mất máu
local lastHealth = nil
task.spawn(function()
    while task.wait(0.3) do
        local char = LP.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        if hum then
            if State.MOVE.AutoFly then
                if lastHealth and hum.Health < lastHealth - 5 and not flying then
                    StartFly()
                elseif flying and hum.Health >= (lastHealth or hum.Health) then
                    task.wait(2)
                    StopFly()
                end
            elseif flying then
                StopFly()
            end
            lastHealth = hum.Health
        end
        if State.MOVE.Enabled and hum then
            pcall(function()
                hum.WalkSpeed  = State.MOVE.WalkSpeed
                hum.JumpPower  = State.MOVE.JumpPower
                hum.UseJumpPower = true
            end)
        end
    end
end)

-- ==========================================================
--  ĐẤM NHANH
-- ==========================================================
task.spawn(function()
    while task.wait(State.COMBAT.PunchSpeed) do
        if State.COMBAT.FastPunch then
            pcall(function() ClickMouse() end)
        end
    end
end)

-- ==========================================================
--  ĐẤM XA (áp dụng khi đổi tool)
-- ==========================================================
LP.CharacterAdded:Connect(function(char)
    local hum = char:WaitForChild("Humanoid")
    hum.ChildAdded:Connect(function(c) if c:IsA("Tool") then task.wait(0.1); ApplyPunchRange() end end)
end)
if LP.Character then
    local char = LP.Character
        local hum = char:FindFirstChildOfClass("Humanoid")
    if hum then
        hum.ChildAdded:Connect(function(c) if c:IsA("Tool") then task.wait(0.1); ApplyPunchRange() end end)
    end
    task.wait(0.5)
    ApplyPunchRange()
end

-- ==========================================================
--  RESPAWN: reset speed/jump khi chết
-- ==========================================================
LP.CharacterAdded:Connect(function(char)
    local hum = char:WaitForChild("Humanoid")
    task.wait(1)
    if State.MOVE.Enabled and hum then
        pcall(function()
            hum.WalkSpeed  = State.MOVE.WalkSpeed
            hum.JumpPower  = State.MOVE.JumpPower
            hum.UseJumpPower = true
        end)
    end
end)

-- ==========================================================
--  KHỞI TẠO
-- ==========================================================
ApplyTheme()
ApplyScale()
ApplyAlpha()
print("[MIGUL PRO] V1.1 đã load – Bounty Hunter")
