--[[====================================================================
  aThuan BloxFruit  —  Purple Galaxy Skin
  Bọc quanh script gốc (yinhub-keyless) : đổi tên -> aThuan BloxFruit,
  đổi avatar, sơn lại toàn bộ giao diện theo tông tím galaxy.
  Dùng:  loadstring(game:HttpGet("<link file này>"))()
====================================================================]]

local CONFIG = {
	Name        = "aThuan BloxFruit",
	Key         = "Boiz-TW9Y3-TYU25-HNJSY",          -- key của script
	Source      = "https://raw.githubusercontent.com/Lboydz/script/refs/heads/main/yinhub-keyless.lua",
	Avatar      = "rbxthumb://type=Asset&id=94936326411749&w=420&h=420",  -- avatar của aThuan (94936326411749)
	Background  = "rbxassetid://127124359042208",        -- ảnh nền cửa sổ hub (thay ảnh người đánh đàn), tỉ lệ 1600:800
	BrandWords  = { "yin", "yinhub", "yin hub", "yinhub.com" },
	AvatarFile  = "aThuan_BloxFruit_avatar.jpg",
	Link        = "https://fnote.net/notes/Anr60P",   -- link mới (thay cho link cũ)
	OldLink     = "link4m.net/9010e5",                 -- link cũ nằm trong script gốc
}

local P = {
	bgDark  = Color3.fromRGB(10, 4, 28),
	bgMid   = Color3.fromRGB(30, 13, 70),
	bgHi    = Color3.fromRGB(56, 23, 112),
	violet  = Color3.fromRGB(139, 92, 246),
	violet2 = Color3.fromRGB(168, 85, 247),
	cyan    = Color3.fromRGB(34, 211, 238),
	text    = Color3.fromRGB(240, 230, 255),
	textDim = Color3.fromRGB(186, 164, 226),
}

--==================== thay link cũ -> link mới ====================
local NEW_LINK = CONFIG.Link
local NEW_HOST = CONFIG.Link:gsub("^https?://", "")
local OLD_PAT  = CONFIG.OldLink:gsub("%p", "%%%0")

local function fixLink(s)
	if type(s) ~= "string" or s == "" then return s end
	if not s:find(CONFIG.OldLink, 1, true) then return s end
	local out = s:gsub("https?://" .. OLD_PAT, NEW_LINK)
	out = out:gsub(OLD_PAT, NEW_HOST)
	return out
end

local brandMatch -- forward (định nghĩa ở dưới)

local function fixTextObject(o)
	local ok, t = pcall(function() return o.Text end)
	if not (ok and type(t) == "string" and t ~= "") then return end
	local changed = false
	if brandMatch and brandMatch(t) then
		t = CONFIG.Name
		changed = true
	end
	if t:find(CONFIG.OldLink, 1, true) then
		t = fixLink(t)
		changed = true
	end
	if changed then pcall(function() o.Text = t end) end
end

--==================== utils màu ====================
local function rgb2hsv(c)
	local r, g, b = c.R, c.G, c.B
	local mx, mn = math.max(r, g, b), math.min(r, g, b)
	local d = mx - mn
	local h = 0
	if d > 0 then
		if mx == r then h = ((g - b) / d) % 6
		elseif mx == g then h = (b - r) / d + 2
		else h = (r - g) / d + 4 end
		h = h * 60
	end
	local s = (mx == 0) and 0 or d / mx
	return h, s, mx
end

local function hsv2rgb(h, s, v)
	h = (h % 360) / 60
	local i = math.floor(h)
	local f = h - i
	local p = v * (1 - s)
	local q = v * (1 - s * f)
	local t = v * (1 - s * (1 - f))
	if i == 0 then return Color3.new(v, t, p)
	elseif i == 1 then return Color3.new(q, v, p)
	elseif i == 2 then return Color3.new(p, v, t)
	elseif i == 3 then return Color3.new(p, q, v)
	elseif i == 4 then return Color3.new(t, p, v)
	else return Color3.new(v, p, q) end
end

local function lerp(a, b, k)
	return Color3.new(a.R + (b.R - a.R) * k, a.G + (b.G - a.G) * k, a.B + (b.B - a.B) * k)
end

local function lum(c)
	return 0.299 * c.R + 0.587 * c.G + 0.114 * c.B
end

local function isOurColor(c)
	for _, p in ipairs({ P.bgDark, P.bgMid, P.bgHi, P.violet, P.violet2, P.cyan, P.text, P.textDim }) do
		if math.abs(c.R - p.R) < 0.01 and math.abs(c.G - p.G) < 0.01 and math.abs(c.B - p.B) < 0.01 then
			return true
		end
	end
	return false
end

-- nền: đậm -> tím đậm | giữa -> tím | sáng -> tím-neon / cyan
local function tintBg(c)
	local l = lum(c)
	local h, s = rgb2hsv(c)
	if s > 0.45 and l > 0.35 then
		-- màu nhấn (nút bật / trạng thái) -> xanh cyan hoặc tím neon
		if h >= 70 and h <= 190 then return P.cyan end
		return P.violet
	end
	if l < 0.12 then return P.bgDark end
	if l < 0.3 then return P.bgMid end
	if l < 0.55 then return P.bgHi end
	return P.violet
end

local function tintText(c)
	local l = lum(c)
	local h, s = rgb2hsv(c)
	if s > 0.5 and l > 0.35 and (h >= 70 and h <= 190) then return P.cyan end
	if s > 0.5 and l > 0.35 then return P.violet2 end
	if l < 0.45 then return P.textDim end
	return P.text
end

--==================== avatar nhúng (base64) ====================
local AVATAR_B64 = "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"

