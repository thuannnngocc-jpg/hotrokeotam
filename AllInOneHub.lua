--[[
    AllInOne Hub - 1 file duy nhất, không cần key
    Gộp 5 script: TeddyHub (Blox Fruits), AjjansHub (Blox Fruits),
    QuantumOnyx (BloxFruits/CutTrees/KickALuckyBlock/SlimeRNG)
]]

local HttpService = game:GetService("HttpService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

-- ========== DANH SÁCH SCRIPT ==========
local Scripts = {
    {
        Name = "TeddyHub",
        Game = "Blox Fruits",
        Note = "Farm, raid, trade,...",
        Type = "URL",
        Data = "https://raw.githubusercontent.com/kazzzmo/Bloxfruitsnokey/refs/heads/main/teddyhubNew.lua",
    },
    {
        Name = "AjjansHub",
        Game = "Blox Fruits",
        Note = "Nokey - auto farm",
        Type = "URL",
        Data = "https://raw.githubusercontent.com/thuannnngocc-jpg/athuan-api/refs/heads/main/ajjanshub_nokey.lua",
    },
    {
        Name = "QuantumOnyx - BloxFruits",
        Game = "Blox Fruits",
        Note = "Giao diện QuantumOnyx",
        Type = "URL",
        Data = "https://raw.githubusercontent.com/flazhy/QuantumOnyx/refs/heads/main/Games/BloxFruits.lua",
    },
    {
        Name = "QuantumOnyx - CutTrees",
        Game = "Cut Trees",
        Note = "Auto farm gỗ",
        Type = "URL",
        Data = "https://raw.githubusercontent.com/flazhy/QuantumOnyx/refs/heads/main/Games/CutTrees.lua",
    },
    {
        Name = "QuantumOnyx - KickALuckyBlock",
        Game = "Kick A Lucky Block",
        Note = "Auto kick block",
        Type = "URL",
        Data = "https://raw.githubusercontent.com/flazhy/QuantumOnyx/refs/heads/main/Games/KickALuckyBlock.lua",
    },
    {
        Name = "QuantumOnyx - SlimeRNG",
        Game = "Slime RNG",
        Note = "Auto slime",
        Type = "URL",
        Data = "https://raw.githubusercontent.com/flazhy/QuantumOnyx/refs/heads/main/Games/SlimeRNG.lua",
    },
}

-- ========== STATE ==========
local Running = {}
local CurrentName = nil

local function Notify(title, text)
    pcall(function()
        game:GetService("StarterGui"):SetCore("SendNotification", {
            Title = title,
            Text = text,
            Duration = 4,
        })
    end)
end

-- ========== UI ==========
local Gui = Instance.new("ScreenGui")
Gui.Name = "AllInOneHub"
Gui.ResetOnSpawn = false
Gui.DisplayOrder = 999
Gui.IgnoreGuiInset = true
pcall(function()
    Gui.Parent = (gethui and gethui()) or game:GetService("CoreGui")
end)
if not Gui.Parent then
    Gui.Parent = game:GetService("Players").LocalPlayer.PlayerGui
end

-- Main frame
local Main = Instance.new("Frame")
Main.Name = "Main"
Main.Size = UDim2.fromOffset(480, 340)
Main.Position = UDim2.fromScale(0.5, 0.5)
Main.AnchorPoint = Vector2.new(0.5, 0.5)
Main.BackgroundColor3 = Color3.fromRGB(18, 18, 24)
Main.BorderSize = 0
Main.Active = true
Main.Draggable = true
Main.Parent = Gui

local MainCorner = Instance.new("UICorner")
MainCorner.CornerRadius = UDim.new(0, 12)
MainCorner.Parent = Main

local MainStroke = Instance.new("UIStroke")
MainStroke.Color = Color3.fromRGB(60, 60, 80)
MainStroke.Thickness = 1.5
MainStroke.Parent = Main

-- Title
local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, -100, 0, 44)
Title.Position = UDim2.fromOffset(16, 0)
Title.BackgroundTransparency = 1
Title.Text = "ALL IN ONE HUB"
Title.TextColor3 = Color3.fromRGB(240, 240, 250)
Title.TextSize = 20
Title.Font = Enum.Font.GothamBold
Title.TextXAlignment = Enum.TextXAlignment.Left
Title.Parent = Main

