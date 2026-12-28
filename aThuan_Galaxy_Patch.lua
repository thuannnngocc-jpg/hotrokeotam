-- aThuan_Galaxy_Patch.lua
-- Chay SAU khi UI aThuan hien ra. Van ep truc tiep len UI dang chay:
--   * Doi mau do/hong -> tim galaxy (giu do sang)
--   * Nen menu thanh gradient thien ha
--   * Logo "A" -> avatar cua ban
--   * Sao lap lanh + sao bang bay ngang
-- Khong sua source goc, khong phu thuoc Luarmor.

local Players      = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local LP           = Players.LocalPlayer
local PG           = LP:WaitForChild("PlayerGui")

local GALAXY = {
    deep   = Color3.fromRGB(12, 6, 34),
    mid    = Color3.fromRGB(58, 24, 110),
    purple = Color3.fromRGB(124, 58, 238),
    bright = Color3.fromRGB(168, 85, 247),
    pink   = Color3.fromRGB(232, 121, 249),
    accent = Color3.fromRGB(96, 220, 255),
}

------------------------------------------------------------
-- 1. Tim ScreenGui cua aThuan
------------------------------------------------------------
local function findWindow()
    for _, gui in ipairs(PG:GetChildren()) do
        if gui:IsA("ScreenGui") and gui.Enabled then
            local hit = false
            pcall(function()
                for _, d in ipairs(gui:GetDescendants()) do
                    if d:IsA("TextLabel") and d.Text:lower():find("athuan", 1, true) then
                        hit = true
                        break
                    end
                end
            end)
            if hit then return gui, nil end
        end
    end
    -- fallback: ScreenGui chua Frame co dien tich lon nhat
    local bestGui, bestFrame, bestArea
    for _, gui in ipairs(PG:GetChildren()) do
        if gui:IsA("ScreenGui") and gui.Enabled
           and gui.Name ~= "GalaxyFXOverlay" then
            pcall(function()
                for _, d in ipairs(gui:GetDescendants()) do
                    if d:IsA("Frame") then
                        local s = d.AbsoluteSize
                        local area = s.X * s.Y
                        if area > 40000 and (not bestArea or area > bestArea) then
                            bestArea, bestFrame, bestGui = area, d, gui
                        end
                    end
                end
            end)
        end
    end
    return bestGui, bestFrame
end

------------------------------------------------------------
-- 2. Doi mau do -> tim galaxy
------------------------------------------------------------
local function isReddish(c)
    local r, g, b = c.R * 255, c.G * 255, c.B * 255
    if r < 70 then return false end
    if b > g + 45 then return false end
    return (r - g) > 30 and (r - b) > 10
end

local function remap(c)
    local lum = c.R * 0.299 + c.G * 0.587 + c.B * 0.114
    if lum > 0.72 then return GALAXY.pink
    elseif lum > 0.45 then return GALAXY.bright
    elseif lum > 0.22 then return GALAXY.purple
    else return GALAXY.mid end
end

local COLOR_PROPS = {
    "BackgroundColor3", "TextColor3", "ImageColor3",
    "BorderColor3", "ScrollBarImageColor3",
}

local function paint(inst)
    pcall(function()
        for _, p in ipairs(COLOR_PROPS) do
            local cur = inst[p]
            if typeof(cur) == "Color3" and isReddish(cur) then
                inst[p] = remap(cur)
            end
        end
    end)
end

------------------------------------------------------------
-- 3. Nen gradient thien ha cho khung chinh
------------------------------------------------------------
local function galaxyBackground(frame)
    if frame:GetAttribute("GalaxyBG") then return end
    frame:SetAttribute("GalaxyBG", true)
    pcall(function()
        frame.BackgroundColor3 = GALAXY.deep
        local grad = Instance.new("UIGradient")
        grad.Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0.00, GALAXY.deep),
            ColorSequenceKeypoint.new(0.45, GALAXY.mid),
            ColorSequenceKeypoint.new(0.80, Color3.fromRGB(88, 40, 160)),
            ColorSequenceKeypoint.new(1.00, GALAXY.deep),
        })
        grad.Rotation = 65
        grad.Parent = frame
    end)
end

------------------------------------------------------------
-- 4. Overlay FX: sao + sao bang
------------------------------------------------------------
local fxGui = PG:FindFirstChild("GalaxyFXOverlay")
if not fxGui then
    fxGui = Instance.new("ScreenGui")
    fxGui.Name = "GalaxyFXOverlay"
    fxGui.ResetOnSpawn = false
    fxGui.IgnoreGuiInset = true
    fxGui.DisplayOrder = 99999
    fxGui.Parent = PG
