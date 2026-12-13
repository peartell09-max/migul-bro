--[[
    MIGUL PRO – Bounty Hunter V1.2
    Blox Fruits • Delta VNG • Clean iOS Style
]]

local Players          = game:GetService("Players")
local RunService       = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService     = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local VirtualInputManager = game:GetService("VirtualInputManager")

local LP     = Players.LocalPlayer
local camera = workspace.CurrentCamera

local FOV_COLORS = {
    { Name = "Xanh dương", Color = Color3.fromRGB(70, 135, 255) },
    { Name = "Đỏ",         Color = Color3.fromRGB(255, 75, 85)  },
    { Name = "Xanh ngọc",  Color = Color3.fromRGB(35, 195, 155) },
    { Name = "Tím",        Color = Color3.fromRGB(155, 95, 255) },
    { Name = "Vàng",       Color = Color3.fromRGB(245, 175, 35) },
}

-- ==========================================================
--  STATE
-- ==========================================================
local State = {
    Theme     = "Light",
    Size      = 1.0,
    Alpha     = 0.96,
    FOV       = 150,
    FOVColorIndex = 1,

    ESP = {
        Enabled  = true,
        Name     = true,
        Level    = true,
        Bounty   = true,
        Health   = true,
        Distance = true,
        Box      = true,
        Line     = true,
        Count    = true,
    },
    AIM = {
        Enabled   = false,
        Melee     = true,
        Sword     = true,
        Fruit     = true,
        Gun       = true,
        ShowFOV   = true,
        LockInFOV = true,
        AutoSkill = true,
    },
    MOVE = {
        WalkSpeed = 16,
        JumpPower = 50,
        Enabled   = false,
        AutoFly   = false,
        FlyHeight = 45,
    },
    COMBAT = {
        FastPunch  = false,
        PunchSpeed = 0.08,
        LongPunch  = false,
        RangeMulti = 1.8,
    },
    AUTO = {
        Ken    = false,
        Buso   = false,
        RaceV4 = false,
    },
    Defaults = {
        Theme = "Light",
        Size = 1.0,
        Alpha = 0.96,
        FOV = 150,
        FOVColorIndex = 1,
    },
}

-- ==========================================================
--  THEME
-- ==========================================================
local Themes = {
    Light = {
        Bg         = Color3.fromRGB(246, 248, 252),
        BgTab      = Color3.fromRGB(255, 255, 255),
        BgCard     = Color3.fromRGB(255, 255, 255),
        Stroke     = Color3.fromRGB(218, 224, 236),
        Text       = Color3.fromRGB(24, 28, 38),
        SubText    = Color3.fromRGB(115, 124, 142),
        Accent     = Color3.fromRGB(58, 123, 255),
        ToggleOn   = Color3.fromRGB(52, 199, 89),
        ToggleOff  = Color3.fromRGB(214, 219, 230),
        CardBorder = Color3.fromRGB(228, 233, 244),
    },
    Dark = {
        Bg         = Color3.fromRGB(20, 23, 30),
        BgTab      = Color3.fromRGB(26, 30, 38),
        BgCard     = Color3.fromRGB(34, 39, 49),
        Stroke     = Color3.fromRGB(56, 63, 78),
        Text       = Color3.fromRGB(242, 245, 250),
        SubText    = Color3.fromRGB(150, 159, 176),
        Accent     = Color3.fromRGB(78, 140, 255),
        ToggleOn   = Color3.fromRGB(48, 209, 88),
        ToggleOff  = Color3.fromRGB(66, 73, 88),
        CardBorder = Color3.fromRGB(48, 55, 68),
    },
}

local function C()
    return Themes[State.Theme]
end

local function GetFOVColor()
    local item = FOV_COLORS[State.FOVColorIndex] or FOV_COLORS[1]
    return item.Color, item.Name
end

-- ==========================================================
--  GUI PARENT & CLEANUP
-- ==========================================================
local function GetGuiParent()
    local ok, h = pcall(function() return gethui and gethui() end)
    if ok and h then return h end
    ok, h = pcall(function() return game:GetService("CoreGui") end)
    if ok and h then return h end
    return LP:WaitForChild("PlayerGui")
end

local GuiParent = GetGuiParent()
if GuiParent:FindFirstChild("MigulPro") then
    GuiParent.MigulPro:Destroy()
end

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "MigulPro"
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.IgnoreGuiInset = true
ScreenGui.Parent = GuiParent

-- ==========================================================
--  HELPERS
-- ==========================================================
local function New(class, props, parent)
    local inst = Instance.new(class)
    for k, v in pairs(props or {}) do
        inst[k] = v
    end
    if parent then inst.Parent = parent end
    return inst
end

local function Corner(inst, r)
    return New("UICorner", { CornerRadius = UDim.new(0, r or 12) }, inst)
end

local function Stroke(inst, color, thickness, transparency)
    return New("UIStroke", {
        Color = color or C().Stroke,
        Thickness = thickness or 1,
        Transparency = transparency or 0.25,
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
    }, inst)
end

local function Pad(inst, t, b, l, r)
    return New("UIPadding", {
        PaddingTop    = UDim.new(0, t or 10),
        PaddingBottom = UDim.new(0, b or 10),
        PaddingLeft   = UDim.new(0, l or 10),
        PaddingRight  = UDim.new(0, r or 10),
    }, inst)
end

-- ==========================================================
--  MAIN MENU
-- ==========================================================
local BASE_W, BASE_H = 340, 390