local function b64decode(data)
	local b = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
	local out = {}
	local s = data:gsub("[^%w%+/=]", "")
	for i = 1, #s, 4 do
		local c1, c2, c3, c4 = s:sub(i, i), s:sub(i + 1, i + 1), s:sub(i + 2, i + 2), s:sub(i + 3, i + 3)
		local n1 = (b:find(c1, 1, true) or 1) - 1
		local n2 = (b:find(c2, 1, true) or 1) - 1
		local n3 = (b:find(c3, 1, true) or 1) - 1
		local n4 = (b:find(c4, 1, true) or 1) - 1
		local n = n1 * 262144 + n2 * 4096 + n3 * 64 + n4
		out[#out + 1] = string.char(math.floor(n / 65536) % 256)
		if c3 ~= "=" and c3 ~= "" then out[#out + 1] = string.char(math.floor(n / 256) % 256) end
		if c4 ~= "=" and c4 ~= "" then out[#out + 1] = string.char(n % 256) end
	end
	return table.concat(out)
end

local avatarAsset = nil
local function resolveAvatar()
	if CONFIG.Avatar ~= "" then return CONFIG.Avatar end
	if avatarAsset then return avatarAsset end
	pcall(function()
		local fname = CONFIG.AvatarFile
		if type(writefile) == "function" then
			local exists = false
			if type(isfile) == "function" then
				pcall(function() exists = isfile(fname) end)
			end
			if not exists then
				pcall(function() writefile(fname, b64decode(AVATAR_B64)) end)
			end
		end
		if type(getcustomasset) == "function" then
			local ok, a = pcall(getcustomasset, fname)
			if ok and type(a) == "string" and a ~= "" then avatarAsset = a return end
			ok, a = pcall(getcustomasset, "workspace/" .. fname)
			if ok and type(a) == "string" and a ~= "" then avatarAsset = a return end
		end
	end)
	if not avatarAsset then
		warn("[aThuan BloxFruit] khong doc duoc file avatar - dat CONFIG.Avatar = 'rbxassetid://...'")
	end
	return avatarAsset
end

--==================== skin từng object ====================
local skinned = setmetatable({}, { __mode = "k" })
local galaxyOwned = setmetatable({}, { __mode = "k" }) -- object của lớp galaxy tự vẽ: không skin, không làm mờ

local function brandMatch(s)
	if type(s) ~= "string" or s == "" then return false end
	local l = s:lower()
	for _, w in ipairs(CONFIG.BrandWords) do
		if l:find(w, 1, true) then return true end
	end
	return false
end

local function addGradient(o, dark)
	if o:FindFirstChild("aThuanGrad") then return end
	local g = Instance.new("UIGradient")
	g.Name = "aThuanGrad"
	g.Rotation = 45
	if dark then
		g.Color = ColorSequence.new(P.bgDark, P.bgMid)
	else
		g.Color = ColorSequence.new(P.violet, P.cyan)
	end
	g.Parent = o
end

local function themeObject(o)
	if skinned[o] or galaxyOwned[o] then return end
	skinned[o] = true

	if o:IsA("Frame") or o:IsA("ScrollingFrame") or o:IsA("CanvasGroup") then
		if o.BackgroundTransparency < 1 then
			local c = o.BackgroundColor3
			local l = lum(c)
			local dark = l < 0.4
			o.BackgroundColor3 = Color3.new(1, 1, 1)
			if dark then addGradient(o, true) else addGradient(o, false) end
			pcall(function()
				o:GetPropertyChangedSignal("BackgroundColor3"):Connect(function()
					local nc = o.BackgroundColor3
					if math.abs(nc.R - 1) > 0.01 or math.abs(nc.G - 1) > 0.01 or math.abs(nc.B - 1) > 0.01 then
						o.BackgroundColor3 = Color3.new(1, 1, 1)
					end
				end)
			end)
		end
		if o.BorderSizePixel > 0 then o.BorderColor3 = P.violet2 end
		pcall(function()
			local st = o:FindFirstChildOfClass("UIStroke")
			if st then st.Color = P.violet2; st.Transparency = math.min(st.Transparency, 0.35) end
		end)

	elseif o:IsA("TextLabel") or o:IsA("TextButton") or o:IsA("TextBox") then
		fixTextObject(o)
		local tc = o.TextColor3
		if not isOurColor(tc) then o.TextColor3 = tintText(tc) end
		if o.TextStrokeTransparency < 1 then o.TextStrokeColor3 = P.violet2 end

	elseif o:IsA("ImageLabel") or o:IsA("ImageButton") then
		local c = o.ImageColor3
		if not isOurColor(c) then
			local l = lum(c)
			if l < 0.75 then o.ImageColor3 = lerp(P.violet2, P.text, l) end
		end
	end
end

local function themeTree(root)
	if not root then return end
	pcall(themeObject, root)
	local ok, desc = pcall(function() return root:GetDescendants() end)
	if ok and desc then
		for _, o in ipairs(desc) do
			if o:IsA("GuiObject") then pcall(themeObject, o) end
		end
	end
end

--==================== thay avatar ====================
-- Chọn đúng 1 ảnh vuông ở góc trên của cửa sổ hub làm avatar,
-- giữ nguyên nó kể cả khi script gốc set lại ảnh.
local avatarTarget = setmetatable({}, { __mode = "k" })
local dbgOnce = {}

local function viewportArea()
	local ok, vs = pcall(function() return workspace.CurrentCamera.ViewportSize end)
	if ok and vs then return vs.X * vs.Y end
	return 0
end

local function windowAnchorOf(o, vpArea)
	local anchor = nil
	local p = o
	local guard = 0
	while p and guard < 30 do
		local ok, isGui = pcall(function() return p:IsA("GuiObject") end)
		if not ok or not isGui then break end
		local ok2, sz = pcall(function() return p.AbsoluteSize end)
		if ok2 and sz then
			local a = sz.X * sz.Y
			if vpArea > 0 and a > 0 and a <= vpArea * 0.72 then anchor = p end
		end
		p = p.Parent
		guard = guard + 1
	end
	return anchor or o
end

local function avatarScore(o, vpArea)
	local name = string.lower(tostring(o.Name))
	local hinted = (name:find("avatar") or name:find("logo") or name:find("profile")
		or name:find("brand") or name:find("hub")) ~= nil
	if o:IsA("ImageButton") and not hinted then return nil end
	if name:find("close") or name:find("exit") or name:find("minimiz") or name:find("setting") then return nil end

	local ok1, sz = pcall(function() return o.AbsoluteSize end)
	local ok2, pos = pcall(function() return o.AbsolutePosition end)
	if not (ok1 and ok2 and sz and pos) then return nil end
	if sz.X < 24 or sz.X > 220 then return nil end
	local ratio = sz.X / math.max(1, sz.Y)
	if ratio < 0.7 or ratio > 1.42 then return nil end

	local anchor = windowAnchorOf(o, vpArea)
	local ok3, apos = pcall(function() return anchor.AbsolutePosition end)
	local relX, relY = pos.X, pos.Y
	if ok3 and apos then
		relX = pos.X - apos.X
		relY = pos.Y - apos.Y
	end
	if relY < -12 or relY > 170 then return nil end
	if relX < -12 then return nil end

	local score = 40 + math.min(sz.X, 140) - relY * 0.35 - relX * 0.02
	if hinted then score = score + 400 end
	return score
end

--==================== tự dò URL ảnh load được ====================
-- Ảnh mới up thường là Decal & để private -> ImageLabel không load được trong game
-- => thử lần lượt: rbxassetid:// -> rbxthumb:// (thumbnail công khai) -> link asset
local assetCache = {}
local function assetCandidates(asset)
	local s = tostring(asset or "")
	local id = s:match("^%s*(%d+)%s*$") or s:match("rbxassetid://(%d+)") or s:match("[?&]id=(%d+)")
	if not id then return { s } end
	return {
		"rbxassetid://" .. id,
		"rbxthumb://type=Asset&id=" .. id .. "&w=420&h=420",
		"https://www.roblox.com/asset/?id=" .. id,
	}
end

local function pickAsset(asset)
	if not asset or asset == "" then return asset end
	if tostring(asset):find("^rbxthumb://") or tostring(asset):find("^https?://") then return asset end
	local hit = assetCache[asset]
	if hit then return hit end
	local list = assetCandidates(asset)
	local chosen = list[1]
	if #list > 1 then
		local parent = nil
		pcall(function()
			parent = (type(gethui) == "function" and gethui()) or game:GetService("CoreGui")
		end)
		if parent then
			local pg = Instance.new("ScreenGui")
			pg.Name = "aThuanProbe"
			pg.IgnoreGuiInset = true
			local okP = pcall(function() pg.Parent = parent end)
			local im = Instance.new("ImageLabel")
			im.Size = UDim2.fromOffset(2, 2)
			im.BackgroundTransparency = 1
			im.ImageTransparency = 1
			im.Parent = pg
			for _, url in ipairs(list) do
				im.Image = url
				local status = nil
				pcall(function()
					game:GetService("ContentProvider"):PreloadAsync({ im }, function(_, st)
						status = st
					end)
				end)
				warn("[aThuan] probe " .. url .. " -> " .. tostring(status))
				if status == Enum.AssetFetchStatus.Success then
					chosen = url
					break
				end
			end
			pcall(function() pg:Destroy() end)
		end
	end
	assetCache[asset] = chosen
	warn("[aThuan] dung anh: " .. tostring(chosen) .. " (tu " .. tostring(asset) .. ")")
	return chosen
end

local function applyAvatar(o, asset)
	asset = pickAsset(asset)
	pcall(function()
		o.Image = asset
		o.ImageColor3 = Color3.new(1, 1, 1)
		o.ImageTransparency = 0
	end)
	pcall(function()
		local cp = game:GetService("ContentProvider")
		task.spawn(function()
			cp:PreloadAsync({ o }, function(a, b)
				warn("[aThuan] avatar fetch: " .. tostring(a) .. " | " .. tostring(b))
			end)
		end)
	end)
end

local function swapAvatar(root, asset)
	if not asset then return end
	local resolved = pickAsset(asset)
	pcall(function()
		local cur = avatarTarget[root]
		if cur and cur.Parent then
			if cur.Image ~= resolved then applyAvatar(cur, resolved) end
			return
		end
		local best, bestScore = nil, -1e9
		local vpArea = viewportArea()
		for _, o in ipairs(root:GetDescendants()) do
			if o:IsA("ImageLabel") or o:IsA("ImageButton") then
				local sc = avatarScore(o, vpArea)
				if sc and sc > bestScore then best, bestScore = o, sc end
			end
		end
		if not best and not avatarTarget[root] then
			if not dbgOnce.avatarNone then
				dbgOnce.avatarNone = true
				warn("[aThuan] avatar: khong tim thay ImageLabel phu hop trong " .. root:GetFullName())
			end
		end
		if best then
			avatarTarget[root] = best
			warn("[aThuan] avatar -> " .. best:GetFullName()
				.. " size=" .. math.floor(best.AbsoluteSize.X) .. "x" .. math.floor(best.AbsoluteSize.Y))
			applyAvatar(best, resolved)
			-- script gốc đổi lại ảnh -> trả về avatar của mình
			pcall(function()
				best:GetPropertyChangedSignal("Image"):Connect(function()
					if best.Image ~= resolved then applyAvatar(best, resolved) end
				end)
			end)
		end
	end)
end

--==================== thay ảnh nền cửa sổ hub ====================
-- Ảnh nền cũ (người đánh đàn) nằm trong cửa sổ hub, tỉ lệ ngang ~2:1.
-- Tìm ImageLabel/ImageButton lớn nhất có tỉ lệ ~2:1 nằm trong cửa sổ rồi đè ảnh mới lên.
local bgTarget = setmetatable({}, { __mode = "k" })

local function bgScore(o, vpArea)
	if not (o:IsA("ImageLabel") or o:IsA("ImageButton")) then return nil end
	local ok1, sz = pcall(function() return o.AbsoluteSize end)
	local ok2, pos = pcall(function() return o.AbsolutePosition end)
	if not (ok1 and ok2 and sz and pos) then return nil end
	if sz.X < 180 or sz.Y < 90 then return nil end
	local ratio = sz.X / math.max(1, sz.Y)
	if ratio < 1.45 or ratio > 2.7 then return nil end
	local anchor = windowAnchorOf(o, vpArea)
	local ok3, asz = pcall(function() return anchor.AbsoluteSize end)
	if not (ok3 and asz and asz.X > 0 and asz.Y > 0) then return nil end
	local cover
	if anchor == o then
		-- ảnh này chính là cửa sổ (ImageLabel làm nền cửa sổ luôn)
		if vpArea <= 0 then return nil end
		local frac = (sz.X * sz.Y) / vpArea
		if frac < 0.08 or frac > 0.8 then return nil end
		cover = 1
	else
		cover = (sz.X * sz.Y) / (asz.X * asz.Y)
		if cover < 0.3 then return nil end
	end
	local ok4, szA = pcall(function() return anchor.AbsoluteSize end)
	if not ok4 or not szA then return nil end
	-- ảnh nền phải nằm gọn trong cửa sổ (không phải ảnh trang trí ngoài)
	local ok5, apos = pcall(function() return anchor.AbsolutePosition end)
	if ok5 and apos then
		if pos.X < apos.X - 8 or pos.Y < apos.Y - 8 then return nil end
		if pos.X + sz.X > apos.X + szA.X + 8 then return nil end
		if pos.Y + sz.Y > apos.Y + szA.Y + 8 then return nil end
	end
	return cover * 1000 + sz.X * sz.Y * 0.0001
end

--==================== nền galaxy tự vẽ: vũ trụ tím than + tinh vân mờ + sao lấp lánh + sao băng ====================
-- Nền mới: nền trời tối đồng đều (không xoay cầu vồng), tinh vân tím/lam mờ trôi nhẹ ở rìa,
-- 3 lớp sao: sao xa li ti, sao vừa tròn, sao lớn loé 4 cánh; thỉnh thoảng có sao băng lướt qua.
local galaxyTarget = setmetatable({}, { __mode = "k" }) -- [ScreenGui] = holder
local galaxyLayers = {}
local gRand = Random.new(20261226)
local STAR_COLORS = {
	Color3.fromRGB(255, 255, 255),
	Color3.fromRGB(228, 218, 255),
	Color3.fromRGB(170, 226, 255),
	Color3.fromRGB(255, 196, 244),
}

local function markGalaxy(o)
	galaxyOwned[o] = true
	return o
end

local function newNebula(holder, color, sx, sy, px, py, trans)
	local cl = Instance.new("Frame")
	cl.Name = "aThuanNebula"
	cl.AnchorPoint = Vector2.new(0.5, 0.5)
	cl.Size = UDim2.fromScale(sx, sy)
	cl.Position = UDim2.fromScale(px, py)
	cl.BackgroundColor3 = color
	cl.BackgroundTransparency = trans
	cl.BorderSizePixel = 0
	cl.ZIndex = holder.ZIndex
	cl.Parent = holder
	local cr = Instance.new("UICorner")
	cr.CornerRadius = UDim.new(0.5, 0)
	cr.Parent = cl
	local cg = Instance.new("UIGradient")
	cg.Rotation = gRand:NextNumber(0, 360)
	cg.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0.00, 0.00),
		NumberSequenceKeypoint.new(0.45, 0.35),
		NumberSequenceKeypoint.new(1.00, 1.00),
	})
	cg.Parent = cl
	markGalaxy(cl); markGalaxy(cr); markGalaxy(cg)
	return cl