local Subtitle = Instance.new("TextLabel")
Subtitle.Size = UDim2.new(1, -100, 0, 16)
Subtitle.Position = UDim2.fromOffset(16, 28)
Subtitle.BackgroundTransparency = 1
Subtitle.Text = "5 script - không cần key"
Subtitle.TextColor3 = Color3.fromRGB(140, 140, 165)
Subtitle.TextSize = 12
Subtitle.Font = Enum.Font.Gotham
Subtitle.TextXAlignment = Enum.TextXAlignment.Left
Subtitle.Parent = Main

-- Close button
local CloseBtn = Instance.new("TextButton")
CloseBtn.Size = UDim2.fromOffset(32, 32)
CloseBtn.Position = UDim2.new(1, -44, 0, 10)
CloseBtn.BackgroundColor3 = Color3.fromRGB(220, 70, 70)
CloseBtn.Text = "X"
CloseBtn.TextColor3 = Color3.new(1, 1, 1)
CloseBtn.TextSize = 14
CloseBtn.Font = Enum.Font.GothamBold
CloseBtn.BorderSize = 0
CloseBtn.Parent = Main

local CloseCorner = Instance.new("UICorner")
CloseCorner.CornerRadius = UDim.new(1, 0)
CloseCorner.Parent = CloseBtn

-- Minimize button
local MinBtn = Instance.new("TextButton")
MinBtn.Size = UDim2.fromOffset(32, 32)
MinBtn.Position = UDim2.new(1, -82, 0, 10)
MinBtn.BackgroundColor3 = Color3.fromRGB(60, 60, 80)
MinBtn.Text = "_"
MinBtn.TextColor3 = Color3.new(1, 1, 1)
MinBtn.TextSize = 14
MinBtn.Font = Enum.Font.GothamBold
MinBtn.BorderSize = 0
MinBtn.Parent = Main

local MinCorner = Instance.new("UICorner")
MinCorner.CornerRadius = UDim.new(1, 0)
MinCorner.Parent = MinBtn

-- Status bar
local StatusFrame = Instance.new("Frame")
StatusFrame.Size = UDim2.new(1, -32, 0, 34)
StatusFrame.Position = UDim2.fromOffset(16, 52)
StatusFrame.BackgroundColor3 = Color3.fromRGB(28, 28, 38)
StatusFrame.BorderSize = 0
StatusFrame.Parent = Main

local StatusCorner = Instance.new("UICorner")
StatusCorner.CornerRadius = UDim.new(0, 8)
StatusCorner.Parent = StatusFrame

local StatusText = Instance.new("TextLabel")
StatusText.Size = UDim2.new(1, -20, 1, 0)
StatusText.Position = UDim2.fromOffset(12, 0)
StatusText.BackgroundTransparency = 1
StatusText.Text = "Chọn script để chạy"
StatusText.TextColor3 = Color3.fromRGB(140, 140, 165)
StatusText.TextSize = 13
StatusText.Font = Enum.Font.Gotham
StatusText.TextXAlignment = Enum.TextXAlignment.Left
StatusText.Parent = StatusFrame

-- Scroll list
local List = Instance.new("ScrollingFrame")
List.Size = UDim2.new(1, -32, 1, -106)
List.Position = UDim2.fromOffset(16, 94)
List.BackgroundTransparency = 1
List.BorderSize = 0
List.ScrollBarThickness = 4
List.ScrollBarImageColor3 = Color3.fromRGB(0, 170, 255)
List.CanvasSize = UDim2.new(0, 0, 0, 0)
List.AutomaticCanvasSize = Enum.AutomaticSize.Y
List.Parent = Main

