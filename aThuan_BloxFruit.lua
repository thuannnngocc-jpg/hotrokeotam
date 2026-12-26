-- aThuan BloxFruit Gate v9 (Galaxy Skin) - Key check qua keys.json + Block UI key goc
local CONFIG = {
    KEYS_URL   = "https://raw.githubusercontent.com/thuannnngocc-jpg/hotrokeotam/main/keys.json",
    SOURCE_URL = "https://raw.githubusercontent.com/Lboydz/script/refs/heads/main/yinhub-keyless.lua",
    BLOCK_KEY_UI = true, -- chen UI "KEY SYSTEM" cua script goc neu xuat hien
}

-- ============ GALAXY UI ============
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

-- xoa UI cu
local old = playerGui:FindFirstChild("aThuanKeyGate")
if old then old:Destroy() end

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "aThuanKeyGate"
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.Parent = playerGui

local Main = Instance.new("Frame")
Main.Name = "Main"
Main.Size = UDim2.new(0, 380, 0, 220)
Main.Position = UDim2.new(0.5, -190, 0.5, -110)
Main.BackgroundColor3 = Color3.fromRGB(15, 10, 35)
Main.BorderSize = 0
Main.Active = true
Main.Draggable = true
Main.Parent = ScreenGui

local UICorner = Instance.new("UICorner")
UICorner.CornerRadius = UDim.new(0, 14)
UICorner.Parent = Main

-- galaxy gradient
local UIGradient = Instance.new("UIGradient")
UIGradient.Color = ColorSequence.new{
    ColorSequenceKeypoint.new(0, Color3.fromRGB(45, 20, 90)),
    ColorSequenceKeypoint.new(0.5, Color3.fromRGB(20, 10, 50)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(60, 25, 110))
}
UIGradient.Rotation = 45
UIGradient.Parent = Main

local UIStroke = Instance.new("UIStroke")
UIStroke.Color = Color3.fromRGB(150, 100, 255)
UIStroke.Thickness = 2
UIStroke.Transparency = 0.2
UIStroke.Parent = Main

local Title = Instance.new("TextLabel")
Title.Name = "Title"
Title.Size = UDim2.new(1, -20, 0, 36)
Title.Position = UDim2.new(0, 10, 0, 8)
Title.BackgroundTransparency = 1
Title.Text = "aThuan | KEY SYSTEM"
Title.TextColor3 = Color3.fromRGB(200, 160, 255)
Title.TextSize = 20
Title.Font = Enum.Font.GothamBold
Title.Parent = Main

local SubTitle = Instance.new("TextLabel")
SubTitle.Name = "SubTitle"
SubTitle.Size = UDim2.new(1, -20, 0, 18)
SubTitle.Position = UDim2.new(0, 10, 0, 44)
SubTitle.BackgroundTransparency = 1
SubTitle.Text = "Nhap key de vao script BloxFruit"
SubTitle.TextColor3 = Color3.fromRGB(160, 130, 210)
SubTitle.TextSize = 13
SubTitle.Font = Enum.Font.Gotham
SubTitle.Parent = Main

local KeyBox = Instance.new("TextBox")
KeyBox.Name = "KeyBox"
KeyBox.Size = UDim2.new(1, -40, 0, 38)
KeyBox.Position = UDim2.new(0, 20, 0, 76)
KeyBox.BackgroundColor3 = Color3.fromRGB(25, 15, 55)
KeyBox.BorderSize = 0
KeyBox.PlaceholderText = "Nhap key o day..."
KeyBox.Text = ""
KeyBox.TextColor3 = Color3.fromRGB(230, 220, 255)
KeyBox.PlaceholderColor3 = Color3.fromRGB(110, 90, 160)
KeyBox.TextSize = 14
KeyBox.Font = Enum.Font.Gotham
KeyBox.Parent = Main

local BoxCorner = Instance.new("UICorner")
BoxCorner.CornerRadius = UDim.new(0, 8)
BoxCorner.Parent = KeyBox

local BoxStroke = Instance.new("UIStroke")
BoxStroke.Color = Color3.fromRGB(100, 70, 180)
BoxStroke.Thickness = 1
BoxStroke.Transparency = 0.4
BoxStroke.Parent = KeyBox

local CheckBtn = Instance.new("TextButton")
CheckBtn.Name = "CheckBtn"
CheckBtn.Size = UDim2.new(1, -40, 0, 38)
CheckBtn.Position = UDim2.new(0, 20, 0, 124)
CheckBtn.BackgroundColor3 = Color3.fromRGB(110, 60, 220)
CheckBtn.BorderSize = 0
CheckBtn.Text = "CHECK KEY"
CheckBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
CheckBtn.TextSize = 15
CheckBtn.Font = Enum.Font.GothamBold
CheckBtn.AutoButtonColor = true
CheckBtn.Parent = Main