local MainFrame = New("Frame", {
    Name = "MainFrame",
    Parent = ScreenGui,
    BackgroundColor3 = C().Bg,
    BackgroundTransparency = 1 - State.Alpha,
    BorderSizePixel = 0,
    Size = UDim2.fromOffset(BASE_W, BASE_H),
    Position = UDim2.new(0.5, -BASE_W / 2, 0.5, -BASE_H / 2),
    ClipsDescendants = true,
    Active = true,
})
Corner(MainFrame, 22)
local MainStroke = Stroke(MainFrame, C().Stroke, 1.4, 0.2)

local TitleBar = New("Frame", {
    Parent = MainFrame,
    BackgroundColor3 = C().BgTab,
    BackgroundTransparency = 0,
    BorderSizePixel = 0,
    Size = UDim2.new(1, 0, 0, 50),
})
Corner(TitleBar, 22)
New("Frame", {
    Parent = TitleBar,
    BackgroundColor3 = C().BgTab,
    BorderSizePixel = 0,
    Size = UDim2.new(1, 0, 0, 14),
    Position = UDim2.new(0, 0, 1, -14),
})

local TitleBadge = New("Frame", {
    Parent = TitleBar,
    BackgroundColor3 = Color3.fromRGB(12, 26, 46),
    Size = UDim2.fromOffset(32, 32),
    Position = UDim2.new(0, 12, 0.5, -16),
    BorderSizePixel = 0,
})
Corner(TitleBadge, 16)
Stroke(TitleBadge, C().Accent, 1.4, 0.2)

New("TextLabel", {
    Parent = TitleBadge,
    BackgroundTransparency = 1,
    Size = UDim2.fromScale(1, 1),
    Text = "m",
    Font = Enum.Font.GothamBlackItalic,
    TextColor3 = Color3.new(1, 1, 1),
    TextSize = 18,
})

New("TextLabel", {
    Parent = TitleBar,
    BackgroundTransparency = 1,
    Size = UDim2.new(0.65, 0, 0, 16),
    Position = UDim2.new(0, 52, 0, 10),
    Text = "migul pro",
    Font = Enum.Font.GothamBoldItalic,
    TextColor3 = C().Text,
    TextSize = 14,
    TextXAlignment = Enum.TextXAlignment.Left,
})

New("TextLabel", {
    Parent = TitleBar,
    BackgroundTransparency = 1,
    Size = UDim2.new(0.65, 0, 0, 12),
    Position = UDim2.new(0, 52, 0, 26),
    Text = "BOUNTY HUNTER • V1.2",
    Font = Enum.Font.GothamBold,
    TextColor3 = C().SubText,
    TextSize = 9,
    TextXAlignment = Enum.TextXAlignment.Left,
})

local MinBtn = New("TextButton", {
    Parent = TitleBar,
    BackgroundColor3 = C().Bg,
    Size = UDim2.fromOffset(28, 28),
    Position = UDim2.new(1, -40, 0.5, -14),
    Text = "−",
    Font = Enum.Font.GothamBold,
    TextColor3 = C().Text,
    TextSize = 16,
    BorderSizePixel = 0,
    AutoButtonColor = false,
})
Corner(MinBtn, 14)
Stroke(MinBtn, C().Stroke, 1, 0.35)

-- ==========================================================
--  SIDEBAR & PANEL
-- ==========================================================
local Sidebar = New("Frame", {
    Parent = MainFrame,
    BackgroundColor3 = C().BgTab,
    BorderSizePixel = 0,
    Size = UDim2.new(0, 72, 1, -50),
    Position = UDim2.new(0, 0, 0, 50),
})

local TabList = {}
local function AddTab(id, icon, label)
    local idx = #TabList
    local btn = New("TextButton", {
        Parent = Sidebar,
        BackgroundColor3 = C().BgCard,
        Size = UDim2.new(1, -12, 0, 44),
        Position = UDim2.new(0, 6, 0, 8 + idx * 49),
        Text = "",
        BorderSizePixel = 0,
        AutoButtonColor = false,
    })
    Corner(btn, 12)
    local st = Stroke(btn, C().CardBorder, 1, 0.25)

    local ic = New("TextLabel", {
        Parent = btn,
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 18),
        Position = UDim2.new(0, 0, 0, 6),
        Text = icon,
        Font = Enum.Font.GothamBold,
        TextColor3 = C().Text,
        TextSize = 14,
    })

    local lb = New("TextLabel", {
        Parent = btn,
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 12),
        Position = UDim2.new(0, 0, 0, 25),
        Text = label,
        Font = Enum.Font.GothamBold,
        TextColor3 = C().SubText,
        TextSize = 8.5,
    })

    table.insert(TabList, { btn = btn, id = id, icon = ic, label = lb, stroke = st })
end

AddTab("ESP",      "◎", "ESP")
AddTab("AIM",      "❖", "AIM")
AddTab("MOVE",     "➤", "TỐC ĐỘ")
AddTab("COMBAT",   "⚔", "ĐÁNH")
AddTab("AUTO",     "⟳", "AUTO")
AddTab("SETTINGS", "⚙", "CÀI ĐẶT")

local Panel = New("Frame", {
    Parent = MainFrame,
    BackgroundColor3 = C().Bg,
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    Size = UDim2.new(1, -72, 1, -50),
    Position = UDim2.new(0, 72, 0, 50),
    ClipsDescendants = true,
})

