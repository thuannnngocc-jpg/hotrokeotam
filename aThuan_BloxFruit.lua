--[[
    aThuan BloxFruit - Key Gate v14 (CHUYỂN SANG AJJANSHUB + OVERLAY)
    - Giao diện bảng key tím bo góc, không phủ nền galaxy bên ngoài
    - Nhập key -> check qua server athuangate-t3k9.web.zaka.live (hub_keys)
    - Key hợp lệ (active, chưa hết hạn) -> load AJJANSHUB NOKEY (bypass key)
    - TỰ ĐỘNG ĐÈ "AjjansHub" -> "aThuan BloxFruit" + avatar
    - Tự destroy bảng "KEY SYSTEM" nếu script gốc có (quét PlayerGui 60s)
]]

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local HttpService = game:GetService("HttpService")
local RunService = game:GetService("RunService")

local Player = Players.LocalPlayer
local PlayerGui = Player:WaitForChild("PlayerGui")

local CONFIG = {
    KeyApi = "https://athuangate-t3k9.web.zaka.live/api/collections/hub_keys/records",
    Source = "https://raw.githubusercontent.com/thuannnngocc-jpg/athuan-api/refs/heads/main/ajjanshub_nokey.lua",
    GateTitle = "aThuan BloxFruit",
    AccentColor = Color3.fromRGB(176, 72, 255),
    GetKeyUrl = "https://fnote.net/notes/Anr60P",
    DiscordUrl = "https://discord.gg/D4BPqVbrnm",
}

-- ============ THEME: ĐỔI MÀU TOÀN BỘ MENU (gate + menu script gốc) ============
-- Sửa màu dưới đây là toàn bộ UI đổi theo. Tông tím galaxy phát sáng
local THEME = {
    Accent  = Color3.fromRGB(174, 72, 255),  -- tím galaxy phát sáng
    Accent2 = Color3.fromRGB(255, 75, 220),  -- hồng tím nebula
    Bg      = Color3.fromRGB(18, 8, 38),     -- nền tím vũ trụ tối
    Text    = Color3.fromRGB(245, 228, 255), -- chữ trắng tím
}


local function notify(text, duration)
    pcall(function()
        game:GetService("StarterGui"):SetCore("SendNotification", {
            Title = "aThuan BloxFruit",
            Text = text,
            Duration = duration or 4,
        })
    end)
end

-- ============ KEY VALIDATE (tích hợp từ aThuan_KeySystem v19) ============
local function escKey(k)
    return k:gsub("\\", "\\\\"):gsub("'", "\\'")
end

local function httpGetRaw(url)
    local ok, res = pcall(function()
        if request then
            return request({Url = url, Method = "GET", Headers = {["Accept"] = "application/json"}}).Body
        elseif syn and syn.request then
            return syn.request({Url = url, Method = "GET", Headers = {["Accept"] = "application/json"}}).Body
        elseif http_request then
            return http_request({Url = url, Method = "GET", Headers = {["Accept"] = "application/json"}}).Body
        elseif http and http.get then
            return http.get(url)
        else
            return game:HttpGet(url)
        end
    end)
    if ok then return res end
    return nil, res
end

local function normKey(k)
    return (k or ""):gsub("^[%s%c]+", ""):gsub("[%s%c]+$", "")
end

-- trả về: true (hợp lệ), false (sai/hết hạn/vô hiệu), nil (lỗi mạng)
local function validateKey(rawKey)
    local key = normKey(rawKey)
    if key == "" then return false, "Chưa nhập key" end

    local url = CONFIG.KeyApi
        .. "?perPage=1&filter=(key='" .. escKey(key) .. "')"
        .. "&fields=id,key,note,expires,active,created"

    local body, err = httpGetRaw(url)
    if not body then
        warn("[aThuan] Lỗi kết nối server key: " .. tostring(err))
        return nil, "Không kết nối được server key"
    end

    local ok, data = pcall(function() return HttpService:JSONDecode(body) end)
    if not ok or type(data) ~= "table" then
        warn("[aThuan] Response không phải JSON: " .. tostring(body):sub(1, 200))
        return nil, "Server trả dữ liệu lỗi"
    end

    local items = data.items
    if type(items) ~= "table" or #items == 0 then
        return false, "Key không tồn tại"
    end

    local rec = items[1]
    if rec.active == false then
        return false, "Key đã bị vô hiệu hóa"
    end

    if rec.expires and rec.expires ~= "" then
        local today = os.date("!%Y-%m-%d")
        if rec.expires < today then
            return false, "Key đã hết hạn (" .. rec.expires .. ")"
        end
    end

    return true, rec.note ~= "" and rec.note or "Key hợp lệ"
end

-- ============ AVATAR ASSET (dùng chung cho gate + overlay) ============
-- Ảnh aThuan_BloxFruit_avatar đã tải lên Roblox Creator Dashboard
local avatarAssetId = "rbxthumb://type=Asset&id=94936326411749&w=420&h=420"

-- ============ OVERLAY: ĐÈ "AJJANSHUB" -> "ATHUAN BLOXFRUIT" + AVATAR ============
-- CHỈ đụng vào GUI của hub (cửa sổ menu script gốc).
-- KHÔNG quét HUD game, KHÔNG quét TouchGui (nút di chuyển / nút nhảy) -> avatar
-- không còn dán lên nút điều khiển của game.
local hubGuiCache = {}
local HUB_SKIP_NAMES = {
    ["aThuanGate"] = true, ["aThuanGalaxy"] = true, ["RobloxGui"] = true,
    ["TouchGui"] = true, ["Chat"] = true, ["PlayerList"] = true,
}

local function getOverlayRoots()
    local roots = {}
    if gethui then
        local ok, hu = pcall(gethui)
        if ok and hu then table.insert(roots, hu) end
    end
    pcall(function()
        local cg = game:GetService("CoreGui")
        if cg then table.insert(roots, cg) end
    end)
    table.insert(roots, PlayerGui)
    return roots
end

local function discoverHubGuis()
    for _, root in ipairs(getOverlayRoots()) do
        pcall(function()
            for _, obj in ipairs(root:GetDescendants()) do
                if obj:IsA("TextLabel") or obj:IsA("TextButton") then
                    local t = string.lower(obj.Text or "")
                    if string.find(t, "ajjans", 1, true)
                        or string.find(t, "athuan", 1, true)
                        or string.find(t, "bloxfruit", 1, true) then
                        local gui = obj:FindFirstAncestorOfClass("ScreenGui")
                        if gui and not HUB_SKIP_NAMES[gui.Name] then
                            hubGuiCache[gui] = true
                        end
                    end
                end
            end
        end)
    end