end

local fxRoot = Instance.new("Frame")
fxRoot.Name = "Root"
fxRoot.Size = UDim2.fromScale(1, 1)
fxRoot.BackgroundTransparency = 1
fxRoot.Active = false
fxRoot.Parent = fxGui

for i = 1, 45 do
    local s = Instance.new("TextLabel")
    s.BackgroundTransparency = 1
    s.Size = UDim2.fromOffset(14, 14)
    s.Position = UDim2.fromScale(math.random(), math.random())
    s.Text = (i % 3 == 0) and "✦" or "✧"
    s.TextScaled = true
    s.TextColor3 = (i % 4 == 0) and GALAXY.accent or GALAXY.pink
    s.TextTransparency = 0.45
    s.Parent = fxRoot
    task.spawn(function()
        while s.Parent do
            local tw = TweenService:Create(s,
                TweenInfo.new(math.random(12, 30) / 10,
                    Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true),
                { TextTransparency = 0.9 })
            tw:Play()
            task.wait(4)
        end
    end)
end

local function spawnStreak()
    pcall(function()
        local f = Instance.new("Frame")
        f.BorderSizePixel = 0
        f.Size = UDim2.fromOffset(math.random(90, 170), 2)
        f.Rotation = -24
        f.BackgroundColor3 = GALAXY.pink
        local g = Instance.new("UIGradient")
        g.Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 1),
            NumberSequenceKeypoint.new(1, 0.1),
        })
        g.Parent = f
        f.Position = UDim2.fromScale(math.random(10, 80) / 100, math.random(-10, 0) / 100)
        f.Parent = fxRoot
        local target = f.Position + UDim2.fromOffset(-math.random(500, 900), math.random(400, 700))
        local tw = TweenService:Create(f,
            TweenInfo.new(math.random(8, 14) / 10, Enum.EasingStyle.Linear),
            { Position = target, BackgroundTransparency = 1 })
        tw:Play()
        tw.Completed:Connect(function() f:Destroy() end)
    end)
end

for _ = 1, 12 do task.spawn(spawnStreak) end
task.spawn(function()
    while fxGui.Parent do
        task.wait(math.random(15, 35) / 10)
        spawnStreak()
    end
end)

------------------------------------------------------------
-- 5. Avatar de logo "A"
------------------------------------------------------------
local avatarUrl = nil
task.spawn(function()
    local ok, url = pcall(function()
        return Players:GetUserThumbnailAsync(
            LP.UserId,
            Enum.ThumbnailType.AvatarBust,
            Enum.ThumbnailSize.Size420x420)
    end)
    if ok then avatarUrl = url end
end)

local function replaceLogo(win)
    pcall(function()
        for _, d in ipairs(win:GetDescendants()) do
            if d:IsA("TextLabel") and not d:GetAttribute("GalaxyAvatar") then
                local t = d.Text:gsub("%s", "")
                if t == "A" or t == "a" then
                    d:SetAttribute("GalaxyAvatar", true)
                    local holder = Instance.new("ImageLabel")
                    holder.Name = "GalaxyAvatar"
                    holder.Size = d.Size
                    holder.Position = d.Position
                    holder.AnchorPoint = d.AnchorPoint
                    holder.BackgroundColor3 = GALAXY.deep
                    holder.BorderSizePixel = 0
                    holder.ScaleType = Enum.ScaleType.Crop
                    holder.Image = avatarUrl
                    local c = Instance.new("UICorner")
                    c.CornerRadius = UDim.new(1, 0)
                    c.Parent = holder
                    holder.Parent = d.Parent
                    d.TextTransparency = 1
                end
            end
        end
    end)
end

------------------------------------------------------------
-- 6. Vong chinh
------------------------------------------------------------
local function applyOnce()
    local win, mainFrame = findWindow()
    if not win then return end
    for _, d in ipairs(win:GetDescendants()) do paint(d) end
    if mainFrame then galaxyBackground(mainFrame) end
    replaceLogo(win)
    if not win:GetAttribute("GalaxyHooked") then
        win:SetAttribute("GalaxyHooked", true)
        win.DescendantAdded:Connect(function(d) paint(d) end)
    end
end

task.spawn(function()
    while fxGui.Parent do
        applyOnce()
        task.wait(1.5)
    end
end)