end

local function newStarDot(holder, size, color, trans, corner)
	local st = Instance.new("Frame")
	st.Name = "aThuanStar"
	st.BorderSizePixel = 0
	st.BackgroundColor3 = color
	st.Size = UDim2.fromOffset(size, size)
	st.AnchorPoint = Vector2.new(0.5, 0.5)
	st.BackgroundTransparency = trans
	st.ZIndex = holder.ZIndex
	st.Parent = holder
	markGalaxy(st)
	if corner then
		local c = Instance.new("UICorner")
		c.CornerRadius = UDim.new(0.5, 0)
		c.Parent = st
		markGalaxy(c)
	end
	return st
end

local function newSparkle(holder, size, color)
	-- 4 cánh loé: 1 sợi dọc + 1 sợi ngang mờ dần ở 2 đầu + 1 chấm sáng ở giữa
	local wrap = Instance.new("Frame")
	wrap.Name = "aThuanSparkle"
	wrap.BackgroundTransparency = 1
	wrap.BorderSizePixel = 0
	wrap.AnchorPoint = Vector2.new(0.5, 0.5)
	wrap.Size = UDim2.fromOffset(size, size)
	wrap.ZIndex = holder.ZIndex
	wrap.Parent = holder
	markGalaxy(wrap)
	local bars = {}
	for i = 1, 2 do
		local b = Instance.new("Frame")
		b.Name = "bar"
		b.BorderSizePixel = 0
		b.BackgroundColor3 = color
		b.AnchorPoint = Vector2.new(0.5, 0.5)
		b.Position = UDim2.fromScale(0.5, 0.5)
		if i == 1 then
			b.Size = UDim2.fromScale(0.16, 1)
		else
			b.Size = UDim2.fromScale(1, 0.16)
		end
		b.BackgroundTransparency = 0.4
		b.ZIndex = holder.ZIndex
		b.Parent = wrap
		local g = Instance.new("UIGradient")
		g.Rotation = (i == 1) and 90 or 0
		g.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0.00, 1.00),
			NumberSequenceKeypoint.new(0.35, 0.35),
			NumberSequenceKeypoint.new(0.50, 0.00),
			NumberSequenceKeypoint.new(0.65, 0.35),
			NumberSequenceKeypoint.new(1.00, 1.00),
		})
		g.Parent = b
		markGalaxy(b); markGalaxy(g)
		bars[i] = b
	end
	local dot = Instance.new("Frame")
	dot.Name = "dot"
	dot.BorderSizePixel = 0
	dot.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	dot.AnchorPoint = Vector2.new(0.5, 0.5)
	dot.Position = UDim2.fromScale(0.5, 0.5)
	dot.Size = UDim2.fromScale(0.22, 0.22)
	dot.ZIndex = holder.ZIndex
	dot.Parent = wrap
	local dc = Instance.new("UICorner")
	dc.CornerRadius = UDim.new(0.5, 0)
	dc.Parent = dot
	markGalaxy(dot); markGalaxy(dc)
	return wrap, bars, dot
end