local Scroll = New("ScrollingFrame", {
    Parent = Panel,
    BackgroundTransparency = 1,
    Size = UDim2.new(1, -12, 1, -12),
    Position = UDim2.new(0, 6, 0, 6),
    CanvasSize = UDim2.new(0, 0, 0, 0),
    AutomaticCanvasSize = Enum.AutomaticSize.Y,
    ScrollBarThickness = 3,
    ScrollBarImageColor3 = C().Accent,
    BorderSizePixel = 0,
})
New("UIListLayout", { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }, Scroll)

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
end

for _, id in ipairs({ "ESP", "AIM", "MOVE", "COMBAT", "AUTO", "SETTINGS" }) do
    NewPage(id)
end

local Refreshers = {}

local function ShowPage(id)
    for k, v in pairs(Pages) do
        v.Visible = (k == id)
    end
    for _, t in ipairs(TabList) do
        local active = (t.id == id)
        t.btn.BackgroundColor3 = active and C().Accent or C().BgCard
        t.icon.TextColor3 = active and Color3.new(1, 1, 1) or C().Text
        t.label.TextColor3 = active and Color3.new(1, 1, 1) or C().SubText
        t.stroke.Color = active and C().Accent or C().CardBorder
    end
end

-- ==========================================================
--  UI CONTROLS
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
    local st = Stroke(c, C().CardBorder, 1, 0.2)

    local pad = New("Frame", {
        Parent = c,
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
    })
    Pad(pad, 10, 10, 10, 10)
    New("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, pad)

    local titleLbl
    if title then
        titleLbl = New("TextLabel", {
            Parent = pad,
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 14),
            Text = title,
            Font = Enum.Font.GothamBold,
            TextColor3 = C().SubText,
            TextSize = 9,
            TextXAlignment = Enum.TextXAlignment.Left,
        })
    end

    table.insert(Refreshers, function()
        c.BackgroundColor3 = C().BgCard
        st.Color = C().CardBorder
        if titleLbl then titleLbl.TextColor3 = C().SubText end
    end)

    return pad
end

local function ToggleRow(parent, labelText, get, set)
    local row = New("Frame", {
        Parent = parent,
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 28),
    })

    local lbl = New("TextLabel", {
        Parent = row,
        BackgroundTransparency = 1,
        Size = UDim2.new(1, -52, 1, 0),
        Text = labelText,
        Font = Enum.Font.GothamMedium,
        TextColor3 = C().Text,
        TextSize = 11,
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
        BackgroundColor3 = Color3.new(1, 1, 1),
        Size = UDim2.fromOffset(18, 18),
        Position = get() and UDim2.new(1, -20, 0.5, -9) or UDim2.new(0, 2, 0.5, -9),
        BorderSizePixel = 0,
    })
    Corner(knob, 9)

    local function sync()
        local on = get()
        lbl.TextColor3 = C().Text
        track.BackgroundColor3 = on and C().ToggleOn or C().ToggleOff
        TweenService:Create(knob, TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
            Position = on and UDim2.new(1, -20, 0.5, -9) or UDim2.new(0, 2, 0.5, -9),
        }):Play()
    end

    track.MouseButton1Click:Connect(function()
        set(not get())
        sync()
    end)

    table.insert(Refreshers, sync)
    return row
end

local ActiveSliderUpdater = nil

local function SliderRow(parent, labelText, minV, maxV, get, set)
    local row = New("Frame", {
        Parent = parent,
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 44),
    })

    local lbl = New("TextLabel", {
        Parent = row,
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 16),
        Text = labelText .. ": " .. tostring(math.floor(get())),
        Font = Enum.Font.GothamMedium,
        TextColor3 = C().Text,
        TextSize = 10.5,
        TextXAlignment = Enum.TextXAlignment.Left,
    })

    local hitArea = New("TextButton", {
        Parent = row,
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 24),
        Position = UDim2.new(0, 0, 0, 18),
        Text = "",
        AutoButtonColor = false,
    })

    local bar = New("Frame", {
        Parent = hitArea,
        BackgroundColor3 = C().ToggleOff,
        Size = UDim2.new(1, 0, 0, 6),
        Position = UDim2.new(0, 0, 0.5, -3),
        BorderSizePixel = 0,
    })
    Corner(bar, 3)

    local fill = New("Frame", {
        Parent = bar,
        BackgroundColor3 = C().Accent,
        Size = UDim2.fromScale(math.clamp((get() - minV) / math.max(maxV - minV, 1), 0, 1), 1),
        BorderSizePixel = 0,
    })
    Corner(fill, 3)

    local function sync()
        local pct = math.clamp((get() - minV) / math.max(maxV - minV, 1), 0, 1)
        lbl.TextColor3 = C().Text
        bar.BackgroundColor3 = C().ToggleOff
        fill.BackgroundColor3 = C().Accent
        fill.Size = UDim2.fromScale(pct, 1)
        lbl.Text = labelText .. ": " .. tostring(math.floor(get()))
    end

    local function applyX(x)
        local absX = bar.AbsolutePosition.X
        local width = bar.AbsoluteSize.X
        if width <= 0 then return end
        local pct = math.clamp((x - absX) / width, 0, 1)
        local val = math.floor(minV + (maxV - minV) * pct + 0.5)
        set(val)
        sync()
    end

    hitArea.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            applyX(input.Position.X)
            ActiveSliderUpdater = applyX
        end
    end)

    table.insert(Refreshers, sync)
    return row
end

UserInputService.InputChanged:Connect(function(input)
    if ActiveSliderUpdater and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
        ActiveSliderUpdater(input.Position.X)
    end
end)

UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        ActiveSliderUpdater = nil
    end
end)

local function CycleRow(parent, labelText, getIndex, count, getLabel, onChange)
    local row = New("Frame", {
        Parent = parent,
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 30),
    })

    local lbl = New("TextLabel", {
        Parent = row,
        BackgroundTransparency = 1,
        Size = UDim2.new(0.45, 0, 1, 0),
        Text = labelText,
        Font = Enum.Font.GothamMedium,
        TextColor3 = C().Text,
        TextSize = 11,
        TextXAlignment = Enum.TextXAlignment.Left,
    })

    local btn = New("TextButton", {
        Parent = row,
        BackgroundColor3 = C().Accent,
        Size = UDim2.new(0.55, 0, 1, -2),
        Position = UDim2.new(0.45, 0, 0, 1),
        Text = getLabel(getIndex()),
        Font = Enum.Font.GothamBold,
        TextColor3 = Color3.new(1, 1, 1),
        TextSize = 10.5,
        BorderSizePixel = 0,
        AutoButtonColor = false,
    })
    Corner(btn, 9)

    local function sync()
        lbl.TextColor3 = C().Text
        btn.BackgroundColor3 = C().Accent
        btn.Text = getLabel(getIndex())
    end

    btn.MouseButton1Click:Connect(function()
        local nxt = (getIndex() % count) + 1
        onChange(nxt)
        sync()
    end)

    table.insert(Refreshers, sync)
    return row
end

local function ButtonRow(parent, text, cb)
    local btn = New("TextButton", {
        Parent = parent,
        BackgroundColor3 = C().Accent,
        Size = UDim2.new(1, 0, 0, 32),
        Text = text,
        Font = Enum.Font.GothamBold,
        TextColor3 = Color3.new(1, 1, 1),
        TextSize = 11,
        BorderSizePixel = 0,
        AutoButtonColor = false,
    })
    Corner(btn, 10)
    btn.MouseButton1Click:Connect(cb)
    table.insert(Refreshers, function()
        btn.BackgroundColor3 = C().Accent
    end)
    return btn
end

-- ==========================================================
--  PAGES CONTENT
-- ==========================================================
do
    local c = Card(Pages["ESP"], "ĐỊNH VỊ ĐỐI THỦ")
    ToggleRow(c, "Bật ESP",          function() return State.ESP.Enabled  end, function(v) State.ESP.Enabled  = v end)
    ToggleRow(c, "Hiện tên",         function() return State.ESP.Name     end, function(v) State.ESP.Name     = v end)
    ToggleRow(c, "Hiện Level",       function() return State.ESP.Level    end, function(v) State.ESP.Level    = v end)
    ToggleRow(c, "Hiện Bounty",      function() return State.ESP.Bounty   end, function(v) State.ESP.Bounty   = v end)
    ToggleRow(c, "Hiện thanh máu",   function() return State.ESP.Health   end, function(v) State.ESP.Health   = v end)
    ToggleRow(c, "Hiện khoảng cách", function() return State.ESP.Distance end, function(v) State.ESP.Distance = v end)
    ToggleRow(c, "Khung đối thủ",    function() return State.ESP.Box      end, function(v) State.ESP.Box      = v end)
    ToggleRow(c, "Đường định vị",    function() return State.ESP.Line     end, function(v) State.ESP.Line     = v end)
    ToggleRow(c, "Đếm đối thủ",      function() return State.ESP.Count    end, function(v) State.ESP.Count    = v end)
end

do
    local c = Card(Pages["AIM"], "HỖ TRỢ NGẮM")
    ToggleRow(c, "Bật Aim Skill",           function() return State.AIM.Enabled   end, function(v) State.AIM.Enabled   = v end)
    ToggleRow(c, "Aim võ (Melee)",          function() return State.AIM.Melee     end, function(v) State.AIM.Melee     = v end)
    ToggleRow(c, "Aim kiếm (Sword)",        function() return State.AIM.Sword     end, function(v) State.AIM.Sword     = v end)
    ToggleRow(c, "Aim trái (Blox Fruit)",   function() return State.AIM.Fruit     end, function(v) State.AIM.Fruit     = v end)
    ToggleRow(c, "Aim súng (Gun)",          function() return State.AIM.Gun       end, function(v) State.AIM.Gun       = v end)
    ToggleRow(c, "Tự đánh khi trong FOV",   function() return State.AIM.AutoSkill end, function(v) State.AIM.AutoSkill = v end)
    ToggleRow(c, "Chỉ chọn mục tiêu FOV",   function() return State.AIM.LockInFOV end, function(v) State.AIM.LockInFOV = v end)

    local c2 = Card(Pages["AIM"], "VÒNG FOV")
    ToggleRow(c2, "Hiện vòng FOV", function() return State.AIM.ShowFOV end, function(v) State.AIM.ShowFOV = v end)
    SliderRow(c2, "Bán kính FOV", 60, 420, function() return State.FOV end, function(v) State.FOV = v end)
    CycleRow(c2, "Màu vòng FOV",
        function() return State.FOVColorIndex end,
        #FOV_COLORS,
        function(idx) return (FOV_COLORS[idx] and FOV_COLORS[idx].Name) or "Xanh dương" end,
        function(idx) State.FOVColorIndex = idx end)
end

