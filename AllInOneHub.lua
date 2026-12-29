--[[
    ZVNAI3 VIP - AllInOne Hub (1 file duy nhat)
    Tong hop 3 loader ban da gui. Paste toan bo file nay vao executor roi Execute.
    Luu y: day la launcher tai loader tu URL, khong phai source goc da giai ma.
]]

local Scripts = {
    {
        Name = "Blox Fruits - TeddyHub NoKey",
        Sub = "teddyhubNew.lua",
        Url = "https://raw.githubusercontent.com/kazzzmo/Bloxfruitsnokey/refs/heads/main/teddyhubNew.lua",
    },
    {
        Name = "QuantumOnyx - All Games",
        Sub = "QuantumOnyx.lua",
        Url = "https://raw.githubusercontent.com/flazhy/QuantumOnyx/refs/heads/main/QuantumOnyx.lua",
    },
    {
        Name = "AjjansHub NoKey",
        Sub = "ajjanshub_nokey.lua",
        Url = "https://raw.githubusercontent.com/thuannnngocc-jpg/athuan-api/refs/heads/main/ajjanshub_nokey.lua",
    },
}

local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")
local UserInputService = game:GetService("UserInputService")

local Old = PlayerGui:FindFirstChild("ZVNAI3_AllInOneHub")
if Old then Old:Destroy() end

local Gui = Instance.new("ScreenGui")
Gui.Name = "ZVNAI3_AllInOneHub"
Gui.ResetOnSpawn = false
Gui.DisplayOrder = 999
Gui.Parent = PlayerGui

local Main = Instance.new("Frame")
Main.Name = "Main"
Main.AnchorPoint = Vector2.new(0.5, 0.5)
Main.Position = UDim2.fromScale(0.5, 0.5)
Main.Size = UDim2.fromOffset(430, 360)
Main.BackgroundColor3 = Color3.fromRGB(10, 14, 24)
Main.BorderSizePixel = 0
Main.Active = true
Main.Parent = Gui
Instance.new("UICorner", Main).CornerRadius = UDim.new(0, 14)
local MainStroke = Instance.new("UIStroke", Main)
MainStroke.Color = Color3.fromRGB(0, 170, 255)
MainStroke.Thickness = 1.5

local Top = Instance.new("Frame")
Top.Size = UDim2.new(1, 0, 0, 58)
Top.BackgroundColor3 = Color3.fromRGB(16, 26, 48)
Top.BorderSizePixel = 0
Top.Parent = Main
Instance.new("UICorner", Top).CornerRadius = UDim.new(0, 14)
local TopFix = Instance.new("Frame")
TopFix.Position = UDim2.fromOffset(0, 40)
TopFix.Size = UDim2.new(1, 0, 0, 18)
TopFix.BackgroundColor3 = Color3.fromRGB(16, 26, 48)
TopFix.BorderSizePixel = 0
TopFix.Parent = Top

local Title = Instance.new("TextLabel")
Title.Position = UDim2.fromOffset(16, 8)
Title.Size = UDim2.new(1, -70, 0, 24)
Title.BackgroundTransparency = 1
Title.Font = Enum.Font.GothamBold
Title.TextSize = 19
Title.TextXAlignment = Enum.TextXAlignment.Left
Title.TextColor3 = Color3.fromRGB(240, 246, 255)
Title.Text = "ZVNAI3 VIP - AllInOne"
Title.Parent = Top

local SubTitle = Instance.new("TextLabel")
SubTitle.Position = UDim2.fromOffset(16, 32)
SubTitle.Size = UDim2.new(1, -70, 0, 18)
SubTitle.BackgroundTransparency = 1
SubTitle.Font = Enum.Font.Gotham
SubTitle.TextSize = 13
SubTitle.TextXAlignment = Enum.TextXAlignment.Left
SubTitle.TextColor3 = Color3.fromRGB(140, 160, 185)
SubTitle.Text = "Chon 1 script de chay - RightShift an/hien"
SubTitle.Parent = Top

local Close = Instance.new("TextButton")
Close.AnchorPoint = Vector2.new(1, 0)
Close.Position = UDim2.new(1, -12, 0, 12)
Close.Size = UDim2.fromOffset(32, 32)
Close.BackgroundColor3 = Color3.fromRGB(255, 92, 72)
Close.BorderSizePixel = 0
Close.Font = Enum.Font.GothamBold
Close.TextSize = 15
Close.TextColor3 = Color3.new(1, 1, 1)
Close.Text = "X"
Close.Parent = Top
Instance.new("UICorner", Close).CornerRadius = UDim.new(1, 0)

local Status = Instance.new("TextLabel")
Status.Position = UDim2.fromOffset(16, 68)
Status.Size = UDim2.new(1, -32, 0, 30)
Status.BackgroundColor3 = Color3.fromRGB(15, 25, 45)
Status.BorderSizePixel = 0
Status.Font = Enum.Font.Gotham
Status.TextSize = 13
Status.TextXAlignment = Enum.TextXAlignment.Left
Status.TextColor3 = Color3.fromRGB(0, 230, 118)
Status.Text = "  San sang. Chua chay script nao."
Status.Parent = Main
Instance.new("UICorner", Status).CornerRadius = UDim.new(0, 8)