local function buildGalaxyLayer(bg, root)
	local holder = Instance.new("Frame")
	holder.Name = "aThuanGalaxy"
	holder.Size = UDim2.fromScale(1, 1)
	holder.Position = UDim2.fromScale(0, 0)
	holder.BackgroundColor3 = Color3.fromRGB(5, 3, 18)
	holder.BackgroundTransparency = 0
	holder.BorderSizePixel = 0
	holder.ClipsDescendants = true
	holder.Active = false
	holder.ZIndex = bg.ZIndex
	markGalaxy(holder)

	-- nền tối chuyển sắc nhẹ theo chiều dọc (tím than -> xanh mực -> tím than), đứng yên
	local grad = Instance.new("UIGradient")
	grad.Name = "aThuanGalaxyGrad"
	grad.Rotation = 90
	grad.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0.00, Color3.fromRGB(6, 4, 22)),
		ColorSequenceKeypoint.new(0.30, Color3.fromRGB(20, 10, 52)),
		ColorSequenceKeypoint.new(0.55, Color3.fromRGB(12, 20, 62)),
		ColorSequenceKeypoint.new(0.80, Color3.fromRGB(28, 10, 66)),
		ColorSequenceKeypoint.new(1.00, Color3.fromRGB(6, 3, 20)),
	})
	grad.Parent = holder
	markGalaxy(grad)

	-- tinh vân: 4 mảng màu rất mờ, nằm lệch ra rìa cho đỡ rối chữ
	local clouds = {
		newNebula(holder, Color3.fromRGB(139, 92, 246), 0.75, 0.62, 0.16, 0.22, 0.93),
		newNebula(holder, Color3.fromRGB(34, 211, 238), 0.62, 0.50, 0.86, 0.70, 0.95),
		newNebula(holder, Color3.fromRGB(217, 70, 239), 0.50, 0.44, 0.72, 0.16, 0.955),
		newNebula(holder, Color3.fromRGB(99, 102, 241), 0.58, 0.46, 0.22, 0.84, 0.955),
	}

	local stars = {}
	-- lớp sao xa: 60 ngôi nhỏ li ti
	for i = 1, 60 do
		local px = gRand:NextNumber(1, 2)
		local st = newStarDot(holder, px, STAR_COLORS[gRand:NextInteger(1, #STAR_COLORS)],
			gRand:NextNumber(0.15, 0.5), false)
		stars[i] = {
			f = st,
			kind = 0,
			x = gRand:NextNumber(0, 1),
			y = gRand:NextNumber(0, 1),
			v = gRand:NextNumber(0.006, 0.022),
			ph = gRand:NextNumber(0, math.pi * 2),
			tw = gRand:NextNumber(0.6, 1.8),
			a = gRand:NextNumber(0.5, 1),
		}
	end
	-- lớp sao vừa: 38 sao tròn nhỏ có quầng sáng
	for i = 1, 38 do
		local px = gRand:NextNumber(2.2, 4)
		local st = newStarDot(holder, px, STAR_COLORS[gRand:NextInteger(1, #STAR_COLORS)],
			gRand:NextNumber(0.1, 0.35), true)
		stars[#stars + 1] = {
			f = st,
			kind = 0,
			x = gRand:NextNumber(0, 1),
			y = gRand:NextNumber(0, 1),
			v = gRand:NextNumber(0.01, 0.03),
			ph = gRand:NextNumber(0, math.pi * 2),
			tw = gRand:NextNumber(1.1, 2.6),
			a = gRand:NextNumber(0.65, 1),
		}
	end
	-- lớp sao bự: 7 ngôi loé 4 cánh, nhấp nháy mạnh
	for i = 1, 7 do
		local size = gRand:NextNumber(22, 40)
		local wrap, bars, dot = newSparkle(holder, size, STAR_COLORS[gRand:NextInteger(1, #STAR_COLORS)])
		stars[#stars + 1] = {
			f = wrap,
			kind = 1,
			bars = bars,
			dot = dot,
			base = size,
			x = gRand:NextNumber(0.06, 0.94),
			y = gRand:NextNumber(0.06, 0.94),
			v = gRand:NextNumber(0.004, 0.012),
			ph = gRand:NextNumber(0, math.pi * 2),
			tw = gRand:NextNumber(0.9, 1.9),
			a = 1,
		}
	end

	holder.Parent = bg
	warn("[aThuan] galaxy v2 -> " .. bg:GetFullName() .. " stars=" .. #stars)
	galaxyLayers[#galaxyLayers + 1] = {
		root = root,
		holder = holder,
		grad = grad,
		clouds = clouds,
		stars = stars,
		meteors = {},
		nextMeteor = gRand:NextNumber(1.5, 4),
	}
	return holder
end

local function spawnMeteor(L)
	local holder = L.holder
	local ok, hs = pcall(function() return holder.AbsoluteSize end)
	local w = (ok and hs and hs.X > 60) and hs.X or 520
	local h = (ok and hs and hs.Y > 60) and hs.Y or 300

	local len = gRand:NextNumber(110, 210)
	local slope = gRand:NextNumber(0.28, 0.52)
	local dx, dy = 0.62, 0.62 * slope * (w / h)
	local x0 = gRand:NextNumber(-0.25, 0.45)
	local y0 = gRand:NextNumber(-0.20, 0.35)
	local dur = gRand:NextNumber(0.85, 1.5)

	local f = Instance.new("Frame")
	f.Name = "aThuanMeteor"
	f.BorderSizePixel = 0
	f.BackgroundColor3 = Color3.fromRGB(232, 240, 255)
	f.BackgroundTransparency = 0.05
	f.AnchorPoint = Vector2.new(1, 0.5)
	f.Size = UDim2.fromOffset(len, gRand:NextNumber(1.6, 2.6))
	f.Position = UDim2.fromScale(x0, y0)
	f.Rotation = math.deg(math.atan2(dy * h, dx * w))
	f.ZIndex = holder.ZIndex
	f.Parent = holder
	local g = Instance.new("UIGradient")
	g.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0.00, 1.00),
		NumberSequenceKeypoint.new(0.55, 0.55),
		NumberSequenceKeypoint.new(1.00, 0.00),
	})
	g.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0.00, Color3.fromRGB(139, 92, 246)),
		ColorSequenceKeypoint.new(0.65, Color3.fromRGB(160, 226, 255)),
		ColorSequenceKeypoint.new(1.00, Color3.fromRGB(255, 255, 255)),
	})
	g.Parent = f
	markGalaxy(f); markGalaxy(g)
	L.meteors[#L.meteors + 1] = { f = f, t = 0, dur = dur, x0 = x0, y0 = y0, dx = dx, dy = dy }
end

local function findBackground(root)
	local cur = bgTarget[root]
	if cur and cur.Parent then return cur end
	local best, bestScore = nil, -1e9
	local vpArea = viewportArea()
	local av = avatarTarget[root]
	for _, o in ipairs(root:GetDescendants()) do
		if o ~= av and not galaxyOwned[o] and not bgTarget[root] then
			local sc = bgScore(o, vpArea)
			if sc and sc > bestScore then best, bestScore = o, sc end
		end
	end
	if not best then
		if not dbgOnce.bgNone then
			dbgOnce.bgNone = true
			warn("[aThuan] bg: khong tim thay ImageLabel nen ~2:1 trong " .. root:GetFullName())
		end
		return nil
	end
	bgTarget[root] = best
	warn("[aThuan] bg -> " .. best:GetFullName()
		.. " size=" .. math.floor(best.AbsoluteSize.X) .. "x" .. math.floor(best.AbsoluteSize.Y))
	return best
end

local function applyGalaxy(root)
	local cur = galaxyTarget[root]
	if cur and cur.Parent then return cur end
	if cur then galaxyTarget[root] = nil end
	local bg = findBackground(root)
	if not bg or not bg.Parent then return nil end
	-- ẩn ảnh nền cũ đi (chỉ còn lớp galaxy)
	pcall(function()
		if bg.Image ~= "" then bg.Image = "" end
		if bg.ImageTransparency ~= 1 then bg.ImageTransparency = 1 end
	end)
	local holder = buildGalaxyLayer(bg, root)
	galaxyTarget[root] = holder
	-- script gốc có set lại ảnh nền -> ẩn lại ngay
	pcall(function()
		bg:GetPropertyChangedSignal("Image"):Connect(function()
			if bg.Image ~= "" then
				bg.Image = ""
				bg.ImageTransparency = 1
			end
		end)
	end)
	return holder
end

local function startGalaxyAnim()
	local RunService = game:GetService("RunService")
	local t, acc = 0, 0
	RunService.RenderStepped:Connect(function(dt)
		acc = acc + dt
		if acc < 0.04 then return end -- ~25 fps: đủ mượt mà nhẹ máy
		local step = acc
		acc = 0
		t = t + step
		for li = #galaxyLayers, 1, -1 do
			local L = galaxyLayers[li]
			if not L.holder.Parent then
				table.remove(galaxyLayers, li)
				if galaxyTarget[L.root] == L.holder then galaxyTarget[L.root] = nil end
			else
				-- tinh vân trôi rất chậm
				L.clouds[1].Position = UDim2.fromScale(0.16 + math.sin(t * 0.07) * 0.035, 0.22 + math.cos(t * 0.06) * 0.03)
				L.clouds[2].Position = UDim2.fromScale(0.86 + math.cos(t * 0.05) * 0.035, 0.70 + math.sin(t * 0.08) * 0.03)
				L.clouds[3].Position = UDim2.fromScale(0.72 + math.sin(t * 0.045 + 1.7) * 0.03, 0.16 + math.cos(t * 0.07 + 0.6) * 0.025)
				L.clouds[4].Position = UDim2.fromScale(0.22 + math.cos(t * 0.04 + 0.9) * 0.03, 0.84 + math.sin(t * 0.055 + 2.1) * 0.025)

				local stars = L.stars
				for i = 1, #stars do
					local st = stars[i]
					st.y = st.y + st.v * step
					if st.y > 1.04 then
						st.y = -0.04
						st.x = gRand:NextNumber(0, 1)
					end
					local k = 0.5 + 0.5 * math.sin(st.ph + t * st.tw) -- 0..1: nhấp nháy
					if st.kind == 1 then
						local sc = 0.55 + 0.75 * k
						st.f.Position = UDim2.fromScale(st.x, st.y)
						st.f.Size = UDim2.fromOffset(st.base * sc, st.base * sc)
						local tr = 1 - (0.15 + 0.85 * k)
						st.bars[1].BackgroundTransparency = tr
						st.bars[2].BackgroundTransparency = tr
						st.dot.BackgroundTransparency = math.max(0, tr - 0.25)
					else
						st.f.Position = UDim2.fromScale(st.x, st.y)
						st.f.BackgroundTransparency = 1 - st.a * (0.12 + 0.88 * k)
					end
				end

				-- sao băng: thỉnh thoảng bắn 1 vệt
				L.nextMeteor = L.nextMeteor - step
				if L.nextMeteor <= 0 then
					L.nextMeteor = gRand:NextNumber(2.2, 5.5)
					if #L.meteors < 3 then
						pcall(spawnMeteor, L)
					end
				end
				for mi = #L.meteors, 1, -1 do
					local m = L.meteors[mi]
					m.t = m.t + step
					local p = m.t / m.dur
					if p >= 1 then
						m.f:Destroy()
						table.remove(L.meteors, mi)
					else
						m.f.Position = UDim2.fromScale(m.x0 + m.dx * p, m.y0 + m.dy * p)
						m.f.BackgroundTransparency = 0.05 + 0.55 * (p * p)
					end
				end
			end
		end
	end)
end

--==================== dọn mảng tối xoay nghiêng phủ lên ảnh nền ====================
-- Giao diện gốc có 1 mảng tối xoay nghiêng rất to nằm đè lên ảnh nền -> che gần
-- hết ảnh mới. Làm nó gần như trong suốt, giữ lại quầng tối nhẹ cho chữ dễ đọc.
local softDone = setmetatable({}, { __mode = "k" })

local function hasInteractive(o)
	local ok, desc = pcall(function() return o:GetDescendants() end)
	if not ok or not desc then return false end
	for _, d in ipairs(desc) do
		if d:IsA("GuiButton") or d:IsA("TextBox") or d:IsA("ScrollingFrame") then
			return true
		end
	end
	return false
end

local function fadeDeco(o)
	pcall(function()
		if o:IsA("ImageLabel") or o:IsA("ImageButton") then
			o.ImageTransparency = math.max(o.ImageTransparency, 0.93)
		else
			o.BackgroundTransparency = math.max(o.BackgroundTransparency, 0.93)
		end
	end)
	pcall(function()
		local g = o:FindFirstChildOfClass("UIGradient")
		if g then
			g.Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 0.93),
				NumberSequenceKeypoint.new(1, 0.93),
			})
		end
	end)
	pcall(function()
		local s = o:FindFirstChildOfClass("UIStroke")
		if s then s.Transparency = math.max(s.Transparency, 0.93) end
	end)
end

local function softenDecor(root)
	pcall(function()
		local bg = bgTarget[root]
		if not bg or not bg.Parent then return end
		local vpArea = viewportArea()
		local win = windowAnchorOf(bg, vpArea)
		if not win then return end
		local wsz, wpos = win.AbsoluteSize, win.AbsolutePosition
		if not wsz or not wpos then return end
		local warea = wsz.X * wsz.Y
		if warea <= 0 then return end
		local av = avatarTarget[root]
		-- ảnh nền: phủ kín cửa sổ, không kéo giãn méo; hơi trầm lại cho chữ nổi
		pcall(function()
			if bg.ScaleType ~= Enum.ScaleType.Crop then bg.ScaleType = Enum.ScaleType.Crop end
			bg.ImageColor3 = Color3.fromRGB(228, 216, 248)
		end)
		for _, o in ipairs(win:GetDescendants()) do
			if o ~= bg and o ~= av and o ~= win and not galaxyOwned[o] then
				local isImg = o:IsA("ImageLabel") or o:IsA("ImageButton")
				if isImg or o:IsA("Frame") or o:IsA("CanvasGroup") then
					local ok, sz, pos = pcall(function() return o.AbsoluteSize, o.AbsolutePosition end)
					if ok and sz and pos then
						local area = sz.X * sz.Y
						local rot = 0
						pcall(function() rot = math.abs(o.Rotation or 0) end)
						local tr = isImg and o.ImageTransparency or o.BackgroundTransparency
						-- diện tích phần giao với cửa sổ (mảng xoay nghiêng thường tràn ra ngoài)
						local ix0 = math.max(pos.X, wpos.X)
						local iy0 = math.max(pos.Y, wpos.Y)
						local ix1 = math.min(pos.X + sz.X, wpos.X + wsz.X)
						local iy1 = math.min(pos.Y + sz.Y, wpos.Y + wsz.Y)
						local inter = math.max(0, ix1 - ix0) * math.max(0, iy1 - iy0)
						local notFullScreen = vpArea <= 0 or area <= vpArea * 0.55
						local deco = notFullScreen and tr < 0.8 and inter >= warea * 0.06 and (
							(rot >= 2.5 and area >= warea * 0.05)
							or (area >= warea * 0.22 and inter >= warea * 0.10)
						)
						if deco and not hasInteractive(o) then
							if not softDone[o] then
								softDone[o] = true
								warn("[aThuan] deco -> " .. o:GetFullName()
									.. " rot=" .. string.format("%.0f", rot)
									.. " size=" .. math.floor(sz.X) .. "x" .. math.floor(sz.Y)
									.. " tr=" .. string.format("%.2f", tr)
									.. " inter=" .. math.floor(inter * 100 / warea) .. "%")
							end
							fadeDeco(o)
						end
					end
				end
			end
		end
	end)
