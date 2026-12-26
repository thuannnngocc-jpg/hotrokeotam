-- ============================================================
--  aThuan BloxFruit - PATCH MODULE (dán vào cuối file script gốc)
--  1. Galaxy background + sao rơi lấp lánh
--  2. BỎ đổi icon client (chỉ giữ logo trong cửa sổ)
--  3. Key gate + web check key
-- ============================================================

local TweenSvc = game:GetService("TweenService")
local HttpSvc  = game:GetService("HttpService")

-- ---------- CẤU HÌNH ----------
local KEYS_URL     = "https://raw.githubusercontent.com/thuannnngocc-jpg/hotrokeotam/main/keys.json"
local CURRENT_KEY  = "Boiz-TW9Y3-TYU25-HNJSY"
local PAGE_URL     = "https://<user>.github.io/<repo>/"  -- trang check key

-- ================= 1. GALAXY + SAO RƠI =================
local bgTarget = {}  -- [gui] = frame nền (đã map từ script gốc)

local function startStars(layer)
	local rng = Random.new()
	for _, s in ipairs(layer:GetChildren()) do
		if s:IsA("Frame") then
			task.spawn(function()
				while s.Parent do
					local x = rng:NextNumber(0, 1)
					local dur = rng:NextNumber(4, 9)
					s.Position = UDim2.fromScale(x, -0.05)
					local tw1 = TweenSvc:Create(s,
						TweenInfo.new(dur, Enum.EasingStyle.Linear),
						{ Position = UDim2.fromScale(x + rng:NextNumber(-0.06, 0.06), 1.05) })
					local tw2 = TweenSvc:Create(s,
						TweenInfo.new(dur / 2, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true),
						{ BackgroundTransparency = rng:NextNumber(0.5, 0.9) })
					tw1:Play(); tw2:Play()
					tw1.Completed:Wait()
				end
			end)
		end
	end
end

local function applyGalaxy(root)
	pcall(function()
		local bg = bgTarget[root]
		if not bg or not bg.Parent then return end
		bg.Image = ""
		bg.BackgroundTransparency = 0
		bg.BackgroundColor3 = Color3.fromRGB(8, 6, 24)
		if not bg:FindFirstChild("aThuanGalaxy") then
			local g = Instance.new("UIGradient")
			g.Name = "aThuanGalaxy"
			g.Rotation = 115
			g.Color = ColorSequence.new({
				NumberSequenceKeypoint.new(0.00, Color3.fromRGB(10, 4, 28)),
				NumberSequenceKeypoint.new(0.45, Color3.fromRGB(30, 13, 70)),
				NumberSequenceKeypoint.new(0.75, Color3.fromRGB(56, 23, 112)),
				NumberSequenceKeypoint.new(1.00, Color3.fromRGB(12, 40, 90)),
			})
			g.Parent = bg
		end
		if not bg:FindFirstChild("aThuanStars") then
			local layer = Instance.new("Frame")
			layer.Name = "aThuanStars"
			layer.BackgroundTransparency = 1
			layer.Size = UDim2.fromScale(1, 1)
			layer.Parent = bg
			local rng = Random.new()
			for _ = 1, 45 do
				local s = Instance.new("Frame")
				local size = rng:NextNumber(1.5, 3.5)
				s.Size = UDim2.fromOffset(size, size)
				s.BackgroundColor3 = Color3.new(1, 1, 1)
				s.BackgroundTransparency = rng:NextNumber(0.1, 0.5)
				s.BorderSizePixel = 0
				s.ZIndex = 5
				local c = Instance.new("UICorner")
				c.CornerRadius = UDim.new(1, 0)
				c.Parent = s
				s.Parent = layer
			end
			startStars(layer)
		end
	end)
end

-- ================= 2. BỎ ĐỔI ICON CLIENT =================
-- GỢI Ý: trong sweep() của script gốc (dòng ~783 và ~795), thay
--   swapBackground(g, CONFIG.Background)
-- bằng:
--   applyGalaxy(g)
-- và XÓA / comment dòng gọi swapOuter:
--   if avatarAsset2 then swapLogos(g, avatarAsset2); swapOuter(g, avatarAsset2) end
-- thành:
--   if avatarAsset2 then swapLogos(g, avatarAsset2) end
-- (swapLogos giữ logo trong cửa sổ, swapOuter là nút nổi ngoài client - bỏ)

-- ================= 3. KEY GATE =================
local function fetchKeys()
	local ok, body = pcall(function() return game:HttpGet(KEYS_URL) end)
	if not ok or type(body) ~= "string" or body == "" then return nil end
	local ok2, list = pcall(function() return HttpSvc:JSONDecode(body) end)
	if ok2 and type(list) == "table" then return list end
	return nil