do
    local c = Card(Pages["MOVE"], "TỐC ĐỘ & NHẢY")
    ToggleRow(c, "Bật chỉnh tốc độ", function() return State.MOVE.Enabled end, function(v)
        State.MOVE.Enabled = v
        if not v and LP.Character then
            local hum = LP.Character:FindFirstChildOfClass("Humanoid")
            if hum then
                pcall(function()
                    hum.WalkSpeed = 16
                    hum.JumpPower = 50
                end)
            end
        end
    end)
    SliderRow(c, "Tốc chạy", 16, 120, function() return State.MOVE.WalkSpeed end, function(v) State.MOVE.WalkSpeed = v end)
    SliderRow(c, "Độ nhảy", 50, 220, function() return State.MOVE.JumpPower end, function(v) State.MOVE.JumpPower = v end)

    local c2 = Card(Pages["MOVE"], "TỰ BAY KHI BỊ ĐÁNH")
    ToggleRow(c2, "Bật Auto Fly", function() return State.MOVE.AutoFly end, function(v) State.MOVE.AutoFly = v end)
    SliderRow(c2, "Độ cao bay", 20, 120, function() return State.MOVE.FlyHeight end, function(v) State.MOVE.FlyHeight = v end)
end

do
    local c = Card(Pages["COMBAT"], "TẤN CÔNG")
    ToggleRow(c, "Đánh nhanh", function() return State.COMBAT.FastPunch end, function(v) State.COMBAT.FastPunch = v end)
    SliderRow(c, "Nhịp đánh (x10ms)", 5, 30, function() return math.floor(State.COMBAT.PunchSpeed * 100) end, function(v) State.COMBAT.PunchSpeed = v / 100 end)

    local c2 = Card(Pages["COMBAT"], "TẦM ĐÁNH")
    ToggleRow(c2, "Bật mở rộng tầm", function() return State.COMBAT.LongPunch end, function(v) State.COMBAT.LongPunch = v end)
    SliderRow(c2, "Hệ số tầm (x10)", 10, 35, function() return math.floor(State.COMBAT.RangeMulti * 10) end, function(v) State.COMBAT.RangeMulti = v / 10 end)
end

do
    local c = Card(Pages["AUTO"], "HAKI & TỘC")
    ToggleRow(c, "Tự động Haki quan sát", function() return State.AUTO.Ken    end, function(v) State.AUTO.Ken    = v end)
    ToggleRow(c, "Tự động Haki vũ trang", function() return State.AUTO.Buso   end, function(v) State.AUTO.Buso   = v end)
    ToggleRow(c, "Tự động kích hoạt V4",    function() return State.AUTO.RaceV4 end, function(v) State.AUTO.RaceV4 = v end)
end

do
    local c = Card(Pages["SETTINGS"], "GIAO DIỆN")
    ToggleRow(c, "Chế độ tối", function() return State.Theme == "Dark" end, function(v)
        State.Theme = v and "Dark" or "Light"
        for _, fn in ipairs(Refreshers) do pcall(fn) end
    end)
    SliderRow(c, "Kích thước menu (%)", 80, 120, function() return math.floor(State.Size * 100) end, function(v) State.Size = v / 100 end)
    SliderRow(c, "Độ rõ menu (%)", 50, 100, function() return math.floor(State.Alpha * 100) end, function(v) State.Alpha = v / 100 end)
    ButtonRow(c, "Khôi phục mặc định", function()
        for k, v in pairs(State.Defaults) do State[k] = v end
        for _, fn in ipairs(Refreshers) do pcall(fn) end
    end)
end

-- ==========================================================
--  DRAG & MINIMIZE LOGO
-- ==========================================================
local MiniLogo = New("TextButton", {
    Parent = ScreenGui,
    BackgroundColor3 = Color3.fromRGB(12, 26, 46),
    Size = UDim2.fromOffset(48, 48),
    Position = UDim2.new(0, 36, 0, 110),
    Text = "migul",
    Font = Enum.Font.GothamBoldItalic,
    TextColor3 = Color3.new(1, 1, 1),
    TextSize = 12,
    BorderSizePixel = 0,
    Visible = false,
})
Corner(MiniLogo, 24)
Stroke(MiniLogo, Color3.fromRGB(115, 180, 255), 1.8, 0.2)

local function MakeDraggable(frame, handle)
    local dragging, dragStart, startPos, moved
    handle.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            moved = false
            dragStart = input.Position
            startPos = frame.Position
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            local delta = input.Position - dragStart
            if delta.Magnitude > 4 then moved = true end
            frame.Position = UDim2.new(
                startPos.X.Scale, startPos.X.Offset + delta.X,
                startPos.Y.Scale, startPos.Y.Offset + delta.Y
            )
        end
    end)
    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end)
    return function() return moved end
end

MakeDraggable(MainFrame, TitleBar)
local logoWasDragged = MakeDraggable(MiniLogo, MiniLogo)

local function CloseMenu()
    local w = BASE_W * State.Size
    local h = BASE_H * State.Size
    TweenService:Create(MainFrame, TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
        Size = UDim2.fromOffset(0, 0),
        BackgroundTransparency = 1,
    }):Play()
    task.delay(0.25, function()
        MainFrame.Visible = false
        MiniLogo.Size = UDim2.fromOffset(0, 0)
        MiniLogo.Visible = true
        TweenService:Create(MiniLogo, TweenInfo.new(0.25, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
            Size = UDim2.fromOffset(48, 48),
        }):Play()
    end)
end