end

-- đè chữ + avatar/logo trong 1 ScreenGui của hub
local function applyOverlay(gui)
    if not gui or not gui.Parent then return end
    pcall(function()
        for _, obj in ipairs(gui:GetDescendants()) do
            if obj:IsA("TextLabel") or obj:IsA("TextButton") then
                local t = obj.Text or ""
                if t ~= "" and string.find(string.lower(t), "ajjans", 1, true) then
                    local nt = string.gsub(t, "[Aa][Jj][Jj][Aa][Nn][Ss]%s*[Hh][Uu][Bb]", "aThuan BloxFruit")
                    nt = string.gsub(nt, "[Aa][Jj][Jj][Aa][Nn][Ss]", "aThuan")
                    obj.Text = nt
                end
            end
        end
    end)
    pcall(function()
        for _, obj in ipairs(gui:GetDescendants()) do
            if obj:IsA("ImageLabel") or obj:IsA("ImageButton") then
                local n = string.lower(obj.Name or "")
                local img = tostring(obj.Image or "")
                local oldImage = string.find(img, "rbxassetid://18782762381", 1, true)
                    or string.find(img, "rbxthumb://type=Avatar", 1, true)
                    or string.find(img, "rbxthumb://type=HeadShot", 1, true)
                    or string.find(img, "94936326411749", 1, true)
                if string.find(n, "ajjans", 1, true) or string.find(n, "logo", 1, true)
                    or string.find(n, "avatar", 1, true) or oldImage then
                    if img ~= avatarAssetId then
                        obj.Image = avatarAssetId
                        obj.ImageTransparency = 0
                        obj.ImageColor3 = Color3.new(1, 1, 1)
                    end
                end
            end
            if obj:IsA("TextLabel") or obj:IsA("TextButton") then
                local t = obj.Text or ""
                if string.find(t, "discord.gg/", 1, true) then
                    obj.Text = string.gsub(t, "discord%.gg/[%w%-_]+", CONFIG.DiscordUrl)
                end
            end
        end
    end)
end

local overlayTicks = 0
local function overlayTick()
    overlayTicks = overlayTicks + 1
    local hasAny = false
    for gui in pairs(hubGuiCache) do
        if gui.Parent then hasAny = true else hubGuiCache[gui] = nil end
    end
    -- chưa biết GUI hub hoặc định kỳ ~10s thì quét lại toàn bộ
    if not hasAny or overlayTicks % 5 == 1 then
        discoverHubGuis()
    end
    local list = {}
    for gui in pairs(hubGuiCache) do
        if gui.Parent then list[#list + 1] = gui end
    end
    for _, gui in ipairs(list) do
        applyOverlay(gui)
    end
end

task.spawn(function()
    while true do
        overlayTick()
        task.wait(2)
    end
end)

-- ============ HỦY BẢNG KEY THỨ 2 CỦA SCRIPT GỐC ============
keyPassed = false -- cờ: true khi đã vào script chính -> ngừng destroy UI
task.spawn(function()
    local patterns = { "KEY SYSTEM", "Key System", "LẤY LINK KEY", "KIỂM TRA KEY" }
    local deadline = os.time() + 60
    while os.time() < deadline and not keyPassed do
        for _, gui in ipairs(PlayerGui:GetChildren()) do
            if gui:IsA("ScreenGui") and gui.Name ~= "aThuanGate" then
                for _, obj in ipairs(gui:GetDescendants()) do
                    if obj:IsA("TextLabel") or obj:IsA("TextButton") then
                        local t = obj.Text or ""
                        for _, pat in ipairs(patterns) do
                            if string.find(t, pat, 1, true) then
                                local root = obj
                                for _ = 1, 6 do
                                    if root.Parent and root.Parent ~= PlayerGui then
                                        root = root.Parent
                                    end
                                end
                                pcall(function() root:Destroy() end)
                                notify("Đã tắt bảng key của script gốc", 3)
                                return
                            end
                        end
                    end
                end
            end
        end
        task.wait(0.5)
    end
end)

-- ============ GATE KEY UI (GALAXY THEME) ============
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "aThuanGate"
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
pcall(function() ScreenGui.Parent = PlayerGui end)

-- Đã bỏ toàn bộ nền galaxy, nebula và hiệu ứng sao băng ngoài bảng.
-- Chỉ giữ ScreenGui trong suốt để nền game phía sau vẫn nhìn thấy.
local conn = nil

-- ===== FRAME CHÍNH =====
local Frame = Instance.new("Frame")
Frame.Size = UDim2.new(0, 420, 0, 380)
Frame.Position = UDim2.new(0.5, -210, 0.5, -190)
Frame.BackgroundColor3 = THEME.Bg
Frame.BorderSizePixel = 0
Frame.Parent = ScreenGui

-- Tự co giãn nhẹ trên màn hình điện thoại nhỏ
local PanelScale = Instance.new("UIScale")
PanelScale.Scale = 1
PanelScale.Parent = Frame
local function updatePanelScale()
    local camera = workspace.CurrentCamera
    if camera then
        local viewport = camera.ViewportSize
        PanelScale.Scale = math.clamp(math.min(viewport.X / 460, viewport.Y / 420), 0.78, 1)
    end
end
updatePanelScale()
if workspace.CurrentCamera then
    workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(updatePanelScale)
end

local UICorner = Instance.new("UICorner")
UICorner.CornerRadius = UDim.new(0, 26)
UICorner.Parent = Frame

-- Outer glow tím tạo chiều sâu cho khung kính thiên hà
local OuterGlow = Instance.new("UIStroke")
OuterGlow.Color = THEME.Accent
OuterGlow.Thickness = 2
OuterGlow.Transparency = 0.35
OuterGlow.Parent = Frame

local InnerGlow = Instance.new("UIStroke")
InnerGlow.Color = THEME.Accent2
InnerGlow.Thickness = 1
InnerGlow.Transparency = 0.6
InnerGlow.Parent = Frame

-- Gradient tím galaxy cho frame
local FrameGradient = Instance.new("UIGradient")
FrameGradient.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, THEME.Bg),
    ColorSequenceKeypoint.new(0.5, THEME.Accent),
    ColorSequenceKeypoint.new(1, THEME.Bg),
})
FrameGradient.Transparency = NumberSequence.new({
    NumberSequenceKeypoint.new(0, 0.15),
    NumberSequenceKeypoint.new(0.5, 0.55),
    NumberSequenceKeypoint.new(1, 0.15),
})
FrameGradient.Rotation = 45
FrameGradient.Parent = Frame

