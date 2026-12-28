-- aThuan Galaxy UI Skin (cosmetic-only prototype)
-- Applies a purple/black appearance to a detected hub ScreenGui.
-- It does not load scripts, bypass keys, or add gameplay functions.

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local Player = Players.LocalPlayer

local COLORS = {
    Purple = Color3.fromRGB(174, 72, 255),
    Pink = Color3.fromRGB(238, 82, 220),
    Deep = Color3.fromRGB(20, 10, 36),
    Panel = Color3.fromRGB(31, 17, 53),
    Text = Color3.fromRGB(246, 235, 255),
}

local SKIP = {
    PlayerGui = true, TouchGui = true, Chat = true,
    BubbleChat = true, RobloxGui = true,
}

local function getRoots()
    local roots = {Player:WaitForChild("PlayerGui")}
    if gethui then
        local ok, ui = pcall(gethui)
        if ok and ui then table.insert(roots, ui) end
    end
    return roots
end

local function findHub()
    for _, root in ipairs(getRoots()) do
        for _, obj in ipairs(root:GetDescendants()) do
            if obj:IsA("TextLabel") or obj:IsA("TextButton") then
                local text = string.lower(obj.Text or "")
                if text:find("ajjans", 1, true)
                    or text:find("bloxfruit", 1, true)
                    or text:find("a thuan", 1, true) then
                    local gui = obj:FindFirstAncestorOfClass("ScreenGui")
                    if gui and not SKIP[gui.Name] then
                        return gui
                    end
                end
            end
        end
    end
end

local function skin(gui)
    if not gui or not gui.Parent then return end

    for _, obj in ipairs(gui:GetDescendants()) do
        if obj:IsA("Frame") or obj:IsA("ScrollingFrame") then
            -- Only recolor strongly red/orange surfaces; preserve other colors.
            local c = obj.BackgroundColor3
            if c.R > 0.48 and c.R > c.G * 1.35 and c.R > c.B * 1.25 then
                obj.BackgroundColor3 = COLORS.Panel
            end
        elseif obj:IsA("TextButton") then
            local c = obj.BackgroundColor3
            if c.R > 0.45 and c.R > c.G * 1.25 then
                obj.BackgroundColor3 = COLORS.Purple
                obj.TextColor3 = COLORS.Text
            end
            local stroke = obj:FindFirstChildOfClass("UIStroke")
            if not stroke then
                stroke = Instance.new("UIStroke")
                stroke.Thickness = 1.2
                stroke.Parent = obj
            end
            stroke.Color = COLORS.Purple
            stroke.Transparency = 0.28
        elseif obj:IsA("TextLabel") then
            local c = obj.TextColor3
            if c.R > 0.5 and c.R > c.G * 1.3 and c.R > c.B * 1.2 then
                obj.TextColor3 = COLORS.Pink
            end
        end
    end

    local rootFrame = gui:FindFirstChildWhichIsA("Frame", true)
    if rootFrame and not rootFrame:FindFirstChild("aThuanGalaxyStroke") then
        local stroke = Instance.new("UIStroke")
        stroke.Name = "aThuanGalaxyStroke"
        stroke.Color = COLORS.Purple
        stroke.Thickness = 1.5
        stroke.Transparency = 0.25
        stroke.Parent = rootFrame
        task.spawn(function()
            while stroke.Parent do
                TweenService:Create(stroke, TweenInfo.new(1.4), {
                    Color = COLORS.Pink, Transparency = 0.12
                }):Play()
                task.wait(1.4)
                if not stroke.Parent then break end
                TweenService:Create(stroke, TweenInfo.new(1.4), {
                    Color = COLORS.Purple, Transparency = 0.3
                }):Play()
                task.wait(1.4)
            end
        end)
    end
end

-- Retry briefly because the hub may appear after this skin is started.
task.spawn(function()
    for _ = 1, 30 do
        local gui = findHub()
        if gui then
            skin(gui)
            -- Re-apply to newly-created UI objects in the same detected hub.
            gui.DescendantAdded:Connect(function()
                task.defer(function()
                    if gui.Parent then skin(gui) end
                end)
            end)
            return
        end
        task.wait(1)
    end
    warn("[aThuan Galaxy] Không tìm thấy menu hub để đổi màu.")
end)