local BtnCorner = Instance.new("UICorner")
BtnCorner.CornerRadius = UDim.new(0, 8)
BtnCorner.Parent = CheckBtn

local Status = Instance.new("TextLabel")
Status.Name = "Status"
Status.Size = UDim2.new(1, -30, 0, 20)
Status.Position = UDim2.new(0, 15, 0, 172)
Status.BackgroundTransparency = 1
Status.Text = "Dang cho nhap key..."
Status.TextColor3 = Color3.fromRGB(150, 130, 200)
Status.TextSize = 13
Status.Font = Enum.Font.Gotham
Status.Parent = Main

local CloseBtn = Instance.new("TextButton")
CloseBtn.Name = "CloseBtn"
CloseBtn.Size = UDim2.new(0, 26, 0, 26)
CloseBtn.Position = UDim2.new(1, -32, 0, 6)
CloseBtn.BackgroundColor3 = Color3.fromRGB(180, 50, 70)
CloseBtn.BorderSize = 0
CloseBtn.Text = "X"
CloseBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
CloseBtn.TextSize = 12
CloseBtn.Font = Enum.Font.GothamBold
CloseBtn.Parent = Main

local CloseCorner = Instance.new("UICorner")
CloseCorner.CornerRadius = UDim.new(0, 6)
CloseCorner.Parent = CloseBtn

-- ============ LOGIC ============
local loaded = false
local function setStatus(msg, color)
    Status.Text = msg
    Status.TextColor3 = color or Color3.fromRGB(150, 130, 200)
end

local function blockOriginKeyUI()
    -- chan UI "KEY SYSTEM" cua script goc (neu no spawn)
    task.spawn(function()
        for _ = 1, 120 do -- theo doi 60 giay
            if loaded then
                for _, obj in ipairs(playerGui:GetDescendants()) do
                    if obj:IsA("TextLabel") and obj.Text and obj.Text:upper():find("KEY SYSTEM") then
                        local root = obj
                        for _ = 1, 6 do
                            if root.Parent and root.Parent ~= playerGui then root = root.Parent else break end
                        end
                        pcall(function() root:Destroy() end)
                    end
                end
            end
            task.wait(0.5)
        end
    end)
end

local function checkKey(k)
    local ok, data = pcall(function()
        return game:HttpGet(CONFIG.KEYS_URL, true)
    end)
    if not ok or not data then
        setStatus("Khong tai duoc keys.json!", Color3.fromRGB(255, 90, 90))
        return false
    end
    local success, decoded = pcall(function()
        local f = loadstring or load
        local jf = f("return " .. data)
        return jf and jf()
    end)
    local list = nil
    if success and type(decoded) == "table" then
        list = decoded.keys or decoded
    end
    if type(list) ~= "table" then
        setStatus("Sai dinh dang keys.json!", Color3.fromRGB(255, 90, 90))
        return false
    end
    for _, v in ipairs(list) do
        if tostring(v) == k then return true end
    end
    return false
end

local function enterScript()
    loaded = true
    setStatus("Key hop le! Dang vao script...", Color3.fromRGB(90, 230, 120))
    blockOriginKeyUI()
    task.wait(1)
    local ok, err = pcall(function()
        local src = game:HttpGet(CONFIG.SOURCE_URL, true)
        local f = loadstring or load
        local fn = f(src)
        if fn then fn() end
    end)
    if not ok then
        setStatus("Loi load script goc: " .. tostring(err):sub(1, 40), Color3.fromRGB(255, 90, 90))
    end
    local tween = TweenService:Create(Main, TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
        Size = UDim2.new(0, 380, 0, 0),
        Position = UDim2.new(0.5, -190, 0.5, 0)
    })
    tween:Play()
    tween.Completed:Wait()
    ScreenGui:Destroy()
end

local function onCheck()
    if loaded then return end
    local k = KeyBox.Text:gsub("^%s+", ""):gsub("%s+$", "")
    if #k == 0 then
        setStatus("Vui long nhap key!", Color3.fromRGB(255, 180, 60))
        return
    end
    setStatus("Dang check key...", Color3.fromRGB(255, 220, 100))
    if checkKey(k) then
        enterScript()
    else
        setStatus("Key sai hoac het han! Nhap lai.", Color3.fromRGB(255, 90, 90))
    end
end

CheckBtn.MouseButton1Click:Connect(onCheck)
KeyBox.FocusLost:Connect(function(enterPressed)
    if enterPressed then onCheck() end
end)
CloseBtn.MouseButton1Click:Connect(function()
    ScreenGui:Destroy()
end)

warn("[aThuan] patch DEB v9 loaded - key check + block origin key UI")