local function OpenMenu()
    if logoWasDragged() then return end
    local w = BASE_W * State.Size
    local h = BASE_H * State.Size
    MiniLogo.Visible = false
    MainFrame.Visible = true
    MainFrame.Size = UDim2.fromOffset(0, 0)
    MainFrame.BackgroundTransparency = 1
    TweenService:Create(MainFrame, TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
        Size = UDim2.fromOffset(w, h),
        BackgroundTransparency = 1 - State.Alpha,
    }):Play()
end

MinBtn.MouseButton1Click:Connect(CloseMenu)
MiniLogo.MouseButton1Click:Connect(OpenMenu)

for _, t in ipairs(TabList) do
    t.btn.MouseButton1Click:Connect(function()
        ShowPage(t.id)
    end)
end
ShowPage("ESP")

-- ==========================================================
--  COUNTER & FOV RING
-- ==========================================================
local CountLabel = New("TextLabel", {
    Parent = ScreenGui,
    BackgroundColor3 = Color3.fromRGB(255, 255, 255),
    BackgroundTransparency = 0.12,
    Size = UDim2.fromOffset(210, 28),
    Position = UDim2.new(0.5, -105, 0, 12),
    Font = Enum.Font.GothamBold,
    TextSize = 11.5,
    TextColor3 = Color3.fromRGB(25, 30, 42),
    Text = "◎ Đối thủ trên màn hình: 0",
    Visible = true,
})
Corner(CountLabel, 14)
Stroke(CountLabel, Color3.fromRGB(210, 218, 232), 1, 0.25)

local FOVCircle = New("Frame", {
    Parent = ScreenGui,
    BackgroundTransparency = 1,
    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.fromScale(0.5, 0.5),
    Size = UDim2.fromOffset(State.FOV * 2, State.FOV * 2),
    Visible = false,
})
Corner(FOVCircle, 999)
local FOVStroke = Stroke(FOVCircle, GetFOVColor(), 1.8, 0.15)

-- ==========================================================
--  ESP SYSTEM
-- ==========================================================
local ESPItems = {}

local function FormatNumber(n)
    n = tonumber(n)
    if not n then return "0" end
    if n >= 1000000 then return string.format("%.1fM", n / 1000000)
    elseif n >= 1000 then return string.format("%.1fK", n / 1000)
    end
    return tostring(math.floor(n))
end

local function GetPlayerStats(plr)
    local lvText, btText = nil, nil
    local data = plr:FindFirstChild("Data")
    if data and data:FindFirstChild("Level") then
        lvText = "Lv." .. tostring(data.Level.Value)
    end
    local ls = plr:FindFirstChild("leaderstats")
    if ls then
        local bountyObj = ls:FindFirstChild("Bounty/Honor") or ls:FindFirstChild("Bounty") or ls:FindFirstChild("Honor")
        if bountyObj then
            btText = FormatNumber(bountyObj.Value)
        end
    end
    return lvText, btText
end

local function CreateESP(plr)
    if plr == LP or ESPItems[plr] then return end

    local bb = New("BillboardGui", {
        Name = "MigulESP_" .. plr.Name,
        Parent = ScreenGui,
        Size = UDim2.fromOffset(140, 62),
        StudsOffset = Vector3.new(0, 3.2, 0),
        AlwaysOnTop = true,
        Enabled = false,
    })

    local box = New("Frame", {
        Parent = bb,
        BackgroundTransparency = 1,
        Size = UDim2.new(0, 64, 0, 76),
        Position = UDim2.new(0.5, -32, 0, 14),
        Visible = false,
    })
    Stroke(box, Color3.fromRGB(255, 85, 95), 1.5, 0.1)

    local hpBg = New("Frame", {
        Parent = bb,
        BackgroundColor3 = Color3.fromRGB(25, 28, 34),
        BackgroundTransparency = 0.2,
        Size = UDim2.fromOffset(5, 76),
        Position = UDim2.new(0.5, -40, 0, 14),
        BorderSizePixel = 0,
        Visible = false,
    })
    Corner(hpBg, 2)

    local hpFill = New("Frame", {
        Parent = hpBg,
        BackgroundColor3 = Color3.fromRGB(52, 199, 89),
        Size = UDim2.fromScale(1, 1),
        Position = UDim2.fromScale(0, 0),
        BorderSizePixel = 0,
    })
    Corner(hpFill, 2)

    local topLbl = New("TextLabel", {
        Parent = bb,
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 14),
        Position = UDim2.new(0, 0, 0, -2),
        Font = Enum.Font.GothamBold,
        TextSize = 11,
        TextColor3 = Color3.new(1, 1, 1),
        TextStrokeTransparency = 0.25,
        Text = plr.DisplayName,
    })

    local botLbl = New("TextLabel", {
        Parent = bb,
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 12),
        Position = UDim2.new(0, 0, 1, 24),
        Font = Enum.Font.GothamMedium,
        TextSize = 10,
        TextColor3 = Color3.fromRGB(235, 240, 250),
        TextStrokeTransparency = 0.25,
        Text = "",
    })

    local line = New("Frame", {
        Parent = ScreenGui,
        BackgroundColor3 = Color3.fromRGB(255, 95, 105),
        BackgroundTransparency = 0.25,
        BorderSizePixel = 0,
        Size = UDim2.fromOffset(1, 1),
        Visible = false,
    })

    ESPItems[plr] = {
        bb = bb,
        box = box,
        hpBg = hpBg,
        hpFill = hpFill,
        topLbl = topLbl,
        botLbl = botLbl,
        line = line,
    }
end