-- ===== TIÊU ĐỀ =====
local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, 0, 0, 46)
Title.Position = UDim2.new(0, 0, 0, 10)
Title.BackgroundTransparency = 1
Title.Text = "aThuan BloxFruit"
Title.TextColor3 = THEME.Text
Title.TextSize = 24
Title.Font = Enum.Font.GothamBold
Title.Parent = Frame

local TitleGradient = Instance.new("UIGradient")
TitleGradient.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, THEME.Accent2),
    ColorSequenceKeypoint.new(0.5, THEME.Text),
    ColorSequenceKeypoint.new(1, THEME.Accent),
})
TitleGradient.Parent = Title

local SubTitle = Instance.new("TextLabel")
SubTitle.Size = UDim2.new(1, 0, 0, 20)
SubTitle.Position = UDim2.new(0, 0, 0, 54)
SubTitle.BackgroundTransparency = 1
SubTitle.Text = "Hệ thống key bảo mật v14"
SubTitle.TextColor3 = THEME.Accent
SubTitle.TextSize = 13
SubTitle.Font = Enum.Font.Gotham
SubTitle.Parent = Frame

-- ===== AVATAR =====
local Avatar = Instance.new("ImageLabel")
Avatar.Size = UDim2.new(0, 64, 0, 64)
Avatar.Position = UDim2.new(0.5, -32, 0, 82)
Avatar.BackgroundColor3 = THEME.Bg
Avatar.Image = avatarAssetId
Avatar.Parent = Frame
local AvatarCorner = Instance.new("UICorner")
AvatarCorner.CornerRadius = UDim.new(1, 0)
AvatarCorner.Parent = Avatar
local AvatarStroke = Instance.new("UIStroke")
AvatarStroke.Color = THEME.Accent
AvatarStroke.Thickness = 2
AvatarStroke.Parent = Avatar

-- ===== Ô NHẬP KEY =====
local KeyBox = Instance.new("TextBox")
KeyBox.Size = UDim2.new(1, -60, 0, 44)
KeyBox.Position = UDim2.new(0, 30, 0, 160)
KeyBox.BackgroundColor3 = THEME.Bg
KeyBox.PlaceholderText = "Nhập key của bạn..."
KeyBox.PlaceholderColor3 = THEME.Accent
KeyBox.Text = ""
KeyBox.TextColor3 = THEME.Text
KeyBox.TextSize = 14
KeyBox.Font = Enum.Font.Gotham
KeyBox.ClearTextOnFocus = false
KeyBox.Parent = Frame
local KeyBoxCorner = Instance.new("UICorner")
KeyBoxCorner.CornerRadius = UDim.new(0, 12)
KeyBoxCorner.Parent = KeyBox
local KeyBoxStroke = Instance.new("UIStroke")
KeyBoxStroke.Color = THEME.Accent
KeyBoxStroke.Thickness = 1.5
KeyBoxStroke.Transparency = 0.4
KeyBoxStroke.Parent = KeyBox

-- ===== NÚT KIỂM TRA KEY =====
local CheckBtn = Instance.new("TextButton")
CheckBtn.Size = UDim2.new(1, -60, 0, 44)
CheckBtn.Position = UDim2.new(0, 30, 0, 212)
CheckBtn.BackgroundColor3 = THEME.Accent
CheckBtn.Text = "KIỂM TRA KEY"
CheckBtn.TextColor3 = THEME.Text
CheckBtn.TextSize = 15
CheckBtn.Font = Enum.Font.GothamBold
CheckBtn.Parent = Frame
local CheckBtnCorner = Instance.new("UICorner")
CheckBtnCorner.CornerRadius = UDim.new(0, 12)
CheckBtnCorner.Parent = CheckBtn
local CheckBtnStroke = Instance.new("UIStroke")
CheckBtnStroke.Color = THEME.Accent2
CheckBtnStroke.Thickness = 1.5
CheckBtnStroke.Transparency = 0.5
CheckBtnStroke.Parent = CheckBtn

-- ===== TRẠNG THÁNG =====
local Status = Instance.new("TextLabel")
Status.Size = UDim2.new(1, -40, 0, 18)
Status.Position = UDim2.new(0, 20, 0, 320)
Status.BackgroundTransparency = 1
Status.Text = "Chờ nhập key..."
Status.TextColor3 = THEME.Accent
Status.TextSize = 12
Status.Font = Enum.Font.Gotham
Status.Parent = Frame

-- ===== NÚT NHỎ: LẤY KEY / DISCORD =====
local function makeMiniBtn(text, color)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0.5, -35, 0, 42)
    btn.BackgroundColor3 = color
    btn.Text = text
    btn.TextColor3 = THEME.Text
    btn.TextSize = 12
    btn.Font = Enum.Font.GothamBold
    btn.Parent = Frame
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, 10)
    c.Parent = btn
    return btn
end

local GetKeyBtn = makeMiniBtn("🔑 LẤY KEY", THEME.Accent2)
GetKeyBtn.Parent = Frame
GetKeyBtn.Size = UDim2.new(0.5, -35, 0, 42)
GetKeyBtn.Position = UDim2.new(0, 30, 0, 268)
local DiscordBtn = makeMiniBtn("💬 DISCORD", THEME.Accent)
DiscordBtn.Size = UDim2.new(0.5, -35, 0, 42)
DiscordBtn.Position = UDim2.new(0.5, 5, 0, 268)

local function copyText(txt)
    local ok = pcall(function()
        if setclipboard then setclipboard(txt) end
        if toclipboard then toclipboard(txt) end
    end)
    return ok
end

GetKeyBtn.MouseButton1Click:Connect(function()
    if copyText(CONFIG.GetKeyUrl) then
        GetKeyBtn.Text = "✓ ĐÃ COPY LINK KEY"
        notify("Đã copy link lấy key! Dán vào trình duyệt để lấy key", 4)
        task.wait(2)
        GetKeyBtn.Text = "🔑 LẤY KEY"
    else
        notify("Link lấy key: " .. CONFIG.GetKeyUrl, 8)
    end
end)

DiscordBtn.MouseButton1Click:Connect(function()
    if copyText(CONFIG.DiscordUrl) then
        DiscordBtn.Text = "✓ ĐÃ COPY DISCORD"
        notify("Đã copy link Discord mới!", 4)
        task.wait(2)
        DiscordBtn.Text = "💬 DISCORD"
    else
        notify("Discord: " .. CONFIG.DiscordUrl, 8)
    end
end)