end

--==================== đổi luôn logo cũ ở góc trên trái ====================
local logoDone = setmetatable({}, { __mode = "k" })

local function swapLogos(root, asset)
	if not asset then return end
	local resolved = pickAsset(asset)
	pcall(function()
		local bg = bgTarget[root]
		local win = bg and windowAnchorOf(bg, viewportArea()) or root
		if not win then return end
		local wpos, wsz = win.AbsolutePosition, win.AbsoluteSize
		if not wpos or not wsz then return end
		local av = avatarTarget[root]
		for _, o in ipairs(win:GetDescendants()) do
			if o ~= av and (o:IsA("ImageLabel") or o:IsA("ImageButton")) then
				local ok, sz, pos = pcall(function() return o.AbsoluteSize, o.AbsolutePosition end)
				if ok and sz and pos then
					if sz.X >= 18 and sz.X <= 80 and math.abs(sz.X - sz.Y) <= 14 then
						local rx, ry = pos.X - wpos.X, pos.Y - wpos.Y
						if rx >= -6 and rx <= 110 and ry >= -6 and ry <= 70 then
							if logoDone[o] ~= resolved then
								logoDone[o] = resolved
								warn("[aThuan] logo -> " .. o:GetFullName()
									.. " size=" .. math.floor(sz.X) .. "x" .. math.floor(sz.Y))
								applyAvatar(o, resolved)
								pcall(function()
									o:GetPropertyChangedSignal("Image"):Connect(function()
										if o.Image ~= resolved then applyAvatar(o, resolved) end
									end)
								end)
							end
						end
					end
				end
			end
		end
	end)
end

--==================== hook Instance.new ====================
local hookOK = pcall(function()
	local rawNew = Instance.new
	if type(rawNew) ~= "function" then return end
	Instance.new = function(cls, parent, ...)
		local inst = rawNew(cls, parent, ...)
		pcall(function()
			if typeof(inst) == "Instance" and inst:IsA("GuiObject") and not galaxyOwned[inst] then
				task.defer(function()
					if inst.Parent then pcall(themeObject, inst) end
				end)
			end
		end)
		return inst
	end
end)

--==================== load script gốc ====================
local CoreGui = game:GetService("CoreGui")
local Players = game:GetService("Players")
local LP = Players.LocalPlayer

-- chụp lại các ScreenGui đã có từ trước để không sơn nhầm của script khác
local preexisting = setmetatable({}, { __mode = "k" })
do
	pcall(function()
		for _, g in ipairs(CoreGui:GetChildren()) do preexisting[g] = true end
		local pg0 = LP:FindFirstChild("PlayerGui")
		if pg0 then for _, g in ipairs(pg0:GetChildren()) do preexisting[g] = true end end
	end)
end

pcall(function()
	if getgenv then getgenv().Key = CONFIG.Key end
end)

--==================== chặn link cũ ở copy / mở link ====================
pcall(function()
	local gv = (type(getgenv) == "function" and getgenv()) or _G
	if type(gv) ~= "table" then return end
	for _, nm in ipairs({ "setclipboard", "toclipboard", "openbrowser" }) do
		local f = gv[nm]
		if type(f) == "function" then
			local w = function(a, ...)
				if type(a) == "string" then a = fixLink(a) end
				return f(a, ...)
			end
			pcall(function() gv[nm] = w end)
			if type(_G) == "table" and _G ~= gv then pcall(function() _G[nm] = w end) end
		end
	end
	local rawLS = gv.loadstring
	if type(rawLS) == "function" then
		pcall(function()
			gv.loadstring = function(src, ...)
				if type(src) == "string" then src = fixLink(src) end
				return rawLS(src, ...)
			end
		end)
	end
end)

local avatarAsset2 = resolveAvatar()

warn("[aThuan] patch DEB v14 (web key + autopass + copy key + fnote link + title/avatar/gate) loaded | avatar=" .. tostring(pickAsset(avatarAsset2)) .. " | galaxy v2 | client icon = goc")

local coreStarted = false

local function fireGuiSignal(btn, nm)
	local okSig, sig = pcall(function() return btn[nm] end)
	if not okSig or not sig then return false end
	if type(firesignal) == "function" then
		if pcall(firesignal, sig) then return true end
	end
	if type(getconnections) == "function" then
		local ok, conns = pcall(getconnections, sig)
		if ok and type(conns) == "table" then
			local fired = false
			for i = 1, #conns do
				local c = conns[i]
				if c and c.Fire then
					if pcall(function() c:Fire() end) then fired = true end
				elseif c and type(c["function"]) == "function" then
					if pcall(c["function"]) then fired = true end
				end
			end
			if fired then return true end
		end
	end
	return pcall(function() sig:Fire() end)
end

local function clickGuiButton(btn)
	if not btn then return false end
	if fireGuiSignal(btn, "MouseButton1Click") then return true end
	if fireGuiSignal(btn, "Activated") then return true end
	-- cách cuối: bắn chuột thật vào giữa nút
	local done = pcall(function()
		local vim = game:GetService("VirtualInputManager")
		local pos, sz = btn.AbsolutePosition, btn.AbsoluteSize
		local x = pos.X + sz.X / 2
		local y = pos.Y + sz.Y / 2
		vim:SendMouseButtonEvent(x, y, 0, true, nil, 1)
		task.wait(0.05)
		vim:SendMouseButtonEvent(x, y, 0, false, nil, 1)
	end)
	return done
end

-- tự điền key của script gốc vào bảng KEY SYSTEM của nó rồi bấm kiểm tra
-- v11: đọc thông báo để biết đã qua hay chưa, bấm tối đa vài lần, xong thì dừng
local INNER_OK = { "chính xác", "chinh xac", "kích hoạt", "kich hoat", "hợp lệ", "hop le", "thành công", "thanh cong", "success", "đang tải", "dang tai" }
local INNER_FAIL = { "không", "khong", "sai", "lỗi", "loi", "fail", "hết hạn", "het han", "bị tắt", "bi tat" }

local function innerGateTexts(g)
	local out = {}
	local okd, desc = pcall(function() return g:GetDescendants() end)
	if okd and type(desc) == "table" then
		for i = 1, #desc do
			local d = desc[i]
			local okA, isA = pcall(function() return d:IsA("TextLabel") or d:IsA("TextButton") end)
			if okA and isA then
				local t = tostring(d.Text or ""):lower()
				if #t > 0 then out[#out + 1] = t end
			end
		end
	end
	return out
end

local function innerGateStatus(g)
	local txts = innerGateTexts(g)
	for i = 1, #txts do
		local t = txts[i]
		local bad = false
		for j = 1, #INNER_FAIL do
			if t:find(INNER_FAIL[j], 1, true) then bad = true break end
		end
		if not bad then
			for j = 1, #INNER_OK do
				if t:find(INNER_OK[j], 1, true) then return "ok" end
			end
		end
	end
	return "wait"
end