end

local function keyValid(k)
	if k == CURRENT_KEY then return true end
	local list = fetchKeys()
	if list then
		for _, v in ipairs(list) do
			if v == k then return true end
		end
	end
	return false
end

local function promptKey()
	local ok, entered = pcall(function()
		return game:GetService("Players").LocalPlayer and nil or nil
	end)
	-- Giao diện nhập key đơn giản (ScreenGui + TextBox)
	local pg = Instance.new("ScreenGui")
	pg.Name = "aThuanKeyGate"
	pg.ResetOnSpawn = false
	pg.IgnoreGuiInset = true
	pg.Parent = game:GetService("CoreGui")
	local box = Instance.new("Frame")
	box.Size = UDim2.fromOffset(420, 200)
	box.Position = UDim2.fromScale(0.5, 0.5)
	box.AnchorPoint = Vector2.new(0.5, 0.5)
	box.BackgroundColor3 = Color3.fromRGB(10, 4, 28)
	box.BorderSizePixel = 0
	box.Parent = pg
	local grad = Instance.new("UIGradient")
	grad.Rotation = 115
	grad.Color = ColorSequence.new({
		NumberSequenceKeypoint.new(0, Color3.fromRGB(10, 4, 28)),
		NumberSequenceKeypoint.new(0.5, Color3.fromRGB(30, 13, 70)),
		NumberSequenceKeypoint.new(1, Color3.fromRGB(12, 40, 90)),
	})
	grad.Parent = box
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 14)
	corner.Parent = box
	local title = Instance.new("TextLabel")
	title.Size = UDim2.new(1, -30, 0, 34)
	title.Position = UDim2.new(0, 15, 0, 12)
	title.BackgroundTransparency = 1
	title.Text = "⭐ aThuan BloxFruit - Nhập Key"
	title.TextColor3 = Color3.fromRGB(200, 180, 255)
	title.TextSize = 20
	title.Font = Enum.Font.GothamBold
	title.Parent = box
	local input = Instance.new("TextBox")
	input.Size = UDim2.new(1, -60, 0, 40)
	input.Position = UDim2.new(0, 30, 0, 60)
	input.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
	input.BackgroundTransparency = 0.35
	input.TextColor3 = Color3.new(1, 1, 1)
	input.PlaceholderText = "Boiz-XXXX-XXXX-XXXX"
	input.Text = ""
	input.ClearTextOnFocus = false
	input.TextSize = 15
	input.Font = Enum.Font.Gotham
	input.Parent = box
	local icorner = Instance.new("UICorner")
	icorner.CornerRadius = UDim.new(0, 10)
	icorner.Parent = input
	local btn = Instance.new("TextButton")
	btn.Size = UDim2.new(1, -60, 0, 40)
	btn.Position = UDim2.new(0, 30, 0, 120)
	btn.BackgroundColor3 = Color3.fromRGB(139, 92, 246)
	btn.TextColor3 = Color3.new(1, 1, 1)
	btn.Text = "Check Key"
	btn.TextSize = 16
	btn.Font = Enum.Font.GothamBold
	btn.Parent = box
	local bcorner = Instance.new("UICorner")
	bcorner.CornerRadius = UDim.new(0, 10)
	bcorner.Parent = btn
	local msg = Instance.new("TextLabel")
	msg.Size = UDim2.new(1, -30, 0, 20)
	msg.Position = UDim2.new(0, 15, 0, 165)
	msg.BackgroundTransparency = 1
	msg.TextColor3 = Color3.fromRGB(255, 120, 120)
	msg.TextSize = 13
	msg.Font = Enum.Font.Gotham
	msg.Parent = box
	local result = nil
	btn.MouseButton1Click:Connect(function()
		local k = input.Text:match("^%s*(.-)%s*$")
		if keyValid(k) then
			msg.TextColor3 = Color3.fromRGB(120, 255, 150)
			msg.Text = "✅ Key hợp lệ! Đang vào script..."
			result = k
			task.wait(0.8)
			pg:Destroy()
		else
			msg.Text = "❌ Key không hợp lệ! Lấy key mới tại: " .. PAGE_URL
		end
	end)
	while not result do task.wait(0.1) end
	return result
end

-- ================= ENTRY =================
local function initKeyGate()
	local saved = (getgenv and getgenv().aThuanKey) or nil
	if saved and keyValid(saved) then return saved end
	local k = promptKey()
	if getgenv then getgenv().aThuanKey = k end
	return k
end

-- CÁCH DÙNG: gọi initKeyGate() ở đầu script chính, ví dụ:
--   local key = initKeyGate()
--   if not key then return end
--   -- ... tiếp tục load script gốc