-- Hiệu ứng hover cho nút
CheckBtn.MouseEnter:Connect(function()
    TweenService:Create(CheckBtn, TweenInfo.new(0.15), {Size = UDim2.new(1, -56, 0, 46)}):Play()
end)
CheckBtn.MouseLeave:Connect(function()
    TweenService:Create(CheckBtn, TweenInfo.new(0.15), {Size = UDim2.new(1, -60, 0, 44)}):Play()
end)

-- Hiệu ứng rung frame khi key sai
local function shakeFrame()
    local origPos = Frame.Position
    for i = 1, 6 do
        Frame.Position = origPos + UDim2.new(0, (i % 2 == 0) and 8 or -8, 0, 0)
        task.wait(0.04)
    end
    Frame.Position = origPos
end

local checking = false
local function loadMainScript()
    keyPassed = true
    checking = true
    CheckBtn.Text = "ĐANG TẢI SCRIPT..."
    Status.Text = "Đang tải script chính..."
    Status.TextColor3 = Color3.fromRGB(120, 255, 120)
    notify("Key hợp lệ! Chào mừng đến aThuan BloxFruit...", 4)
    task.wait(0.3)
    if conn then conn:Disconnect() end
    ScreenGui:Destroy()

    task.spawn(function()
        local okLoad, err = pcall(function()
            local src = game:HttpGet(CONFIG.Source)
            local f, lerr = loadstring(src)
            if not f then error("loadstring fail: " .. tostring(lerr)) end
            f()
        end)
        if not okLoad then
            warn("[aThuan] Lỗi load script gốc: " .. tostring(err))
            notify("Lỗi tải script: " .. tostring(err):sub(1, 80), 6)
            checking = false
        end
    end)
end

-- Nút check key: gọi API v19, đúng mới cho vào script chính
local function onCheck()
    if checking then return end
    local key = normKey(KeyBox.Text)
    if key == "" then
        Status.Text = "Hãy nhập key trước đã!"
        Status.TextColor3 = Color3.fromRGB(255, 180, 80)
        shakeFrame()
        notify("Chưa nhập key", 3)
        return
    end

    checking = true
    CheckBtn.Text = "ĐANG KIỂM TRA..."
    Status.Text = "Đang kiểm tra key qua server..."
    Status.TextColor3 = Color3.fromRGB(180, 180, 255)

    task.spawn(function()
        local ok, msg = validateKey(key)

        if ok then
            notify("✅ " .. tostring(msg), 3)
            loadMainScript()
        elseif ok == false then
            -- key sai / hết hạn / bị vô hiệu
            Status.Text = "❌ " .. tostring(msg)
            Status.TextColor3 = Color3.fromRGB(255, 90, 90)
            CheckBtn.Text = "KIỂM TRA KEY"
            checking = false
            shakeFrame()
            notify(tostring(msg), 4)
        else
            -- lỗi mạng/server: cho phép thử lại, KHÔNG kẹt màn hình key
            Status.Text = "⚠ " .. tostring(msg) .. " - thử lại"
            Status.TextColor3 = Color3.fromRGB(255, 180, 80)
            CheckBtn.Text = "KIỂM TRA KEY"
            checking = false
            notify(tostring(msg), 4)
        end
    end)
end
CheckBtn.MouseButton1Click:Connect(onCheck)

-- Enter để check nhanh
if conn then conn:Disconnect() end
conn = KeyBox.FocusLost:Connect(function(enterPressed)
    if enterPressed then
        onCheck()
    end
end)

notify("aThuan BloxFruit đã sẵn sàng! Nhập key để vào script", 5)

-- ============ APPLY THEME LÊN BẢNG KEY GATE ============
do
    Frame.BackgroundColor3 = THEME.Bg
    OuterGlow.Color = THEME.Accent
    InnerGlow.Color = THEME.Accent2
    KeyBox.BackgroundColor3 = THEME.Bg
    KeyBox.PlaceholderColor3 = THEME.Accent
    CheckBtn.BackgroundColor3 = THEME.Accent
    pcall(function()
        local g = Frame:FindFirstChildOfClass("UIGradient")
        if g then
            g.Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0, THEME.Bg),
                ColorSequenceKeypoint.new(0.5, THEME.Accent),
                ColorSequenceKeypoint.new(1, THEME.Bg),
            })
            g.Transparency = NumberSequence.new({
                NumberSequenceKeypoint.new(0, 0.15),
                NumberSequenceKeypoint.new(0.5, 0.55),
                NumberSequenceKeypoint.new(1, 0.15),
            })
        end
    end)
    pcall(function()
        local g = CheckBtn:FindFirstChildOfClass("UIGradient")
        if g then
            g.Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0, THEME.Accent),
                ColorSequenceKeypoint.new(1, THEME.Bg),
            })
        end
    end)
    for _, obj in ipairs(Frame:GetDescendants()) do
        if obj:IsA("UIStroke") then
            obj.Color = THEME.Accent
        elseif obj:IsA("TextLabel") or obj:IsA("TextButton") then
            if obj.TextColor3 ~= Color3.fromRGB(255, 255, 255) then
                obj.TextColor3 = THEME.Text
            end
        end
    end