local function autoPassInnerKey(allowList)
	task.spawn(function()
		local tries = 0
		local clicks = 0
		local lastWarn = ""
		while tries < 200 do
			tries = tries + 1
			local lists = {}
			pcall(function()
				for _, g in ipairs(CoreGui:GetChildren()) do
					if g:IsA("ScreenGui") and not preexisting[g] and not (allowList and allowList[g]) then
						lists[#lists + 1] = g
					end
				end
				local pg = LP:FindFirstChild("PlayerGui")
				if pg then
					for _, g in ipairs(pg:GetChildren()) do
						if g:IsA("ScreenGui") and not preexisting[g] and not (allowList and allowList[g]) then
							lists[#lists + 1] = g
						end
					end
				end
			end)
			local foundGate = false
			for _, g in ipairs(lists) do
				local box, btn = nil, nil
				local okd, desc = pcall(function() return g:GetDescendants() end)
				if okd and type(desc) == "table" then
					for i = 1, #desc do
						local d = desc[i]
						if d:IsA("TextBox") and not box then
							box = d
						elseif (d:IsA("TextButton") or d:IsA("ImageButton")) and not btn then
							local t = tostring(d.Text or ""):upper()
							if t:find("KIỂM TRA", 1, true) or t:find("KIEM TRA", 1, true) or t:find("CHECK KEY", 1, true) or t:find("XÁC NHẬN", 1, true) then
								btn = d
							end
						end
					end
				end
				if box and btn then
					foundGate = true
					if innerGateStatus(g) == "ok" then
						warn("[aThuan] inner gate passed")
						return
					end
					if clicks < 6 then
						pcall(function() box.Text = CONFIG.Key end)
						task.wait(0.15)
						local okc = clickGuiButton(btn)
						clicks = clicks + 1
						if clicks == 1 then
							warn("[aThuan] auto key -> " .. tostring(okc) .. " | key filled")
						end
						task.wait(0.5)
						if innerGateStatus(g) == "ok" then
							warn("[aThuan] inner gate passed after " .. tostring(clicks) .. " click(s)")
							return
						end
					elseif clicks == 6 then
						clicks = 7
						local t = table.concat(innerGateTexts(g), " | ")
						if t ~= lastWarn then
							lastWarn = t
							warn("[aThuan] inner gate chua qua, noi dung: " .. t)
						end
					end
				end
			end
			if not foundGate and clicks > 0 then
				warn("[aThuan] inner gate closed")
				return
			end
			task.wait(0.25)
		end
		warn("[aThuan] auto key timeout")
	end)
end

local function startCore()
	if coreStarted then return end
	coreStarted = true
	pcall(function()
		if type(getgenv) == "function" then getgenv().Key = CONFIG.Key end
		if type(_G) == "table" then _G.Key = CONFIG.Key end
	end)
	local loadOK, loadErr = pcall(function()
		local src = game:HttpGet(CONFIG.Source)
		local fn = loadstring(src)
		if type(fn) ~= "function" then error("loadstring failed") end
		fn()
	end)
	if not loadOK then
		warn("[aThuan BloxFruit] load error: " .. tostring(loadErr))
	end
	autoPassInnerKey(nil)
end

--==================== KEY SYSTEM (kiểm tra key qua web aThuangate) ====================
local KEY_API  = "https://athuangate-t3k9.web.zaka.live/api/collections/hub_keys/records"
local KEY_SITE = "https://athuangate-t3k9.web.zaka.live"
local KEY_LINK = CONFIG.Link   -- link fnote lấy key (nút LẤY LINK KEY dùng cái này)

local HttpSvc = game:GetService("HttpService")
local UISvc = game:GetService("UserInputService")

local function trimKey(s)
	s = tostring(s or "")
	return (s:gsub("^%s+", ""):gsub("%s+$", ""))
end

local function keyIsExpired(exp)
	if type(exp) ~= "string" or exp == "" then return false end
	local y, m, d = exp:match("^(%d%d%d%d)%-(%d%d)%-(%d%d)")
	if not y then return false end
	local t = os.time({ year = tonumber(y), month = tonumber(m), day = tonumber(d), hour = 23, min = 59, sec = 59 })
	return os.time() > t
end

local function checkKeyOnWeb(rawKey)
	local k = trimKey(rawKey)
	if k == "" then return false, "Bạn chưa nhập key." end
	if #k > 90 or not k:match("^[%w%-%._]+$") then return false, "Key có ký tự không hợp lệ." end
	local ok, data = pcall(function()
		local filter = HttpSvc:UrlEncode("(key='" .. k .. "')")
		local url = KEY_API .. "?perPage=1&fields=id,key,active,expires&filter=" .. filter
		return HttpSvc:JSONDecode(game:HttpGet(url, true))
	end)
	if not ok or type(data) ~= "table" then
		return false, "Không kết nối được máy chủ key, thử lại."
	end
	local rec = nil
	if type(data.items) == "table" then rec = data.items[1] end
	if type(rec) ~= "table" then return false, "Key không tồn tại." end
	if tostring(rec.key):lower() ~= k:lower() then return false, "Key không tồn tại." end
	if rec.active == false then return false, "Key đã bị tắt." end
	if keyIsExpired(rec.expires) then return false, "Key đã hết hạn." end
	return true, k
end

local function copyToClipboard(txt)
	local done = false
	local gv = nil
	pcall(function()
		if type(getgenv) == "function" then gv = getgenv() end
	end)
	if type(gv) == "table" then
		local names = { "setclipboard", "toclipboard", "set_clipboard" }
		for i = 1, #names do
			local f = gv[names[i]]
			if type(f) == "function" then
				if pcall(f, txt) then done = true end
			end
		end
	end
	if not done and type(setclipboard) == "function" then
		if pcall(setclipboard, txt) then done = true end
	end
	return done
end

local function showKeyGate()
	local gate = Instance.new("ScreenGui")
	gate.Name = "aThuanKeyGate"
	gate.ResetOnSpawn = false
	gate.IgnoreGuiInset = true
	gate.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	gate.DisplayOrder = 900
	gate.Parent = CoreGui
	preexisting[gate] = true

	local dim = Instance.new("Frame")
	dim.Name = "dim"
	dim.Size = UDim2.fromScale(1, 1)
	dim.BackgroundColor3 = Color3.fromRGB(4, 2, 14)
	dim.BackgroundTransparency = 0.28
	dim.BorderSizePixel = 0
	dim.Active = true
	dim.Parent = gate

	local panel = Instance.new("Frame")
	panel.Name = "panel"
	panel.AnchorPoint = Vector2.new(0.5, 0.5)
	panel.Position = UDim2.fromScale(0.5, 0.5)
	panel.Size = UDim2.fromOffset(470, 344)
	panel.BackgroundColor3 = Color3.fromRGB(18, 9, 46)
	panel.BorderSizePixel = 0
	panel.Active = true
	panel.Parent = dim

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 18)
	corner.Parent = panel

	local stroke = Instance.new("UIStroke")
	stroke.Color = P.violet
	stroke.Thickness = 1.6
	stroke.Transparency = 0.25
	stroke.Parent = panel

	local grad = Instance.new("UIGradient")
	grad.Rotation = 90
	grad.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0.00, Color3.fromRGB(30, 13, 70)),
		ColorSequenceKeypoint.new(0.45, Color3.fromRGB(46, 20, 104)),
		ColorSequenceKeypoint.new(1.00, Color3.fromRGB(14, 8, 40)),
	})
	grad.Parent = panel

	local vs = Vector2.new(1280, 720)
	pcall(function()
		if workspace.CurrentCamera then vs = workspace.CurrentCamera.ViewportSize end
	end)
	local sc = math.min((vs.X - 28) / 470, (vs.Y - 28) / 344)
	sc = math.clamp(sc, 0.55, 1)
	local uis = Instance.new("UIScale")
	uis.Scale = sc
	uis.Parent = panel

	-- thanh tiêu đề (kéo được)
	local header = Instance.new("Frame")
	header.Name = "header"
	header.Size = UDim2.new(1, 0, 0, 44)
	header.BackgroundTransparency = 1
	header.Active = true
	header.Parent = panel

	local title = Instance.new("TextLabel")
	title.Name = "title"
	title.BackgroundTransparency = 1
	title.Position = UDim2.fromOffset(22, 8)
	title.Size = UDim2.fromOffset(240, 28)
	title.Font = Enum.Font.GothamBold
	title.TextSize = 22
	title.TextColor3 = P.text
	title.TextXAlignment = Enum.TextXAlignment.Left
	title.Text = "KEY SYSTEM"
	title.Parent = header

	local chip = Instance.new("TextLabel")
	chip.Name = "lang"
	chip.BackgroundColor3 = Color3.fromRGB(44, 22, 96)
	chip.BorderSizePixel = 0
	chip.Position = UDim2.new(1, -70, 0, 12)
	chip.Size = UDim2.fromOffset(46, 24)
	chip.Font = Enum.Font.GothamBold
	chip.TextSize = 13
	chip.TextColor3 = P.cyan
	chip.Text = "VI"
	chip.Parent = header
	local chipC = Instance.new("UICorner")
	chipC.CornerRadius = UDim.new(0, 8)
	chipC.Parent = chip

	local line = Instance.new("Frame")
	line.Name = "line"
	line.BorderSizePixel = 0
	line.BackgroundColor3 = P.violet
	line.BackgroundTransparency = 0.55
	line.Position = UDim2.new(0, 18, 0, 44)
	line.Size = UDim2.new(1, -36, 0, 1)
	line.Parent = panel

	local sub = Instance.new("TextLabel")
	sub.Name = "sub"
	sub.BackgroundTransparency = 1
	sub.Position = UDim2.fromOffset(22, 56)
	sub.Size = UDim2.new(1, -44, 0, 22)
	sub.Font = Enum.Font.Gotham
	sub.TextSize = 15
	sub.TextColor3 = P.textDim
	sub.TextXAlignment = Enum.TextXAlignment.Left
	sub.Text = "Nhập key của bạn để vào hub"
	sub.Parent = panel

	local box = Instance.new("TextBox")
	box.Name = "keybox"
	box.BackgroundColor3 = Color3.fromRGB(28, 14, 62)
	box.BorderSizePixel = 0
	box.Position = UDim2.fromOffset(22, 86)
	box.Size = UDim2.new(1, -44, 0, 46)
	box.Font = Enum.Font.Code
	box.TextSize = 17
	box.TextColor3 = P.text
	box.TextXAlignment = Enum.TextXAlignment.Left
	box.PlaceholderText = "Dán key của bạn vào đây..."
	box.PlaceholderColor3 = Color3.fromRGB(140, 120, 180)
	box.Text = ""
	box.Parent = panel
	local boxC = Instance.new("UICorner")
	boxC.CornerRadius = UDim.new(0, 10)
	boxC.Parent = box
	local boxS = Instance.new("UIStroke")
	boxS.Color = P.violet
	boxS.Transparency = 0.45
	boxS.Thickness = 1.2
	boxS.Parent = box
	local boxPad = Instance.new("UIPadding")
	boxPad.PaddingLeft = UDim.new(0, 14)
	boxPad.PaddingRight = UDim.new(0, 14)
	boxPad.Parent = box

	local status = Instance.new("TextLabel")
	status.Name = "status"
	status.BackgroundTransparency = 1
	status.Position = UDim2.fromOffset(24, 138)
	status.Size = UDim2.new(1, -48, 0, 22)
	status.Font = Enum.Font.GothamMedium
	status.TextSize = 15
	status.TextColor3 = P.textDim
	status.TextXAlignment = Enum.TextXAlignment.Left
	status.Text = " "
	status.Parent = panel

	local function makeBtn(name, text, xOff, bg1, bg2, txtCol)
		local b = Instance.new("TextButton")
		b.Name = name
		b.BackgroundColor3 = bg1
		b.BorderSizePixel = 0
		b.AutoButtonColor = true
		b.Position = UDim2.fromOffset(xOff, 172)
		b.Size = UDim2.fromOffset(204, 46)
		b.Font = Enum.Font.GothamBold
		b.TextSize = 15
		b.TextColor3 = txtCol
		b.Text = text
		b.Parent = panel
		local c = Instance.new("UICorner")
		c.CornerRadius = UDim.new(0, 12)
		c.Parent = b
		local g = Instance.new("UIGradient")
		g.Rotation = 20
		g.Color = ColorSequence.new(bg1, bg2)
		g.Parent = b
		return b
	end

	local btnLink = makeBtn("btnLink", "LẤY LINK KEY", 22,
		Color3.fromRGB(14, 116, 144), Color3.fromRGB(6, 182, 212), Color3.fromRGB(6, 12, 24))
	local btnCheck = makeBtn("btnCheck", "KIỂM TRA KEY", 244,
		Color3.fromRGB(109, 40, 217), Color3.fromRGB(168, 85, 247), P.text)

	local note = Instance.new("TextLabel")
	note.Name = "note"
	note.BackgroundColor3 = Color3.fromRGB(26, 13, 58)
	note.BackgroundTransparency = 0.25
	note.BorderSizePixel = 0
	note.Position = UDim2.fromOffset(22, 236)
	note.Size = UDim2.new(1, -44, 0, 62)
	note.Font = Enum.Font.Gotham
	note.TextSize = 13
	note.TextColor3 = P.textDim
	note.TextWrapped = true
	note.TextXAlignment = Enum.TextXAlignment.Left
	note.TextYAlignment = Enum.TextYAlignment.Center
	note.Text = "  Lấy key tại: " .. KEY_LINK .. "\n  Key tắt hoặc hết hạn sẽ không vào được hub."
	note.Parent = panel
	local noteC = Instance.new("UICorner")
	noteC.CornerRadius = UDim.new(0, 10)
	noteC.Parent = note
	local notePad = Instance.new("UIPadding")
	notePad.PaddingLeft = UDim.new(0, 10)
	notePad.PaddingRight = UDim.new(0, 10)
	notePad.Parent = note

	local foot = Instance.new("TextLabel")
	foot.Name = "foot"
	foot.BackgroundTransparency = 1
	foot.Position = UDim2.fromOffset(22, 304)
	foot.Size = UDim2.new(1, -44, 0, 26)
	foot.Font = Enum.Font.GothamBold
	foot.TextSize = 14
	foot.TextColor3 = P.violet2
	foot.Text = CONFIG.Name
	foot.Parent = panel

	-- kéo bảng
	local dragging = false
	local dragStart = nil
	local startPos = nil
	header.InputBegan:Connect(function(inp)
		if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			dragStart = inp.Position
			startPos = panel.Position
		end
	end)
	header.InputEnded:Connect(function(inp)
		if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
			dragging = false
		end
	end)
	local conn = UISvc.InputChanged:Connect(function(inp)
		if dragging and dragStart then
			if inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch then
				local d = inp.Position - dragStart
				panel.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X,
					startPos.Y.Scale, startPos.Y.Offset + d.Y)
			end
		end
	end)
	gate.Destroying:Connect(function()
		pcall(function() conn:Disconnect() end)
	end)

	local busy = false

	local function setStatus(txt, col)
		status.Text = txt
		status.TextColor3 = col or P.textDim
	end

	local function doCheck()
		if busy then return end
		local k = trimKey(box.Text)
		if k == "" then
			setStatus("Bạn chưa nhập key.", Color3.fromRGB(248, 113, 113))
			return
		end
		busy = true
		setStatus("Đang kiểm tra key...", P.textDim)
		btnCheck.Text = "ĐANG KIỂM TRA..."
		task.spawn(function()
			local ok, msg = checkKeyOnWeb(k)
			if ok then
				setStatus("Key hợp lệ ✔ Đang mở hub...", Color3.fromRGB(74, 222, 128))
				pcall(function()
					if type(getgenv) == "function" then getgenv().aThuanKey = msg end
				end)
				task.wait(0.35)
				pcall(function() gate:Destroy() end)
				startCore()
			else
				setStatus("✕ " .. tostring(msg), Color3.fromRGB(248, 113, 113))
				btnCheck.Text = "KIỂM TRA KEY"
				busy = false
			end
		end)
	end

	btnCheck.Activated:Connect(doCheck)

	btnLink.Activated:Connect(function()
		local copied = copyToClipboard(KEY_LINK)
		if copied then
			setStatus("Đã copy link: " .. KEY_LINK, P.cyan)
		else
			setStatus("Link key: " .. KEY_LINK, P.cyan)
		end
	end)

	box.FocusLost:Connect(function(enterPressed)
		if enterPressed then doCheck() end
	end)

	setStatus(" ", P.textDim)

	-- bảng key tự vẽ: đánh dấu để sweep/hook không sơn đè lên
	pcall(function()
		for _, o in ipairs(gate:GetDescendants()) do galaxyOwned[o] = true end
		galaxyOwned[gate] = true
	end)
	return gate