local function RemoveESP(plr)
    local item = ESPItems[plr]
    if item then
        pcall(function() item.bb:Destroy() end)
        pcall(function() item.line:Destroy() end)
        ESPItems[plr] = nil
    end
end

for _, p in ipairs(Players:GetPlayers()) do CreateESP(p) end
Players.PlayerAdded:Connect(CreateESP)
Players.PlayerRemoving:Connect(RemoveESP)

-- ==========================================================
--  AIM & AUTO SKILL (KHÔNG KHÓA CAMERA CỨNG)
-- ==========================================================
local function GetTargetInFOV()
    local vp = camera.ViewportSize
    local center = Vector2.new(vp.X * 0.5, vp.Y * 0.5)
    local bestPlr, bestDist = nil, State.FOV

    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LP and p.Character then
            local hrp = p.Character:FindFirstChild("HumanoidRootPart")
            local hum = p.Character:FindFirstChildOfClass("Humanoid")
            if hrp and hum and hum.Health > 0 then
                local sp, onScreen = camera:WorldToViewportPoint(hrp.Position)
                if onScreen then
                    local dist = (Vector2.new(sp.X, sp.Y) - center).Magnitude
                    if dist <= bestDist then
                        bestDist = dist
                        bestPlr = p
                    end
                end
            end
        end
    end

    if bestPlr then return bestPlr end
    if not State.AIM.LockInFOV then
        local myHrp = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
        local nearest = math.huge
        for _, p in ipairs(Players:GetPlayers()) do
            if p ~= LP and p.Character then
                local hrp = p.Character:FindFirstChild("HumanoidRootPart")
                local hum = p.Character:FindFirstChildOfClass("Humanoid")
                if hrp and hum and hum.Health > 0 and myHrp then
                    local d = (hrp.Position - myHrp.Position).Magnitude
                    if d < nearest then
                        nearest = d
                        bestPlr = p
                    end
                end
            end
        end
    end
    return bestPlr
end

local function TapKey(keyCode)
    pcall(function()
        VirtualInputManager:SendKeyEvent(true, keyCode, false, game)
        task.wait(0.04)
        VirtualInputManager:SendKeyEvent(false, keyCode, false, game)
    end)
end

local function TapAttack()
    pcall(function()
        local vp = camera.ViewportSize
        VirtualInputManager:SendMouseButtonEvent(vp.X * 0.5, vp.Y * 0.5, 0, true, game, 0)
        task.wait(0.02)
        VirtualInputManager:SendMouseButtonEvent(vp.X * 0.5, vp.Y * 0.5, 0, false, game, 0)
    end)
end

local lastSkillTime = 0
task.spawn(function()
    while task.wait(0.18) do
        if State.AIM.Enabled and State.AIM.AutoSkill and (tick() - lastSkillTime) >= 0.45 then
            local target = GetTargetInFOV()
            local char = LP.Character
            local tool = char and char:FindFirstChildOfClass("Tool")
            if target and tool then
                local tip = tostring(tool.ToolTip or "")
                local okTool = (tip == "Melee" and State.AIM.Melee)
                    or (tip == "Sword" and State.AIM.Sword)
                    or (tip == "Blox Fruit" and State.AIM.Fruit)
                    or (tip == "Gun" and State.AIM.Gun)
                    or (tip == "")
                if okTool then
                    lastSkillTime = tick()
                    TapAttack()
                    TapKey(Enum.KeyCode.Z)
                    task.wait(0.12)
                    TapKey(Enum.KeyCode.X)
                end
            end
        end
    end
end)

-- ==========================================================
--  AUTO HAKI & RACE V4 (KHÔNG NHÁY LOẠN)
-- ==========================================================
local lastKenTime = 0
task.spawn(function()
    while task.wait(1.2) do
        local char = LP.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        if not char or not hum or hum.Health <= 0 then continue end

        if State.AUTO.Buso and not char:FindFirstChild("HasBuso") then
            pcall(function()
                ReplicatedStorage.Remotes.CommF_:InvokeServer("Buso")
            end)
        end

        if State.AUTO.Ken and (tick() - lastKenTime) >= 5 then
            lastKenTime = tick()
            pcall(function()
                ReplicatedStorage.Remotes.CommE:FireServer("Ken", true)
            end)
        end

        if State.AUTO.RaceV4 then
            pcall(function()
                local energy = char:FindFirstChild("RaceEnergy")
                local active = char:FindFirstChild("RaceTransformed")
                if energy and energy.Value >= 1 and (not active or not active.Value) then
                    TapKey(Enum.KeyCode.Y)
                end
            end)
        end
    end
end)

-- ==========================================================
--  MOVE & COMBAT (KHÔNG LƯỚT XA)
-- ==========================================================
local flying = false
local flyVel

local function StopFly()
    flying = false
    if flyVel then
        pcall(function() flyVel:Destroy() end)
        flyVel = nil
    end
end

local function StartFly(hrp, height)
    if flying or not hrp then return end
    flying = true
    flyVel = Instance.new("BodyVelocity")
    flyVel.Name = "MigulFlyVel"
    flyVel.MaxForce = Vector3.new(0, 1e5, 0)
    flyVel.Velocity = Vector3.new(0, 0, 0)
    flyVel.Parent = hrp

    local targetY = hrp.Position.Y + height
    task.spawn(function()
        while flying and hrp.Parent do
            local diffY = targetY - hrp.Position.Y
            flyVel.Velocity = Vector3.new(0, math.clamp(diffY * 4, -35, 35), 0)
            task.wait(0.05)
        end
    end)