end
-- ============ ĐỘNG CƠ THEME: TÍM GALAXY + SAO BĂNG ============
-- Chạy ngay từ lúc load, KHÔNG chờ cờ keyPassed; menu hub xuất hiện là tự trang trí.
do
    local DO_TRONG = 0.5   -- độ trong của các ô lớn trong menu (0 = đặc, 1 = trong suốt)
    local hubGuis = {}
    local glassed = setmetatable({}, { __mode = "k" })
    local checkedAt = setmetatable({}, { __mode = "k" })

    local function dbg(msg)
        pcall(function() print("[aThuan-theme] " .. tostring(msg)) end)
    end

    local function rootsList()
        local ok, r = pcall(getOverlayRoots)
        if ok and type(r) == "table" then return r end
        return { PlayerGui }
    end

    -- ===== ĐỔI MÀU: ĐỎ / HỒNG ĐỎ -> TÍM GALAXY =====
    -- Trả nil = không phải màu đỏ -> giữ nguyên.
    local function toGalaxy(c, isBg, big)
        if not c then return nil end
        local h, s, v = c:ToHSV()
        if s <= 0.12 then return nil end
        if not (h <= 0.105 or h >= 0.895) then return nil end
        local nh = 0.748 + (h <= 0.105 and h * 0.5 or (1 - h) * 0.5)
        local ns = math.clamp(s * 0.92, 0, 1)
        local nv = v
        if isBg then
            if big then
                nv = math.min(v, 0.42)           -- mảng nền lớn: tím vũ trụ tối
            else
                nv = math.clamp(v, 0.35, 0.85)   -- nút nhỏ: tím neon
            end
        end
        return Color3.fromHSV(nh, ns, nv)
    end

    local function shiftObj(obj)
        local changed = false
        local isText = obj:IsA("TextLabel") or obj:IsA("TextButton") or obj:IsA("TextBox")
        if isText then
            local tc = toGalaxy(obj.TextColor3, false, false)
            if tc then obj.TextColor3 = tc; changed = true end
            if obj:IsA("TextBox") then
                local pc = toGalaxy(obj.PlaceholderColor3, false, false)
                if pc then obj.PlaceholderColor3 = pc; changed = true end
            end
            if obj:IsA("TextLabel") or obj:IsA("TextButton") then
                if (obj.TextStrokeTransparency or 0) < 0.95 then
                    local sc = toGalaxy(obj.TextStrokeColor3, false, false)
                    if sc then obj.TextStrokeColor3 = sc; changed = true end
                end
            end
            local tsz = obj.AbsoluteSize
            local bg = toGalaxy(obj.BackgroundColor3, true, (tsz.X * tsz.Y) >= 16000)
            if bg then obj.BackgroundColor3 = bg; changed = true end
        elseif obj:IsA("GuiObject") then
            local sz = obj.AbsoluteSize
            local bg = toGalaxy(obj.BackgroundColor3, true, (sz.X * sz.Y) >= 16000)
            if bg then obj.BackgroundColor3 = bg; changed = true end
        end
        if obj:IsA("CanvasGroup") then
            local gc = toGalaxy(obj.GroupColor3, false, false)
            if gc then obj.GroupColor3 = gc; changed = true end
        end
        if obj:IsA("ImageLabel") or obj:IsA("ImageButton") then
            local ic = toGalaxy(obj.ImageColor3, false, false)
            if ic then obj.ImageColor3 = ic; changed = true end
            -- ảnh nền lớn (banner / viền đỏ dán bằng texture) -> làm mờ để lộ nền thiên hà
            local isz = obj.AbsoluteSize
            local area = isz.X * isz.Y
            local nm = string.lower(obj.Name or "")
            local keep = string.find(nm, "avatar", 1, true) or string.find(nm, "logo", 1, true)
                or string.find(nm, "icon", 1, true)
            if not keep and area >= 4000 and obj.Visible then
                local want = area >= 8000 and 1 or 0.9
                if (obj.ImageTransparency or 0) < want then obj.ImageTransparency = want end
            end
        end
        if obj:IsA("UIStroke") then
            local sc = toGalaxy(obj.Color, false, false)
            if sc then obj.Color = sc; changed = true end
        elseif obj:IsA("UIGradient") then
            local seq = obj.Color
            if seq then
                local pts = {}
                local changed = false
                local kps = seq.Keypoints
                for i = 1, #kps do
                    local kp = kps[i]
                    local c = toGalaxy(kp.Value, false, false)
                    if c then
                        changed = true
                        pts[i] = ColorSequenceKeypoint.new(kp.Time, c)
                    else
                        pts[i] = ColorSequenceKeypoint.new(kp.Time, kp.Value)
                    end
                end
                if changed then obj.Color = ColorSequence.new(pts) end
            end
        end
        return changed
    end

    -- gắn móc theo dõi: hub vẽ lại màu đỏ là lập tức đổi tím ngay, không chờ vòng quét
    local hooked = setmetatable({}, { __mode = "k" })
    local function hookObj(obj)
        if hooked[obj] then return end
        hooked[obj] = true
        for _, prop in ipairs({ "BackgroundColor3", "TextColor3", "ImageColor3", "GroupColor3", "Color" }) do
            pcall(function()
                obj:GetPropertyChangedSignal(prop):Connect(function()
                    pcall(shiftObj, obj)
                end)
            end)
        end
    end

    local function paintTree(gui)
        if not gui or not gui.Parent then return end
        pcall(function()
            for _, d in ipairs(gui:GetDescendants()) do
                if d.Name ~= "aThuanGalaxy" and not d:FindFirstAncestor("aThuanGalaxy") then
                    local ok, ch = pcall(shiftObj, d)
                    if ok and ch and not hooked[d] then pcall(hookObj, d) end
                end
            end
        end)
    end

    -- ===== NHẬN DIỆN GUI CỦA HUB =====
    local HUB_WORDS = { "automation", "teleport", "visuals", "raids", "pvp", "combat", "christmas" }
    local function isHubGui(gui)
        if not gui or not gui.Parent then return false, nil end
        if HUB_SKIP_NAMES[gui.Name] or gui.Name == "aThuanGate" then return false, nil end
        local nm = string.lower(gui.Name or "")
        if string.find(nm, "ajjans", 1, true) or string.find(nm, "athuan", 1, true)
            or string.find(nm, "bloxfruit", 1, true) then
            return true, nil
        end
        local hits, title = 0, nil
        pcall(function()
            for _, d in ipairs(gui:GetDescendants()) do
                if d:IsA("TextLabel") or d:IsA("TextButton") or d:IsA("TextBox") then
                    local t = string.lower(d.Text or "")
                    if t ~= "" then
                        if string.find(t, "ajjans", 1, true) or string.find(t, "athuan", 1, true)
                            or string.find(t, "bloxfruit", 1, true) or string.find(t, "blox fruit", 1, true) then
                            title = title or d
                        end
                        for _, w in ipairs(HUB_WORDS) do
                            if string.find(t, w, 1, true) then hits = hits + 1 break end
                        end
                    end
                end
            end
        end)
        return (title ~= nil or hits >= 3), title
    end

    -- quét ScreenGui trong các root (chỉ đi sâu tối đa 3 tầng cho nhẹ)
    local function collectGuis()
        local out = {}
        local function walk(node, depth)
            if depth > 5 then return end
            local ok, kids = pcall(function() return node:GetChildren() end)
            if not ok or type(kids) ~= "table" then return end
            for _, c in ipairs(kids) do
                if c:IsA("ScreenGui") then
                    out[c] = true
                else
                    walk(c, depth + 1)
                end
            end
        end
        for _, root in ipairs(rootsList()) do
            pcall(function() walk(root, 1) end)
        end
        return out
    end

    -- ===== HÀM PHỤ =====
    local function frame(parent, z, props)
        local f = Instance.new("Frame")
        f.Name = "aThuanGalaxy"
        f.BorderSizePixel = 0
        f.BackgroundTransparency = 1
        f.ZIndex = z
        for k, v in pairs(props or {}) do f[k] = v end
        f.Parent = parent
        return f
    end

    local function round(obj, radius)
        local c = Instance.new("UICorner")
        c.CornerRadius = radius
        c.Parent = obj
    end

    local function stroke(obj, thickness, transparency, color)
        local s = Instance.new("UIStroke")
        s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
        s.Thickness = thickness
        s.Transparency = transparency
        s.Color = color
        s.Parent = obj
        return s
    end

    local function loop(obj, seconds, goal, style, reverses, startDelay)
        local info = TweenInfo.new(seconds, style or Enum.EasingStyle.Sine,
            Enum.EasingDirection.InOut, -1, reverses ~= false, startDelay or 0)
        TweenService:Create(obj, info, goal):Play()
    end

    local function colors(list)
        local pts = {}
        for i, c in ipairs(list) do
            pts[i] = ColorSequenceKeypoint.new((i - 1) / (#list - 1), c)
        end
        return ColorSequence.new(pts)
    end

    local function spawnStar(sky)
        local w = math.floor(sky.AbsoluteSize.X)
        local h = math.floor(sky.AbsoluteSize.Y)
        if w < 100 or h < 100 then return end
        local z = math.max(50, math.floor(tonumber(sky.ZIndex) or 50))
        local box = frame(sky, z, { Size = UDim2.fromOffset(70, 70) })
        local head = frame(box, z, {
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.fromScale(0.5, 0.5),
            Size = UDim2.fromOffset(6, 6),
            BackgroundColor3 = Color3.new(1, 1, 1),
            BackgroundTransparency = 0,
        })
        round(head, UDim.new(1, 0))
        stroke(head, 2, 0.05, Color3.fromRGB(235, 200, 255))
        local len = math.random(70, 120)
        local tail = frame(box, z, {
            Position = UDim2.new(0, 35 - len, 0, 33),
            Size = UDim2.fromOffset(len, 3),
            BackgroundColor3 = Color3.fromRGB(235, 200, 255),
            BackgroundTransparency = 0,
        })
        local fade = Instance.new("UIGradient")
        fade.Transparency = NumberSequence.new(1, 0)
        fade.Parent = tail

        local x = math.random(0, w)
        local y = math.random(-30, math.max(0, h - 120))
        local dx, dy = -(w + 80), (h + 80)
        local dur = math.random(110, 170) / 100
        box.Rotation = math.deg(math.atan2(dy, dx))
        box.Position = UDim2.new(0, x, 0, y)
        local tween = TweenService:Create(box,
            TweenInfo.new(dur, Enum.EasingStyle.Linear),
            { Position = UDim2.new(0, x + dx, 0, y + dy) })
        tween.Completed:Connect(function() box:Destroy() end)
        tween:Play()
    end

    -- ===== TÌM KHUNG MENU =====
    local function findWindow(guiList)
        local cam = workspace.CurrentCamera
        local screen = (cam and cam.ViewportSize) or Vector2.new(1280, 720)
        local best, bestGui, bestArea = nil, nil, 0
        local function consider(node, gui)
            if not node or not node.Parent then return end
            local sz = node.AbsoluteSize
            if sz.X < 260 or sz.Y < 150 then return end
            if sz.X > screen.X * 0.97 and sz.Y > screen.Y * 0.97 then return end
            local area = sz.X * sz.Y
            if area > bestArea then
                best, bestGui, bestArea = node, gui, area
            end
        end
        for gui in pairs(guiList) do
            if gui.Parent then
                pcall(function()
                    for _, d in ipairs(gui:GetDescendants()) do
                        if d:IsA("GuiObject") then consider(d, gui) end
                    end
                end)
            end
        end
        return best, bestGui
    end

    -- ===== VẼ NỀN THIÊN HÀ + VIỀN + SAO BĂNG =====
    local function decorate(win, gui)
        for _, old in ipairs(gui:GetChildren()) do
            if old.Name == "aThuanGalaxy" then old:Destroy() end
        end
        local corner = win:FindFirstChildOfClass("UICorner")
        local radius = corner and corner.CornerRadius or UDim.new(0, 14)

        local top = win
        pcall(function()
            while top.Parent and top.Parent ~= gui and top.Parent:IsA("GuiObject") do
                top = top.Parent
            end
        end)
        local baseZ = math.max(tonumber(top.ZIndex) or 1, 2)
        local minZ, maxZ = baseZ, baseZ
        if gui.ZIndexBehavior == Enum.ZIndexBehavior.Global then
            pcall(function()
                for _, d in ipairs(top:GetDescendants()) do
                    if d:IsA("GuiObject") then
                        local z = tonumber(d.ZIndex) or 1
                        if z < minZ then minZ = z end
                        if z > maxZ then maxZ = z end
                    end
                end
            end)
        end
        top.ZIndex = baseZ
        win.ZIndex = math.max(tonumber(win.ZIndex) or 1, minZ)
        local probe = frame(gui, 1, { Size = UDim2.fromOffset(100, 100) })
        local back = frame(gui, math.max(0, minZ - 1))     -- sau menu
        local bz = back.ZIndex
        local front = frame(gui, maxZ + 1)                 -- trên menu (viền + sao băng)

        -- quầng sáng tím "thở" quanh menu
        for _, g in ipairs({ { 5, 0.45, 0.7 }, { 11, 0.72, 0.87 }, { 18, 0.86, 0.95 } }) do
            local halo = frame(back, bz, { Size = UDim2.fromScale(1, 1) })
            round(halo, radius)
            local s = stroke(halo, g[1], g[2], Color3.fromRGB(165, 70, 255))
            loop(s, 1.8, { Transparency = g[3] })
        end

        -- nền vũ trụ
        local space = frame(back, bz, {
            Size = UDim2.fromScale(1, 1),
            BackgroundColor3 = Color3.new(1, 1, 1),
            BackgroundTransparency = 0.04,
            ClipsDescendants = true,
        })
        round(space, radius)
        local grad = Instance.new("UIGradient")
        grad.Color = colors({
            Color3.fromRGB(10, 4, 28), Color3.fromRGB(58, 14, 108), Color3.fromRGB(120, 28, 150),
            Color3.fromRGB(34, 32, 120), Color3.fromRGB(8, 4, 24),
        })
        grad.Rotation = 20
        grad.Parent = space
        loop(grad, 9, { Rotation = 60 })

        -- tinh vân
        local clouds = {
            { 0.18, 0.22, 220, Color3.fromRGB(230, 60, 230) },
            { 0.82, 0.30, 260, Color3.fromRGB(70, 110, 255) },
            { 0.55, 0.88, 240, Color3.fromRGB(160, 60, 255) },
        }
        for _, c in ipairs(clouds) do
            local cloud = frame(space, bz, {
                AnchorPoint = Vector2.new(0.5, 0.5),
                Position = UDim2.fromScale(c[1], c[2]),
                Size = UDim2.fromOffset(c[3], c[3]),
            })
            for i = 1, 5 do
                local puff = frame(cloud, bz, {
                    AnchorPoint = Vector2.new(0.5, 0.5),
                    Position = UDim2.fromScale(0.5, 0.5),
                    Size = UDim2.fromScale(i / 5, i / 5),
                    BackgroundColor3 = c[4],
                    BackgroundTransparency = 0.92,
                })
                round(puff, UDim.new(1, 0))
            end
            loop(cloud, math.random(7, 11), { Position = UDim2.fromScale(c[1] + 0.07, c[2] - 0.06) })
        end

        -- sao lấp lánh
        for _ = 1, 55 do
            local size = math.random(1, 3)
            local star = frame(space, bz, {
                Position = UDim2.fromScale(math.random(2, 98) / 100, math.random(2, 98) / 100),
                Size = UDim2.fromOffset(size, size),
                BackgroundColor3 = math.random() < 0.7 and Color3.new(1, 1, 1) or Color3.fromRGB(230, 180, 255),
                BackgroundTransparency = 0,
            })
            round(star, UDim.new(1, 0))
            loop(star, math.random(8, 22) / 10, { BackgroundTransparency = 0.9 }, nil, true, math.random(0, 20) / 10)
        end

        -- viền galaxy chạy vòng quanh
        local edge = frame(front, front.ZIndex + 1, { Size = UDim2.fromScale(1, 1) })
        round(edge, radius)
        local line = stroke(edge, 2.5, 0, Color3.new(1, 1, 1))
        local flow = Instance.new("UIGradient")
        flow.Color = colors({
            Color3.fromRGB(150, 60, 255), Color3.fromRGB(255, 80, 230), Color3.fromRGB(90, 170, 255),
            Color3.fromRGB(200, 100, 255), Color3.fromRGB(150, 60, 255),
        })
        flow.Parent = line
        loop(flow, 4, { Rotation = 360 }, Enum.EasingStyle.Linear, false)

        -- sao băng rơi khắp menu
        local sky = frame(front, front.ZIndex + 1, { Size = UDim2.fromScale(1, 1), ClipsDescendants = true })
        local function seed()
            for _ = 1, 8 do pcall(spawnStar, sky) end
        end
        seed()
        task.spawn(function()
            while sky.Parent do
                if front.Visible then
                    pcall(spawnStar, sky)
                    if math.random() < 0.6 then pcall(spawnStar, sky) end
                end
                task.wait(math.random(20, 45) / 100)
            end
        end)

        -- các lớp trang trí bám theo menu (kéo, thu nhỏ, ẩn/hiện)
        local function shown(o)
            while o and o:IsA("GuiObject") do
                if not o.Visible or (o:IsA("CanvasGroup") and (o.GroupTransparency or 0) > 0.9) then return false end
                o = o.Parent
            end
            return true
        end
        local link
        link = RunService.Heartbeat:Connect(function()
            if not win.Parent or not probe.Parent then
                link:Disconnect()
                back:Destroy()
                front:Destroy()
                probe:Destroy()
                return
            end
            local k = probe.AbsoluteSize.X / 100
            if k <= 0 then return end
            local pos = (win.AbsolutePosition - probe.AbsolutePosition) / k
            local size = win.AbsoluteSize / k
            local on = shown(win) and size.X > 100
            for _, layer in ipairs({ back, front }) do
                layer.Visible = on
                layer.Position = UDim2.fromOffset(pos.X, pos.Y)
                layer.Size = UDim2.fromOffset(size.X, size.Y)
            end
        end)
        return back, front
    end

    -- làm các ô lớn trong menu trong hơn để thấy nền thiên hà
    local function glass(win)
        if not win or not win.Parent then return end
        if win:IsA("GuiObject") and (win.BackgroundTransparency or 0) < 0.9 then
            win.BackgroundTransparency = 1
        end
        for _, d in ipairs(win:GetDescendants()) do
            if d:IsA("GuiObject") and not glassed[d] then
                local s = d.AbsoluteSize
                if s.X >= 140 and s.Y >= 80 then
                    glassed[d] = true
                    if (d.BackgroundTransparency or 0) < DO_TRONG then
                        pcall(function() d.BackgroundTransparency = DO_TRONG end)
                    end
                end
            end
        end
    end

    -- ===== NÚT "A" (logo hub nổi ngoài cửa sổ) -> ẢNH AVATAR =====
    local function makeAvatarImage(holder)
        if holder:FindFirstChild("aThuanAvatar") then return end
        local img = Instance.new("ImageLabel")
        img.Name = "aThuanAvatar"
        img.BackgroundTransparency = 1
        img.Size = UDim2.fromScale(1, 1)
        img.Position = UDim2.fromScale(0, 0)
        img.ZIndex = (tonumber(holder.ZIndex) or 1) + 1
        img.Image = avatarAssetId
        img.ImageTransparency = 0
        img.ImageColor3 = Color3.new(1, 1, 1)
        pcall(function() img.ScaleType = Enum.ScaleType.Crop end)
        img.Parent = holder
        local corner = Instance.new("UICorner")
        corner.CornerRadius = UDim.new(1, 0)
        corner.Parent = img
    end

    local function applyToggleAvatar(gui, win)
        if not gui or not gui.Parent then return end
        pcall(function()
            for _, obj in ipairs(gui:GetDescendants()) do
                local insideWin = win and (obj == win or obj:IsDescendantOf(win))
                if not insideWin then
                    local sz = obj.AbsoluteSize
                    local small = sz.X >= 18 and sz.Y >= 18 and sz.X <= 150 and sz.Y <= 150
                    if small and (obj:IsA("TextLabel") or obj:IsA("TextButton")) then
                        local t = string.gsub(obj.Text or "", "^%s+", "")
                        t = string.gsub(t, "%s+$", "")
                        local lt = string.lower(t)
                        if t == "A" or t == "a" or lt == "athuan" or lt == "ajjans" then
                            if obj.Text ~= "" then obj.Text = "" end
                            makeAvatarImage(obj)
                        end
                    elseif small and (obj:IsA("ImageLabel") or obj:IsA("ImageButton")) then
                        local nm = string.lower(obj.Name or "")
                        local skip = string.find(nm, "lock", 1, true) or string.find(nm, "close", 1, true)
                            or string.find(nm, "minim", 1, true) or string.find(nm, "hide", 1, true)
                            or string.find(nm, "check", 1, true)
                        if not skip and tostring(obj.Image) ~= avatarAssetId
                            and tostring(obj.Image) ~= "" then
                            obj.Image = avatarAssetId
                            obj.ImageTransparency = 0
                            obj.ImageColor3 = Color3.new(1, 1, 1)
                            pcall(function() obj.ScaleType = Enum.ScaleType.Crop end)
                        end
                    end
                end
            end
        end)
    end

    -- ===== QUÉT NÚT LOGO "A" Ở MỌI ScreenGui (kể cả GUI tách riêng của hub) =====
    local function isHubOwn(gui)
        if not gui then return false end
        if hubGuis[gui] then return true end
        local nm = string.lower(gui.Name or "")
        return string.find(nm, "ajjans", 1, true) ~= nil or string.find(nm, "athuan", 1, true) ~= nil
            or string.find(nm, "hub", 1, true) ~= nil
    end

    local function avatarButtons(win)
        local seen = {}
        for gui in pairs(hubGuis) do seen[gui] = true end
        for _, root in ipairs(rootsList()) do
            pcall(function()
                for _, sg in ipairs(root:GetChildren()) do
                    if sg:IsA("ScreenGui") and not HUB_SKIP_NAMES[sg.Name] and sg.Name ~= "aThuanGate" then
                        seen[sg] = true
                    end
                end
            end)
        end
        for sg in pairs(seen) do
            local own = isHubOwn(sg)
            if sg.Parent then
                pcall(function()
                    for _, obj in ipairs(sg:GetDescendants()) do
                        if obj.Visible then
                            local insideWin = win and (obj == win or obj:IsDescendantOf(win))
                            if not insideWin then
                                local sz = obj.AbsoluteSize
                                local small = sz.X >= 16 and sz.Y >= 16 and sz.X <= 90 and sz.Y <= 90
                                local nm = string.lower(obj.Name or "")
                                local skip = string.find(nm, "lock", 1, true) or string.find(nm, "close", 1, true)
                                    or string.find(nm, "minim", 1, true) or string.find(nm, "hide", 1, true)
                                if small and not skip then
                                    if obj:IsA("TextLabel") or obj:IsA("TextButton") then
                                        local t = string.gsub(obj.Text or "", "^%s+", "")
                                        t = string.gsub(t, "%s+$", "")
                                        local lt = string.lower(t)
                                        if lt == "a" or lt == "athuan" or lt == "ajjans" then
                                            if obj.Text ~= "" then obj.Text = "" end
                                            makeAvatarImage(obj)
                                        end
                                    elseif own and (obj:IsA("ImageLabel") or obj:IsA("ImageButton")) and not skip then
                                        if string.find(nm, "logo", 1, true) or string.find(nm, "icon", 1, true)
                                            or string.find(nm, "avatar", 1, true) or string.find(nm, "toggle", 1, true) then
                                            if tostring(obj.Image) ~= avatarAssetId and tostring(obj.Image) ~= "" then
                                                obj.Image = avatarAssetId
                                                obj.ImageTransparency = 0
                                                obj.ImageColor3 = Color3.new(1, 1, 1)
                                                pcall(function() obj.ScaleType = Enum.ScaleType.Crop end)
                                            end
                                        end
                                    end
                                end
                            end
                        end
                    end
                end)
            end
        end
    end

    -- ===== VÒNG LẶP CHÍNH =====
    task.spawn(function()
        dbg("theme engine started")
        local window, windowGui
        local tick = 0
        local lastScan = 0
        local lastFind = 0
        local lastAvatar = 0
        local lastGlass = 0
        local lastPaint = 0
        local lastErr = nil
        local announced = false

        local clock = os.clock
        while true do
          local okLoop, errLoop = pcall(function()
            local now = clock()
            tick = tick + 1

            -- 1) quét ScreenGui mỗi 1s
            if tick == 1 or now >= lastScan then
                lastScan = now + 1
                for gui in pairs(hubGuis) do
                    if not gui.Parent then hubGuis[gui] = nil end
                end
                local guis = collectGuis()
                for gui in pairs(guis) do
                    if not checkedAt[gui] or now - checkedAt[gui] >= 5 then
                        checkedAt[gui] = now
                        local okHub = isHubGui(gui)
                        if okHub then
                            hubGuis[gui] = true
                            if not announced then
                                announced = true
                                dbg("hub GUI found: " .. tostring(gui.Name))
                            end
                        end
                    end
                end
            end

            -- 2) đổi màu đỏ -> tím cho toàn bộ hub GUI
            if tick <= 2 or now >= lastPaint then
                lastPaint = now + 0.25
                for gui in pairs(hubGuis) do
                    if gui.Parent then pcall(paintTree, gui) end
                end
            end

            -- 3) tìm khung menu (mỗi 0.5s nếu chưa có)
            if (not window or not window.Parent) and now >= lastFind then
                lastFind = now + 0.5
                local ok, err = pcall(function()
                    local w, g = findWindow(hubGuis)
                    if w then
                        window, windowGui = w, g
                        dbg("window found: " .. tostring(w.Name))
                    end
                end)
                if not ok then dbg("findWindow err: " .. tostring(err)) end
            end

            -- 4) trang trí + giữ nền trong suốt
            if window and window.Parent then
                local g = window:FindFirstAncestorOfClass("ScreenGui") or windowGui
                if g then
                    local hasLayer = false
                    for _, c in ipairs(g:GetChildren()) do
                        if c.Name == "aThuanGalaxy" then hasLayer = true break end
                    end
                    if not hasLayer then
                        local okd, errd = pcall(decorate, window, g)
                        if not okd then dbg("decorate err: " .. tostring(errd)) end
                    end
                    if now >= lastGlass then
                        lastGlass = now + 0.5
                        pcall(glass, window)
                    end
                    if now >= lastAvatar then
                        lastAvatar = now + 1
                        for gui in pairs(hubGuis) do
                            pcall(applyToggleAvatar, gui, window)
                        end
                        pcall(avatarButtons, window)
                    end
                end
            end

          end)
          if not okLoop then
              local msg = tostring(errLoop)
              if msg ~= lastErr then
                  lastErr = msg
                  dbg("loop err: " .. msg)
              end
          end
            task.wait(0.12)
        end
    end)
end