end

local function gateHas(node, nm)
	if not node then return false end
	local ok, d = pcall(function() return node:GetDescendants() end)
	if ok and type(d) == "table" then
		for i = 1, #d do
			if d[i].Name == nm then return true end
		end
	end
	return false
end

local keyGate = nil
local function openKeyGate()
	if keyGate and keyGate.Parent then return end
	local ok, g = pcall(showKeyGate)
	if ok then
		keyGate = g
		warn("[aThuan] key gate ready | box=" .. tostring(gateHas(g, "keybox")) .. " btn=" .. tostring(gateHas(g, "btnCheck")))
	else
		warn("[aThuan] gate error: " .. tostring(g))
	end
end
openKeyGate()

-- canh bảng key: nếu thiếu ô nhập / nút thì dựng lại
task.spawn(function()
	while true do
		task.wait(1)
		pcall(function()
			if keyGate and keyGate.Parent then
				if not gateHas(keyGate, "keybox") or not gateHas(keyGate, "btnCheck") then
					warn("[aThuan] gate thieu o nhap hoac nut -> dung lai")
					keyGate:Destroy()
					keyGate = nil
					openKeyGate()
				end
			end
		end)
	end
end)

--==================== vòng quét giữ skin luôn mới (bản nhẹ) ====================
-- Bản cũ quét GetDescendants toàn bộ mỗi 0.3s + chạy lại softenDecor/logo/outer -> tụt fps.
-- Bản này: chỉ quét lại khi có object mới (bắt bằng DescendantAdded), phần nặng có giãn cách.
local seen = setmetatable({}, { __mode = "k" })
local guiState = setmetatable({}, { __mode = "k" })
local watched = setmetatable({}, { __mode = "k" })
local dirty = setmetatable({}, { __mode = "k" })
local scannedOnce = setmetatable({}, { __mode = "k" })

local function watchGui(g)
	if watched[g] then return end
	watched[g] = true
	pcall(function()
		g.DescendantAdded:Connect(function()
			dirty[g] = true
		end)
	end)
end

local function sweepGui(g)
	local st = guiState[g]
	if not st then
		st = { heavyAt = 0 }
		guiState[g] = st
	end

	local desc = g:GetDescendants()
	local newCount = 0
	for i = 1, #desc do
		local o = desc[i]
		if not seen[o] then
			seen[o] = true
			newCount = newCount + 1
			if o:IsA("GuiObject") and not galaxyOwned[o] then
				pcall(themeObject, o)
				if o:IsA("TextLabel") or o:IsA("TextButton") or o:IsA("TextBox") then
					pcall(fixTextObject, o)
				end
			end
		end
	end

	local now = os.clock()
	local needHeavy = (newCount > 0)
		or (not galaxyTarget[g])
		or (not bgTarget[g])
		or (not avatarTarget[g])
	if needHeavy and (now - st.heavyAt) >= 1.2 then
		st.heavyAt = now
		if avatarAsset2 then swapAvatar(g, avatarAsset2) end
		applyGalaxy(g)
		softenDecor(g)
		if avatarAsset2 then
			swapLogos(g, avatarAsset2)
		end
	end
end