end

local prevHealth = nil
task.spawn(function()
    while task.wait(0.25) do
        local char = LP.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        local hrp = char and char:FindFirstChild("HumanoidRootPart")

        if hum then
            if State.MOVE.Enabled then
                pcall(function()
                    hum.UseJumpPower = true
                    hum.WalkSpeed = State.MOVE.WalkSpeed
                    hum.JumpPower = State.MOVE.JumpPower
                end)
            end

            if State.MOVE.AutoFly and hrp then
                if prevHealth and hum.Health < prevHealth - 10 and not flying then
                    StartFly(hrp, State.MOVE.FlyHeight)
                elseif flying and hum.Health >= (prevHealth or hum.Health) then
                    task.wait(2.5)
                    StopFly()
                end
            elseif flying then
                StopFly()
            end
            prevHealth = hum.Health
        else
            StopFly()
            prevHealth = nil
        end
    end
end)

task.spawn(function()
    while true do
        local waitTime = math.max(0.05, State.COMBAT.PunchSpeed)
        task.wait(waitTime)
        if State.COMBAT.FastPunch then
            TapAttack()
        end
    end
end)

local function ApplyToolRange(tool)
    if not tool or not tool:IsA("Tool") or not State.COMBAT.LongPunch then return end
    local handle = tool:FindFirstChild("Handle")
    if handle and handle:IsA("BasePart") then
        pcall(function()
            local mult = math.clamp(State.COMBAT.RangeMulti, 1, 3.5)
            handle.Size = Vector3.new(8 * mult, 8 * mult, 8 * mult)
            handle.Transparency = 1
            handle.CanCollide = false
        end)
    end
end

if LP.Character then
    LP.Character.ChildAdded:Connect(function(child)
        task.wait(0.05)
        ApplyToolRange(child)
    end)
end
LP.CharacterAdded:Connect(function(char)
    StopFly()
    char.ChildAdded:Connect(function(child)
        task.wait(0.05)
        ApplyToolRange(child)
    end)
end)

-- ==========================================================
--  RENDER LOOP
-- ==========================================================
RunService.RenderStepped:Connect(function()
    local fovCol = GetFOVColor()
    FOVCircle.Visible = (State.AIM.Enabled and State.AIM.ShowFOV)
    FOVCircle.Size = UDim2.fromOffset(State.FOV * 2, State.FOV * 2)
    FOVStroke.Color = fovCol

    if MainFrame.Visible then
        MainFrame.BackgroundColor3 = C().Bg
        MainFrame.BackgroundTransparency = 1 - State.Alpha
        TitleBar.BackgroundColor3 = C().BgTab
        Sidebar.BackgroundColor3 = C().BgTab
        MainStroke.Color = C().Stroke
        if not ActiveSliderUpdater then
            MainFrame.Size = UDim2.fromOffset(BASE_W * State.Size, BASE_H * State.Size)
        end
    end

    local vp = camera.ViewportSize
    local myHrp = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
    local onScreenCount = 0

    for plr, item in pairs(ESPItems) do
        local char = plr.Character
        local hrp = char and char:FindFirstChild("HumanoidRootPart")
        local hum = char and char:FindFirstChildOfClass("Humanoid")

        if State.ESP.Enabled and hrp and hum and hum.Health > 0 then
            local sp, onScreen = camera:WorldToViewportPoint(hrp.Position)
            item.bb.Adornee = hrp
            item.bb.Enabled = onScreen

            if onScreen then
                onScreenCount = onScreenCount + 1

                item.topLbl.Visible = State.ESP.Name
                item.topLbl.Text = plr.DisplayName

                item.box.Visible = State.ESP.Box
                item.hpBg.Visible = State.ESP.Health

                local hpPct = math.clamp(hum.Health / math.max(hum.MaxHealth, 1), 0, 1)
                item.hpFill.Size = UDim2.fromScale(1, hpPct)
                item.hpFill.Position = UDim2.fromScale(0, 1 - hpPct)
                item.hpFill.BackgroundColor3 = Color3.fromRGB(
                    math.floor(255 * (1 - hpPct)),
                    math.floor(215 * hpPct),
                    85
                )

                local lv, bt = GetPlayerStats(plr)
                local dist = myHrp and math.floor((hrp.Position - myHrp.Position).Magnitude) or nil
                local infoParts = {}
                if State.ESP.Level and lv then table.insert(infoParts, lv) end
                if State.ESP.Bounty and bt then table.insert(infoParts, "$" .. bt) end
                if State.ESP.Distance and dist then table.insert(infoParts, dist .. "m") end

                item.botLbl.Visible = (#infoParts > 0)
                item.botLbl.Text = table.concat(infoParts, " • ")

                if State.ESP.Line then
                    local startPos = Vector2.new(vp.X * 0.5, vp.Y - 10)
                    local endPos = Vector2.new(sp.X, sp.Y)
                    local delta = endPos - startPos
                    local dist2D = delta.Magnitude
                    item.line.Visible = (dist2D > 4)
                    item.line.Position = UDim2.fromOffset(startPos.X, startPos.Y)
                    item.line.Size = UDim2.fromOffset(dist2D, 1.5)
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

    CountLabel.Visible = (State.ESP.Enabled and State.ESP.Count)
    CountLabel.Text = "◎ Đối thủ trên màn hình: " .. tostring(onScreenCount)
end)

print("[MIGUL PRO] V1.2 đã tải thành công")