local List = Instance.new("Frame")
List.Position = UDim2.fromOffset(16, 108)
List.Size = UDim2.new(1, -32, 0, 150)
List.BackgroundTransparency = 1
List.Parent = Main
local Layout = Instance.new("UIListLayout", List)
Layout.Padding = UDim.new(0, 8)
Layout.SortOrder = Enum.SortOrder.LayoutOrder

local Loading = false
local function SetStatus(text, color)
    Status.Text = "  " .. text
    Status.TextColor3 = color or Color3.fromRGB(0, 230, 118)
end

local function RunUrl(name, url)
    if Loading then
        SetStatus("Dang chay 1 script, doi chut...", Color3.fromRGB(255, 196, 84))
        return
    end
    Loading = true
    SetStatus("Dang tai: " .. name .. " ...", Color3.fromRGB(0, 170, 255))
    task.spawn(function()
        local ok, err = pcall(function()
            local chunk = game:HttpGet(url)
            assert(type(chunk) == "string" and #chunk > 0, "Tai file rong / 404")
            loadstring(chunk)()
        end)
        if ok then
            SetStatus("Da chay: " .. name, Color3.fromRGB(0, 230, 118))
        else
            SetStatus("Loi: " .. tostring(err):sub(1, 90), Color3.fromRGB(255, 92, 72))
            warn("[ZVNAI3 VIP] Chay that bai:", name, err)
        end
        Loading = false
    end)
end

for i, s in ipairs(Scripts) do
    local Btn = Instance.new("TextButton")
    Btn.Name = s.Sub
    Btn.LayoutOrder = i
    Btn.Size = UDim2.new(1, 0, 0, 44)
    Btn.BackgroundColor3 = Color3.fromRGB(16, 26, 48)
    Btn.BorderSizePixel = 0
    Btn.Font = Enum.Font.GothamBold
    Btn.TextSize = 15
    Btn.TextXAlignment = Enum.TextXAlignment.Left
    Btn.TextColor3 = Color3.fromRGB(240, 246, 255)
    Btn.Text = "  " .. s.Name
    Btn.Parent = List
    Instance.new("UICorner", Btn).CornerRadius = UDim.new(0, 10)
    Btn.Activated:Connect(function()
        RunUrl(s.Name, s.Url)
    end)
end

local Input = Instance.new("TextBox")
Input.Position = UDim2.fromOffset(16, 268)
Input.Size = UDim2.new(1, -110, 0, 38)
Input.BackgroundColor3 = Color3.fromRGB(16, 26, 48)
Input.BorderSizePixel = 0
Input.Font = Enum.Font.Gotham
Input.TextSize = 13
Input.TextXAlignment = Enum.TextXAlignment.Left
Input.PlaceholderText = "  Dan link script khac (https://...)"
Input.PlaceholderColor3 = Color3.fromRGB(140, 160, 185)
Input.TextColor3 = Color3.fromRGB(240, 246, 255)
Input.ClearTextOnFocus = false
Input.Text = ""
Input.Parent = Main
Instance.new("UICorner", Input).CornerRadius = UDim.new(0, 8)

local RunBtn = Instance.new("TextButton")
RunBtn.Position = UDim2.fromOffset(336, 268)
RunBtn.Size = UDim2.fromOffset(78, 38)
RunBtn.BackgroundColor3 = Color3.fromRGB(0, 170, 255)
RunBtn.BorderSizePixel = 0
RunBtn.Font = Enum.Font.GothamBold
RunBtn.TextSize = 14
RunBtn.TextColor3 = Color3.new(1, 1, 1)
RunBtn.Text = "RUN URL"
RunBtn.Parent = Main
Instance.new("UICorner", RunBtn).CornerRadius = UDim.new(0, 8)

local function RunInput()
    local url = Input.Text:gsub("^%s+", ""):gsub("%s+$", "")
    if url:sub(1, 8) ~= "https://" and url:sub(1, 7) ~= "http://" then
        SetStatus("Link phai bat dau bang https://", Color3.fromRGB(255, 92, 72))
        return
    end
    RunUrl("URL tu nhap", url)
end
RunBtn.Activated:Connect(RunInput)
Input.FocusLost:Connect(function(enter)
    if enter then RunInput() end
end)

local Hint = Instance.new("TextLabel")
Hint.Position = UDim2.fromOffset(16, 316)
Hint.Size = UDim2.new(1, -32, 0, 28)
Hint.BackgroundTransparency = 1
Hint.Font = Enum.Font.Gotham
Hint.TextSize = 12
Hint.TextXAlignment = Enum.TextXAlignment.Left
Hint.TextColor3 = Color3.fromRGB(140, 160, 185)
Hint.Text = "Keo thanh tieu de di chuyen. X de tat. RightShift de an/hien."
Hint.Parent = Main

Close.Activated:Connect(function()
    Gui:Destroy()
end)

UserInputService.InputBegan:Connect(function(input, processed)
    if processed then return end
    if input.KeyCode == Enum.KeyCode.RightShift then
        Main.Visible = not Main.Visible
    end
end)

local dragging, dragStart, frameStart = false, nil, nil
Top.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        frameStart = Main.Position
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then
                dragging = false
            end
        end)
    end
end)
UserInputService.InputChanged:Connect(function(input)
    if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
        local delta = input.Position - dragStart
        Main.Position = UDim2.fromOffset(frameStart.X.Offset + delta.X, frameStart.Y.Offset + delta.Y)
    end
end)

warn("[ZVNAI3 VIP] AllInOneHub da mo. Bam nut script de chay.")