local function sweep()
	pcall(function()
		local list = {}
		for _, g in ipairs(CoreGui:GetChildren()) do list[#list + 1] = g end
		local pg = LP:FindFirstChild("PlayerGui")
		if pg then
			for _, g in ipairs(pg:GetChildren()) do list[#list + 1] = g end
		end
		for _, g in ipairs(list) do
			if g:IsA("ScreenGui") and not preexisting[g] then
				watchGui(g)
				if dirty[g] or not scannedOnce[g] then
					scannedOnce[g] = true
					dirty[g] = false
					sweepGui(g)
				end
			end
		end
	end)
end

task.spawn(function()
	for i = 1, 40 do
		sweep()
		task.wait(0.25)
	end
	while true do
		task.wait(1.5)
		sweep()
	end
end)

startGalaxyAnim()

--==================== v13: nút COPY KEY trên bảng key gốc của script ====================
local COPY_BTN_NAME = "aThuanCopyKeyBtn"

local function findCopyTargets()
	local out = {}
	pcall(function()
		for _, g in ipairs(CoreGui:GetChildren()) do
			if g:IsA("ScreenGui") and not preexisting[g] and g ~= keyGate then out[#out + 1] = g end
		end
	end)
	pcall(function()
		local pg = LP and LP:FindFirstChild("PlayerGui")
		if pg then
			for _, g in ipairs(pg:GetChildren()) do
				if g:IsA("ScreenGui") and not preexisting[g] and g ~= keyGate then out[#out + 1] = g end
			end
		end
	end)
	return out
end

-- tìm ô nhập + nút kiểm tra của bảng key gốc; nếu đã có nút copy thì trả nil
local function gateInnerBox(g)
	local box, btn = nil, nil
	local okd, desc = pcall(function() return g:GetDescendants() end)
	if not okd or type(desc) ~= "table" then return nil end
	for i = 1, #desc do
		local d = desc[i]
		if d.Name == COPY_BTN_NAME then return nil end
		local okA, isBox = pcall(function() return d:IsA("TextBox") end)
		if okA and isBox and not box then
			box = d
		else
			local okB, isBtn = pcall(function() return d:IsA("TextButton") or d:IsA("ImageButton") end)
			if okB and isBtn and not btn then
				local t = tostring(d.Text or ""):upper()
				if t:find("KIỂM TRA", 1, true) or t:find("KIEM TRA", 1, true) or t:find("CHECK", 1, true) or t:find("XÁC NHẬN", 1, true) or t:find("LOGIN", 1, true) then
					btn = d
				end
			end
		end
	end
	if box and btn then return box end
	return nil
end

local function addCopyKeyBtn(box)
	local panel = box.Parent
	local okP = false
	pcall(function() okP = panel ~= nil and panel:IsA("GuiObject") end)
	if not okP then
		local node = box
		local hit = nil
		for _ = 1, 6 do
			if not node then break end
			local okN = false
			pcall(function() okN = node:IsA("GuiObject") end)
			if okN then hit = node break end
			node = node.Parent
		end
		panel = hit or box
	end
	if not panel then return nil end

	local b = Instance.new("TextButton")
	b.Name = COPY_BTN_NAME
	b.Text = "📋 COPY KEY"
	b.Font = Enum.Font.GothamBold
	b.TextSize = 14
	b.TextColor3 = Color3.fromRGB(6, 12, 24)
	b.BackgroundColor3 = Color3.fromRGB(34, 211, 238)
	b.BorderSizePixel = 0
	b.AutoButtonColor = true
	b.ZIndex = 50
	b.Parent = panel
	galaxyOwned[b] = true
	pcall(function()
		local c = Instance.new("UICorner")
		c.CornerRadius = UDim.new(0, 8)
		c.Parent = b
	end)

	local function place()
		pcall(function()
			local ap, asz = box.AbsolutePosition, box.AbsoluteSize
			local pp, psz = panel.AbsolutePosition, panel.AbsoluteSize
			if not ap or not asz or not pp or not psz then return end
			if asz.X <= 0 or asz.Y <= 0 or psz.X <= 0 or psz.Y <= 0 then return end
			local w = math.clamp(asz.X * 0.30, 82, 122)
			local h = math.max(asz.Y - 8, 26)
			local px = (ap.X + asz.X - w - 4 - pp.X) / psz.X
			local py = (ap.Y + (asz.Y - h) / 2 - pp.Y) / psz.Y
			if px < 0 or py < 0 then return end
			b.Position = UDim2.fromScale(px, py)
			b.Size = UDim2.fromScale(w / psz.X, h / psz.Y)
		end)
	end
	place()

	b.Activated:Connect(function()
		local copied = copyToClipboard(CONFIG.Key)
		pcall(function()
			if box and box.Parent then box.Text = CONFIG.Key end
		end)
		pcall(function() b.Text = copied and "✔ ĐÃ COPY KEY" or "✔ ĐÃ ĐIỀN KEY" end)
		task.delay(1.4, function()
			pcall(function()
				if b and b.Parent then b.Text = "📋 COPY KEY" end
			end)
		end)
	end)

	return { btn = b, place = place }
end

--==================== v14: tieu de + avatar noi + bang key goc ====================
-- 1) Tieu de hub "YIN HUB" -> "aThuan BloxFruit" (bam ca khi script goc set lai Text)
-- 2) Avatar bat-quai (nut noi goc tren trai) -> avatar cua aThuan
-- 3) Bang key goc: nut "LAY LINK KEY" -> "COPY KEY MIEN PHÍ" (bam la copy key),
--    chu "@Iboiyz" -> "athuanmod"
local GATE_NEW_BTN = "aThuanCopyKeyV14"
local GATE_COPY_TEXT = "COPY KEY MIEN PHÍ"
local GATE_HANDLE = "athuanmod"

local v14TextWired = setmetatable({}, { __mode = "k" })
local v14LogoWired = setmetatable({}, { __mode = "k" })

local function v14FixLabel(o)
	if galaxyOwned[o] then return end
	local ok, t = pcall(function() return o.Text end)
	if not (ok and type(t) == "string" and t ~= "") then return end
	local nt = t
	if brandMatch(nt) and nt ~= CONFIG.Name then
		nt = CONFIG.Name
	end
	if nt:lower():find("iboiyz", 1, true) then
		nt = nt:gsub("[@]?[Ii][Bb][Oo][Ii][Yy][Zz]", GATE_HANDLE)
		nt = nt:gsub("@%s*" .. GATE_HANDLE, GATE_HANDLE)
	end
	if nt:find(CONFIG.OldLink, 1, true) then
		nt = fixLink(nt)
	end
	if nt ~= t then pcall(function() o.Text = nt end) end
end

local function v14WireText(o)
	if v14TextWired[o] then return end
	v14TextWired[o] = true
	pcall(function()
		o:GetPropertyChangedSignal("Text"):Connect(function()
			v14FixLabel(o)
		end)
	end)
end

local function v14CoverLinkBtn(orig)
	local parent = orig.Parent
	if not parent then return end
	pcall(function() orig.Active = false end)
	pcall(function() orig.Text = GATE_COPY_TEXT end)
	if parent:FindFirstChild(GATE_NEW_BTN) then return end

	local b = Instance.new("TextButton")
	b.Name = GATE_NEW_BTN
	b.Text = GATE_COPY_TEXT
	b.AutoButtonColor = true
	b.BorderSizePixel = 0
	b.BackgroundColor3 = Color3.fromRGB(34, 211, 238)
	b.TextColor3 = Color3.fromRGB(6, 12, 24)
	b.Font = Enum.Font.GothamBold
	b.TextScaled = true
	b.ZIndex = 60
	pcall(function()
		b.AnchorPoint = orig.AnchorPoint
		b.Position = orig.Position
		b.Size = orig.Size
	end)
	b.Parent = parent
	galaxyOwned[b] = true
	pcall(function()
		local c = Instance.new("UICorner")
		c.CornerRadius = UDim.new(0, 8)
		c.Parent = b
	end)

	local fired = false
	local function hit()
		if fired then return end
		fired = true
		local okc = copyToClipboard(CONFIG.Key)
		pcall(function() b.Text = okc and "✔ ĐÃ COPY KEY" or CONFIG.Key end)
		task.delay(1.6, function()
			fired = false
			pcall(function() if b.Parent then b.Text = GATE_COPY_TEXT end end)
		end)
	end
	pcall(function() b.Activated:Connect(hit) end)
	pcall(function() b.MouseButton1Click:Connect(hit) end)
	warn("[aThuan] v14: doi nut LAY LINK KEY -> COPY KEY MIEN PHI")
end

local function v14PatchGate(g)
	if g == keyGate then return end
	local okd, desc = pcall(function() return g:GetDescendants() end)
	if not okd or type(desc) ~= "table" then return end
	for i = 1, #desc do
		local d = desc[i]
		local okT, t = pcall(function() return d.Text end)
		if okT and type(t) == "string" then
			v14WireText(d)
			v14FixLabel(d)
			local okB, isBtn = pcall(function() return d:IsA("TextButton") end)
			if okB and isBtn and not galaxyOwned[d] and d.Name ~= GATE_NEW_BTN then
				local u = t:upper()
				if u:find("LINK KEY", 1, true) or u:find("LẤY LINK", 1, true)
					or u:find("GET KEY", 1, true) or u:find("LẤY KEY", 1, true) then
					v14CoverLinkBtn(d)
				end
			end
		end
	end
end

local function v14IsInside(o, ancestor)
	if not ancestor then return false end
	local p = o.Parent
	local guard = 0
	while p and guard < 40 do
		if p == ancestor then return true end
		p = p.Parent
		guard = guard + 1
	end
	return false
end

local function v14FloatLogos(g, asset)
	local resolved = pickAsset(asset)
	if not resolved then return end
	local okd, desc = pcall(function() return g:GetDescendants() end)
	if not okd or type(desc) ~= "table" then return end
	local bg = bgTarget[g]
	local win = nil
	if bg then win = windowAnchorOf(bg, viewportArea()) end
	for i = 1, #desc do
		local o = desc[i]
		local okI, isImg = pcall(function()
			return o:IsA("ImageLabel") or o:IsA("ImageButton")
		end)
		if okI and isImg and not galaxyOwned[o] and o ~= avatarTarget[g] and o ~= bg then
			local okS, sz, pos = pcall(function() return o.AbsoluteSize, o.AbsolutePosition end)
			if okS and sz and pos and sz.X >= 26 and sz.X <= 140 and math.abs(sz.X - sz.Y) <= 18 then
				if pos.X <= 260 and pos.Y <= 260 then
					local insideWin = win and v14IsInside(o, win)
					if not insideWin then
						if v14LogoWired[o] ~= resolved then
							v14LogoWired[o] = resolved
							pcall(function() warn("[aThuan] v14 avatar noi -> " .. o:GetFullName()) end)
							applyAvatar(o, resolved)
							pcall(function()
								o:GetPropertyChangedSignal("Image"):Connect(function()
									if o.Image ~= resolved then applyAvatar(o, resolved) end
								end)
							end)
						end
					end
				end
			end
		end
	end
end

task.spawn(function()
	while true do
		task.wait(0.5)
		pcall(function()
			local list = {}
			for _, g in ipairs(CoreGui:GetChildren()) do
				if g:IsA("ScreenGui") and not preexisting[g] and g ~= keyGate then list[#list + 1] = g end
			end
			local pg = LP and LP:FindFirstChild("PlayerGui")
			if pg then
				for _, g in ipairs(pg:GetChildren()) do
					if g:IsA("ScreenGui") and not preexisting[g] and g ~= keyGate then list[#list + 1] = g end
				end
			end
			for _, g in ipairs(list) do
				v14PatchGate(g)
				if avatarAsset2 then v14FloatLogos(g, avatarAsset2) end
			end
		end)
	end
end)