local ListLayout = Instance.new("UIListLayout")
ListLayout.Padding = UDim.new(0, 8)
ListLayout.SortOrder = Enum.SortOrder.LayoutOrder
ListLayout.Parent = List

-- ========== BUILD SCRIPT BUTTONS ==========
local function UpdateStatus(text, color)
    StatusText.Text = text
    StatusText.TextColor3 = color or Color3.fromRGB(140, 140, 165)
end

local function RunScript(entry)
    if Running[entry.Name] then
        UpdateStatus(entry.Name .. " đang chạy rồi!", Color3.fromRGB(255, 200, 60))
        return
    end
    Running[entry.Name] = true
    CurrentName = entry.Name
    UpdateStatus("Đang tải " .. entry.Name .. " ...", Color3.fromRGB(0, 170, 255))

    task.spawn(function()
        local ok, err
        if entry.Type == "URL" then
            ok, err = pcall(function()
                loadstring(game:HttpGet(entry.Data))()
            end)
        else
            ok, err = pcall(function()
                loadstring(entry.Data)()
            end)
        end

        if ok then
            UpdateStatus(entry.Name .. " đã chạy!", Color3.fromRGB(80, 220, 120))
            Notify(entry.Name, "Đã khởi động thành công")
        else
            UpdateStatus("Lỗi: " .. tostring(err):sub(1, 60), Color3.fromRGB(220, 70, 70))
            Notify(entry.Name .. " lỗi", tostring(err):sub(1, 80))
            Running[entry.Name] = false
        end
    end)
end

local Order = 0
for _, entry in ipairs(Scripts) do
    Order = Order + 1

    local Btn = Instance.new("TextButton")
    Btn.Size = UDim2.new(1, -8, 0, 58)
    Btn.BackgroundColor3 = Color3.fromRGB(28, 28, 38)
    Btn.Text = ""
    Btn.BorderSize = 0
    Btn.LayoutOrder = Order
    Btn.AutoButtonColor = false
    Btn.Parent = List

    local BtnCorner = Instance.new("UICorner")
    BtnCorner.CornerRadius = UDim.new(0, 10)
    BtnCorner.Parent = Btn

    local BtnStroke = Instance.new("UIStroke")
    BtnStroke.Color = Color3.fromRGB(50, 50, 68)
    BtnStroke.Thickness = 1
    BtnStroke.Transparency = 0.4
    BtnStroke.Parent = Btn

    local AccentBar = Instance.new("Frame")
    AccentBar.AnchorPoint = Vector2.new(0, 0.5)
    AccentBar.Position = UDim2.new(0, 12, 0.5, 0)
    AccentBar.Size = UDim2.fromOffset(5, 30)
    AccentBar.BackgroundColor3 = Color3.fromRGB(0, 170, 255)
    AccentBar.BorderSize = 0
    AccentBar.Parent = Btn

    local AccentCorner = Instance.new("UICorner")
    AccentCorner.CornerRadius = UDim.new(1, 0)
    AccentCorner.Parent = AccentBar

    local NameLabel = Instance.new("TextLabel")
    NameLabel.Size = UDim2.new(1, -100, 0, 20)
    NameLabel.Position = UDim2.fromOffset(30, 8)
    NameLabel.BackgroundTransparency = 1
    NameLabel.Text = entry.Name
    NameLabel.TextColor3 = Color3.fromRGB(240, 240, 250)
    NameLabel.TextSize = 16
    NameLabel.Font = Enum.Font.GothamBold
    NameLabel.TextXAlignment = Enum.TextXAlignment.Left
    NameLabel.Parent = Btn

    local InfoLabel = Instance.new("TextLabel")
    InfoLabel.Size = UDim2.new(1, -100, 0, 14)
    InfoLabel.Position = UDim2.fromOffset(30, 30)
    InfoLabel.BackgroundTransparency = 1
    InfoLabel.Text = entry.Game .. " - " .. entry.Note
    InfoLabel.TextColor3 = Color3.fromRGB(130, 130, 155)
    InfoLabel.TextSize = 12
    InfoLabel.Font = Enum.Font.Gotham
    InfoLabel.TextXAlignment = Enum.TextXAlignment.Left
    InfoLabel.Parent = Btn

    local StateLabel = Instance.new("TextLabel")
    StateLabel.AnchorPoint = Vector2.new(1, 0.5)
    StateLabel.Position = UDim2.new(1, -14, 0.5, 0)
    StateLabel.Size = UDim2.fromOffset(80, 20)
    StateLabel.BackgroundTransparency = 1
    StateLabel.Text = "CHẠY"
    StateLabel.TextColor3 = Color3.fromRGB(0, 170, 255)
    StateLabel.TextSize = 13
    StateLabel.Font = Enum.Font.GothamBold
    StateLabel.TextXAlignment = Enum.TextXAlignment.Right
    StateLabel.Parent = Btn

    Btn.MouseEnter:Connect(function()
        TweenService:Create(Btn, TweenInfo.new(0.15), {
            BackgroundColor3 = Color3.fromRGB(40, 40, 55),
        }):Play()
        BtnStroke.Transparency = 0
    end)

    Btn.MouseLeave:Connect(function()
        TweenService:Create(Btn, TweenInfo.new(0.15), {
            BackgroundColor3 = Color3.fromRGB(28, 28, 38),
        }):Play()
        BtnStroke.Transparency = 0.4
    end)

    Btn.Activated:Connect(function()
        RunScript(entry)
    end)
end

-- ========== BUTTONS ==========
CloseBtn.Activated:Connect(function()
    Gui:Destroy()
end)

local Minimized = false
MinBtn.Activated:Connect(function()
    Minimized = not Minimized
    Main.Size = Minimized and UDim2.fromOffset(480, 56) or UDim2.fromOffset(480, 340)
    List.Visible = not Minimized
    StatusFrame.Visible = not Minimized
    MinBtn.Text = Minimized and "+" or "_"
end)

-- Toggle key (RightShift)
UserInputService.InputBegan:Connect(function(input, processed)
    if processed then return end
    if input.KeyCode == Enum.KeyCode.RightShift then
        Main.Visible = not Main.Visible
    end
end)

-- Re-open button (top center)
local ToggleBtn = Instance.new("TextButton")
ToggleBtn.Size = UDim2.fromOffset(46, 46)
ToggleBtn.Position = UDim2.new(0.5, 0, 0, 24)
ToggleBtn.AnchorPoint = Vector2.new(0.5, 0)
ToggleBtn.BackgroundColor3 = Color3.fromRGB(0, 170, 255)
ToggleBtn.Text = "HUB"
ToggleBtn.TextColor3 = Color3.new(1, 1, 1)
ToggleBtn.TextSize = 13
ToggleBtn.Font = Enum.Font.GothamBold
ToggleBtn.BorderSize = 0
ToggleBtn.Visible = false
ToggleBtn.Parent = Gui

local ToggleCorner = Instance.new("UICorner")
ToggleCorner.CornerRadius = UDim.new(1, 0)
ToggleCorner.Parent = ToggleBtn

ToggleBtn.Activated:Connect(function()
    ToggleBtn.Visible = false
    Main.Visible = true
end)

-- Show toggle when hidden
Main:GetPropertyChangedSignal("Visible"):Connect(function()
    if not Main.Visible then
        ToggleBtn.Visible = true
    else
        ToggleBtn.Visible = false
    end
end)

Notify("All In One Hub", "Đã sẵn sàng - RightShift để ẩn/hiện")
print("[AllInOne Hub] Loaded - 5 scripts available, no key")
