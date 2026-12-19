--==============================================================
--  VENICE HUB · BLOX FRUITS · MOBILE EDITION
--  UI roxa neon · otimizada · minimizável
--  Re-execute para atualizar (limpa a versão anterior)
--==============================================================

local Players    = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS        = game:GetService("UserInputService")
local Tween      = game:GetService("TweenService")
local RS         = game:GetService("ReplicatedStorage")
local WS         = game:GetService("Workspace")
local Lighting   = game:GetService("Lighting")
local VIM        = game:GetService("VirtualInputManager")

local plr = Players.LocalPlayer

-- limpeza de execução anterior
if _G.VeniceBF then pcall(_G.VeniceBF.destroy) _G.VeniceBF = nil end
local oldGui = plr:FindFirstChild("PlayerGui") and plr.PlayerGui:FindFirstChild("VeniceHub")
if oldGui then oldGui:Destroy() end

local Remotes = RS:WaitForChild("Remotes", 15)
local CommF   = Remotes and Remotes:WaitForChild("CommF_", 15)

--==============================================================
-- CORE
--==============================================================
local Flags = {
	Speed = 32, Jump = 50, Radius = 30,
	AutoFarm = false, KillAura = false, AutoSkill = false,
	FastAttack = false, InfJump = false, NoClip = false,
	AutoHaki = false, AutoChest = false, FruitSniper = false,
	ESP = false, AntiAFK = false, FullBright = false,
}

local Conns = {}
local function bind(sig, fn)
	local c = sig:Connect(fn)
	table.insert(Conns, c)
	return c
end

local function char() return plr.Character end
local function root()
	local c = plr.Character
	return c and c:FindFirstChild("HumanoidRootPart")
end
local function hum()
	local c = plr.Character
	return c and c:FindFirstChildOfClass("Humanoid")
end
local function tp(pos, off)
	local r = root()
	if not r then return end
	r.CFrame = CFrame.new(pos + (off or Vector3.new(0, 3, 0)))
end
local function getTool()
	local c = plr.Character
	if not c then return end
	return c:FindFirstChildOfClass("Tool")
end
local function getData(v)
	local d = plr:FindFirstChild("Data")
	if not d then return 1 end
	local x = d:FindFirstChild(v)
	return x and x.Value or 1
end

local function applyStats()
	local h = hum()
	if not h then return end
	h.UseJumpPower = true
	h.WalkSpeed = Flags.Speed
	h.JumpPower = Flags.Jump
end

--==============================================================
-- GUI BASE
--==============================================================
local C = {
	bg     = Color3.fromRGB(11, 5, 20),
	bg2    = Color3.fromRGB(24, 12, 42),
	neon   = Color3.fromRGB(168, 62, 255),
	neon2  = Color3.fromRGB(214, 130, 255),
	text   = Color3.fromRGB(240, 231, 255),
	dim    = Color3.fromRGB(146, 126, 186),
	off    = Color3.fromRGB(46, 30, 72),
}

local function mk(class, props, parent)
	local o = Instance.new(class)
	for k, v in pairs(props) do o[k] = v end
	if parent then o.Parent = parent end
	return o
end

local gui = mk("ScreenGui", {
	Name = "VeniceHub",
	ResetOnSpawn = false,
	IgnoreGuiInset = true,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	DisplayOrder = 999,
})
gui.Parent = plr:WaitForChild("PlayerGui")

local scale = math.clamp(WS.CurrentCamera.ViewportSize.Y / 880, 0.7, 1)

local main = mk("Frame", {
	Size = UDim2.new(0, 300, 0, 440),
	Position = UDim2.new(1, -14, 0.5, 0),
	AnchorPoint = Vector2.new(1, 0.5),
	BackgroundColor3 = C.bg,
	BorderSizePixel = 0,
	ClipsDescendants = false,
}, gui)
mk("UICorner", { CornerRadius = UDim.new(0, 12) }, main)
mk("UIStroke", { Color = C.neon, Thickness = 1.5, Transparency = 0.15 }, main)

local glow = mk("Frame", {
	Size = UDim2.new(1, 10, 1, 10),
	Position = UDim2.new(0.5, 0, 0.5, 0),
	AnchorPoint = Vector2.new(0.5, 0.5),
	BackgroundColor3 = C.neon,
	BackgroundTransparency = 0.92,
	BorderSizePixel = 0,
	ZIndex = 0,
}, main)
mk("UICorner", { CornerRadius = UDim.new(0, 16) }, glow)

local uiScale = mk("UIScale", { Scale = scale }, main)

--==============================================================
-- NOTIFICAÇÃO
--==============================================================
local function notify(txt)
	local n = mk("TextLabel", {
		Size = UDim2.new(0, 260, 0, 32),
		Position = UDim2.new(0.5, 0, 0, -46),
		AnchorPoint = Vector2.new(0.5, 0),
		BackgroundColor3 = C.bg2,
		Text = "  " .. txt,
		TextColor3 = C.neon2,
		Font = Enum.Font.GothamBold,
		TextSize = 12,
		TextXAlignment = Enum.TextXAlignment.Left,
		BorderSizePixel = 0,
		ZIndex = 50,
	}, gui)
	mk("UICorner", { CornerRadius = UDim.new(0, 8) }, n)
	mk("UIStroke", { Color = C.neon, Thickness = 1, Transparency = 0.3 }, n)
	Tween:Create(n, TweenInfo.new(0.25), { Position = UDim2.new(0.5, 0, 0, 12) }):Play()
	task.delay(2.2, function()
		Tween:Create(n, TweenInfo.new(0.25), { Position = UDim2.new(0.5, 0, 0, -46) }):Play()
		task.wait(0.3)
		n:Destroy()
	end)
end

--==============================================================
-- HEADER
--==============================================================
local header = mk("Frame", {
	Size = UDim2.new(1, 0, 0, 46),
	BackgroundColor3 = C.bg2,
	BorderSizePixel = 0,
	ZIndex = 2,
}, main)
mk("UICorner", { CornerRadius = UDim.new(0, 12) }, header)
mk("Frame", {
	Size = UDim2.new(1, -20, 0, 1),
	Position = UDim2.new(0, 10, 1, -1),
	BackgroundColor3 = C.neon,
	BackgroundTransparency = 0.4,
	BorderSizePixel = 0,
}, header)

mk("TextLabel", {
	Size = UDim2.new(1, -100, 1, 0),
	Position = UDim2.new(0, 14, 0, 0),
	BackgroundTransparency = 1,
	Text = "VENICE HUB",
	TextColor3 = C.neon2,
	Font = Enum.Font.GothamBlack,
	TextSize = 15,
	TextXAlignment = Enum.TextXAlignment.Left,
}, header)
mk("TextLabel", {
	Size = UDim2.new(1, -100, 0, 14),
	Position = UDim2.new(0, 14, 0, 26),
	BackgroundTransparency = 1,
	Text = "blox fruits · mobile",
	TextColor3 = C.dim,
	Font = Enum.Font.Gotham,
	TextSize = 9,
	TextXAlignment = Enum.TextXAlignment.Left,
}, header)

local function headerBtn(txt, x, col, cb)
	local b = mk("TextButton", {
		Size = UDim2.new(0, 28, 0, 28),
		Position = UDim2.new(1, x, 0.5, -14),
		BackgroundColor3 = C.bg,
		Text = txt,
		TextColor3 = col,
		Font = Enum.Font.GothamBold,
		TextSize = 16,
		AutoButtonColor = false,
		BorderSizePixel = 0,
	}, header)
	mk("UICorner", { CornerRadius = UDim.new(0, 7) }, b)
	mk("UIStroke", { Color = col, Thickness = 1, Transparency = 0.45 }, b)
	b.MouseButton1Click:Connect(cb)
	return b
end

local mini
headerBtn("—", -66, C.neon2, function()
	main.Visible = false
	mini.Visible = true
end)
headerBtn("✕", -34, Color3.fromRGB(255, 92, 140), function()
	pcall(function() _G.VeniceBF.destroy() end)
end)

-- arrastar
do
	local startPos, dragPos
	header.InputBegan:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
			dragPos = i.Position
			startPos = main.Position
			local c1, c2
			c1 = UIS.InputChanged:Connect(function(m)
				if m.UserInputType == Enum.UserInputType.MouseMovement or m.UserInputType == Enum.UserInputType.Touch then
					local d = m.Position - dragPos
					main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
				end
			end)
			c2 = UIS.InputEnded:Connect(function(e)
				if e.UserInputType == Enum.UserInputType.MouseButton1 or e.UserInputType == Enum.UserInputType.Touch then
					c1:Disconnect(); c2:Disconnect()
				end
			end)
		end
	end)
end

--==============================================================
-- BOTÃO MINIMIZADO
--==============================================================
mini = mk("TextButton", {
	Size = UDim2.new(0, 50, 0, 50),
	Position = UDim2.new(1, -14, 0.5, 0),
	AnchorPoint = Vector2.new(1, 0.5),
	BackgroundColor3 = C.bg,
	Text = "V",
	TextColor3 = C.neon2,
	Font = Enum.Font.GothamBlack,
	TextSize = 20,
	AutoButtonColor = false,
	BorderSizePixel = 0,
	Visible = false,
	ZIndex = 5,
}, gui)
mk("UICorner", { CornerRadius = UDim.new(1, 0) }, mini)
mk("UIStroke", { Color = C.neon, Thickness = 1.5, Transparency = 0.1 }, mini)
mini.MouseButton1Click:Connect(function()
	mini.Visible = false
	main.Visible = true
end)

--==============================================================
-- CORPO / SCROLL
--==============================================================
local body = mk("ScrollingFrame", {
	Size = UDim2.new(1, 0, 1, -76),
	Position = UDim2.new(0, 0, 0, 46),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	ScrollBarThickness = 3,
	ScrollBarImageColor3 = C.neon,
	CanvasSize = UDim2.new(0, 0, 0, 0),
	AutomaticCanvasSize = Enum.AutomaticSize.Y,
	ScrollingDirection = Enum.ScrollingDirection.Y,
	ZIndex = 2,
}, main)
mk("UIPadding", { PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8), PaddingTop = UDim.new(0, 6), PaddingBottom = UDim.new(0, 10) }, body)
mk("UIListLayout", { Padding = UDim.new(0, 5), SortOrder = Enum.SortOrder.LayoutOrder }, body)

local function row(h)
	return mk("Frame", {
		Size = UDim2.new(1, 0, 0, h or 30),
		BackgroundColor3 = C.bg2,
		BackgroundTransparency = 0.35,
		BorderSizePixel = 0,
		LayoutOrder = 0,
	}, body)
end

local function section(txt)
	mk("TextLabel", {
		Size = UDim2.new(1, 0, 0, 22),
		BackgroundTransparency = 1,
		Text = txt:upper(),
		TextColor3 = C.neon2,
		Font = Enum.Font.GothamBold,
		TextSize = 10,
		TextXAlignment = Enum.TextXAlignment.Left,
		LayoutOrder = 0,
	}, body)
end

local function addToggle(name, key, cb)
	local r = row(30)
	mk("UICorner", { CornerRadius = UDim.new(0, 6) }, r)
	mk("TextLabel", {
		Size = UDim2.new(1, -60, 1, 0),
		Position = UDim2.new(0, 10, 0, 0),
		BackgroundTransparency = 1,
		Text = name,
		TextColor3 = C.text,
		Font = Enum.Font.GothamMedium,
		TextSize = 12,
		TextXAlignment = Enum.TextXAlignment.Left,
	}, r)
	local sw = mk("Frame", {
		Size = UDim2.new(0, 36, 0, 18),
		Position = UDim2.new(1, -46, 0.5, -9),
		BackgroundColor3 = C.off,
		BorderSizePixel = 0,
	}, r)
	mk("UICorner", { CornerRadius = UDim.new(1, 0) }, sw)
	local knob = mk("Frame", {
		Size = UDim2.new(0, 14, 0, 14),
		Position = UDim2.new(0, 2, 0.5, -7),
		BackgroundColor3 = C.dim,
		BorderSizePixel = 0,
	}, sw)
	mk("UICorner", { CornerRadius = UDim.new(1, 0) }, knob)

	local on = false
	local function set(v)
		on = v
		Flags[key] = v
		Tween:Create(sw, TweenInfo.new(0.15), { BackgroundColor3 = v and C.neon or C.off }):Play()
		Tween:Create(knob, TweenInfo.new(0.15), {
			Position = v and UDim2.new(1, -16, 0.5, -7) or UDim2.new(0, 2, 0.5, -7),
			BackgroundColor3 = v and Color3.fromRGB(255, 255, 255) or C.dim,
		}):Play()
		if cb then pcall(cb, v) end
	end
	local hit = mk("TextButton", { Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, Text = "" }, r)
	hit.MouseButton1Click:Connect(function() set(not on) end)
	return set
end

local function addSlider(name, key, min, max)
	local r = row(44)
	mk("UICorner", { CornerRadius = UDim.new(0, 6) }, r)
	mk("TextLabel", {
		Size = UDim2.new(1, -70, 0, 18),
		Position = UDim2.new(0, 10, 0, 4),
		BackgroundTransparency = 1,
		Text = name,
		TextColor3 = C.text,
		Font = Enum.Font.GothamMedium,
		TextSize = 12,
		TextXAlignment = Enum.TextXAlignment.Left,
	}, r)
	local val = mk("TextLabel", {
		Size = UDim2.new(0, 52, 0, 18),
		Position = UDim2.new(1, -60, 0, 4),
		BackgroundTransparency = 1,
		Text = tostring(Flags[key]),
		TextColor3 = C.neon2,
		Font = Enum.Font.GothamBold,
		TextSize = 12,
		TextXAlignment = Enum.TextXAlignment.Right,
	}, r)
	local bar = mk("TextButton", {
		Size = UDim2.new(1, -20, 0, 8),
		Position = UDim2.new(0, 10, 0, 28),
		BackgroundColor3 = Color3.fromRGB(40, 26, 62),
		Text = "",
		AutoButtonColor = false,
		BorderSizePixel = 0,
	}, r)
	mk("UICorner", { CornerRadius = UDim.new(1, 0) }, bar)
	local fill = mk("Frame", { Size = UDim2.new(0, 0, 1, 0), BackgroundColor3 = C.neon, BorderSizePixel = 0 }, bar)
	mk("UICorner", { CornerRadius = UDim.new(1, 0) }, fill)

	local dragging = false
	local function setFromX(x)
		local rel = math.clamp((x - bar.AbsolutePosition.X) / math.max(bar.AbsoluteSize.X, 1), 0, 1)
		local v = math.floor(min + (max - min) * rel + 0.5)
		Flags[key] = v
		val.Text = tostring(v)
		fill.Size = UDim2.new(rel, 0, 1, 0)
		if key == "Speed" or key == "Jump" then applyStats() end
	end
	bar.InputBegan:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			setFromX(i.Position.X)
		end
	end)
	bind(UIS.InputChanged, function(i)
		if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
			setFromX(i.Position.X)
		end
	end)
	bind(UIS.InputEnded, function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
			dragging = false
		end
	end)

	local rel0 = (Flags[key] - min) / (max - min)
	fill.Size = UDim2.new(rel0, 0, 1, 0)
end

local function addButton(name, cb)
	local b = mk("TextButton", {
		Size = UDim2.new(1, 0, 0, 28),
		BackgroundColor3 = C.bg2,
		BackgroundTransparency = 0.35,
		Text = name,
		TextColor3 = C.text,
		Font = Enum.Font.GothamMedium,
		TextSize = 12,
		AutoButtonColor = false,
		BorderSizePixel = 0,
	}, body)
	mk("UICorner", { CornerRadius = UDim.new(0, 6) }, b)
	mk("UIStroke", { Color = C.neon, Thickness = 1, Transparency = 0.65 }, b)
	b.MouseButton1Click:Connect(function() pcall(cb) end)
	return b
end

--==============================================================
-- COMBATE
--==============================================================
local function mobsIn(radius, onlyName)
	local list = {}
	local r = root()
	if not r then return list end
	local folder = WS:FindFirstChild("Enemies")
	if not folder then return list end
	for _, m in ipairs(folder:GetChildren()) do
		local hrp = m:FindFirstChild("HumanoidRootPart")
		local h = m:FindFirstChildOfClass("Humanoid")
		if hrp and h and h.Health > 0 and (not onlyName or m.Name == onlyName) then
			if (hrp.Position - r.Position).Magnitude <= radius then
				table.insert(list, m)
			end
		end
	end
	return list
end

local function attack(radius, onlyName)
	local t = getTool()
	if not t then return end
	if #mobsIn(radius, onlyName) == 0 then return end
	pcall(function() t:Activate() end)
	if Flags.FastAttack then
		local cd = t:FindFirstChild("Cooldown")
		if cd then pcall(function() cd.Value = 0 end) end
	end
end

local function fireSkills()
	local bp = plr:FindFirstChild("Backpack")
	if not bp then return end
	for _, k in ipairs({ "Z", "X", "C", "V", "F" }) do
		local t = bp:FindFirstChild(k)
		if t then pcall(function() t:Activate() end) end
	end
end

local function bringMobs()
	local r = root()
	if not r then return end
	for _, m in ipairs(mobsIn(Flags.Radius * 2.5)) do
		local hrp = m:FindFirstChild("HumanoidRootPart")
		if hrp then
			hrp.CFrame = r.CFrame * CFrame.new(math.random(-7, 7), 3, math.random(-7, 7))
		end
	end
end

--==============================================================
-- QUESTS / AUTO FARM
--==============================================================
local QuestFallback = {
	{ 1, "Bandit" }, { 10, "Monkey" }, { 20, "Rebel Soldier" },
	{ 30, "Bloxxer" }, { 40, "Brute" }, { 55, "Pirate" },
	{ 70, "Vice Admiral" }, { 85, "Galley Captain" }, { 100, "Galley Pirate" },
	{ 120, "Military Soldier" }, { 140, "Diamond Pirate" }, { 160, "Fajita Warrior" },
	{ 175, "Mercenary" }, { 190, "Snow Bandit" }, { 210, "Snowman" },
	{ 230, "Frost Guard" }, { 250, "Polar Bear" },
}

local QuestData = QuestFallback

local function refreshQuestData()
	pcall(function()
		local ok, res = pcall(function() return CommF:InvokeServer("Get Quests") end)
		if ok and type(res) == "table" then
			local built = {}
			for k, v in pairs(res) do
				if type(v) == "table" and v.Level then
					table.insert(built, { v.Level, k })
				elseif type(k) == "number" and type(v) == "string" then
					table.insert(built, { k, v })
				end
			end
			if #built > 5 then
				table.sort(built, function(a, b) return a[1] < b[1] end)
				QuestData = built
			end
		end
	end)
end

local function pickQuest()
	local lvl = getData("Level")
	local best
	for _, q in ipairs(QuestData) do
		if q[1] <= lvl then best = q end
	end
	return best
end

local function findGiver(name)
	local folder = WS:FindFirstChild("Enemies")
	for _, d in ipairs(WS:GetDescendants()) do
		if d:IsA("Model") and d.Name == name and d:FindFirstChildOfClass("Humanoid") and d:FindFirstChild("HumanoidRootPart") then
			if not (folder and d:IsDescendantOf(folder)) then
				return d
			end
		end
	end
end

local function startQuest(name, level)
	local ok, res = pcall(function() return CommF:InvokeServer("StartQuest", name, level) end)
	return ok and res ~= false and res ~= nil
end

--==============================================================
-- FEATURES
--==============================================================
local highlights = {}
local function setESP(v)
	Flags.ESP = v
	for model, h in pairs(highlights) do
		pcall(function() h:Destroy() end)
		highlights[model] = nil
	end
	if not v then return end
	for _, p in ipairs(Players:GetPlayers()) do
		if p ~= plr and p.Character then
			local h = Instance.new("Highlight")
			h.FillColor = C.neon
			h.OutlineColor = C.neon2
			h.FillTransparency = 0.65
			h.Parent = p.Character
			highlights[p.Character] = h
		end
	end
end

local oldLight = { Lighting.Brightness, Lighting.ClockTime, Lighting.FogEnd }
local function setBright(v)
	Flags.FullBright = v
	if v then
		Lighting.Brightness = 3
		Lighting.ClockTime = 14
		Lighting.FogEnd = 100000
	else
		Lighting.Brightness = oldLight[1]
		Lighting.ClockTime = oldLight[2]
		Lighting.FogEnd = oldLight[3]
	end
end

local function collectChests()
	local r = root()
	if not r then return end
	for _, d in ipairs(WS:GetDescendants()) do
		if (d:IsA("Model") or d:IsA("BasePart")) and string.find(d.Name, "Chest") then
			local part = d:FindFirstChild("HumanoidRootPart") or d:FindFirstChildWhichIsA("BasePart")
			local cd = d:FindFirstChildOfClass("ClickDetector")
			local pp = d:FindFirstChildOfClass("ProximityPrompt")
			if part and (cd or pp) then
				r.CFrame = part.CFrame * CFrame.new(0, 4, 0)
				task.wait(0.15)
				if cd then pcall(function() fireclickdetector(cd) end) end
				if pp then pcall(function() pp:InputHoldBegin() task.wait(0.15) pp:InputHoldEnd() end) end
				task.wait(0.1)
			end
		end
	end
end

local function buyFruits()
	local ok, stock = pcall(function() return CommF:InvokeServer("GetFruitStock") end)
	if not ok or type(stock) ~= "table" then return end
	local money = getData("Beli")
	for _, f in pairs(stock) do
		local name = f.Name or f[1]
		local price = f.Price or f[2]
		if type(name) == "string" and type(price) == "number" and money >= price then
			pcall(function() CommF:InvokeServer("BuyFruit", name) end)
			notify("Comprado: " .. name)
			task.wait(1)
		end
	end
end

local function goIsland(name)
	local ok = pcall(function() CommF:InvokeServer("Teleport", name) end)
	notify(ok and ("TP: " .. name) or ("Falhou: " .. name))
end

--==============================================================
-- LOOPS
--==============================================================
local atkAcc = 0
bind(RunService.Heartbeat, function(dt)
	atkAcc = atkAcc + dt
	local interval = Flags.FastAttack and 0.08 or 0.18
	if atkAcc < interval then return end
	atkAcc = 0
	if Flags.KillAura then attack(Flags.Radius) end
	if Flags.AutoSkill then fireSkills() end
end)

bind(RunService.Stepped, function()
	if not Flags.NoClip then return end
	local c = plr.Character
	if not c then return end
	for _, p in ipairs(c:GetDescendants()) do
		if p:IsA("BasePart") and p.CanCollide then p.CanCollide = false end
	end
end)

bind(UIS.JumpRequest, function()
	if not Flags.InfJump then return end
	local h = hum()
	if h then h:ChangeState(Enum.HumanoidStateType.Jumping) end
end)

bind(plr.CharacterAdded, function()
	task.wait(1)
	applyStats()
end)

task.spawn(function()
	while task.wait(1) do
		if Flags.ESP then
			for _, p in ipairs(c:GetDescendants()) do
		if p:IsA("BasePart") and p.CanCollide then p.CanCollide = false end
	end
end)

bind(UIS.JumpRequest, function()
	if not Flags.InfJump then return end
	local h = hum()
	if h then h:ChangeState(Enum.HumanoidStateType.Jumping) end
end)

bind(plr.CharacterAdded, function()
	task.wait(1)
	applyStats()
end)

task.spawn(function()
	while task.wait(1) do
		if Flags.ESP then
			for _, p in ipairs(Players:GetPlayers()) do
				if p ~= plr and p.Character and not highlights[p.Character] then
					local h = Instance.new("Highlight")
					h.FillColor = C.neon
					h.OutlineColor = C.neon2
					h.FillTransparency = 0.65
					h.Parent = p.Character
					highlights[p.Character] = h
				end
			end
		end
	end
end)

task.spawn(function()
	while task.wait(3) do
		if Flags.AutoHaki then
			pcall(function() CommF:InvokeServer("Buso") end)
			pcall(function() CommF:InvokeServer("Ken") end)
		end
	end
end)

task.spawn(function()
	while task.wait(60) do
		if Flags.AntiAFK then
			pcall(function()
				VIM:SendKeyEvent(true, Enum.KeyCode.W, false, game)
				task.wait(0.1)
				VIM:SendKeyEvent(false, Enum.KeyCode.W, false, game)
			end)
		end
	end
end)

task.spawn(function()
	while task.wait(0.6) do
		if Flags.AutoChest then collectChests() end
	end
end)

task.spawn(function()
	while task.wait(6) do
		if Flags.FruitSniper then buyFruits() end
	end
end)

-- AUTO FARM
task.spawn(function()
	refreshQuestData()
	local active
	while task.wait(0.12) do
		if not Flags.AutoFarm then
			active = nil
			task.wait(0.4)
		else
			local q = pickQuest()
			if q then
				local qname, qlvl = q[1], q[2]
				if active ~= qname then
					local giver = findGiver(qname)
					if giver then
						tp(giver.HumanoidRootPart.Position)
						task.wait(0.5)
						if startQuest(qname, qlvl) then
							active = qname
						else
							task.wait(0.5)
						end
					end
				end

				local list = mobsIn(Flags.Radius, qname)
				if #list > 0 then
					tp(list[1].HumanoidRootPart.Position)
					attack(Flags.Radius, qname)
					local ok, done = pcall(function() return CommF:InvokeServer("CompleteQuest") end)
					if ok and done then active = nil end
				else
					local folder = WS:FindFirstChild("Enemies")
					if folder then
						for _, m in ipairs(folder:GetChildren()) do
							if m.Name == qname and m:FindFirstChild("HumanoidRootPart") then
								tp(m.HumanoidRootPart.Position)
								break
							end
						end
					end
				end
			end
		end
	end
end)

--==============================================================
-- MENU
--==============================================================
section("Farm")
addToggle("Auto Farm (auto quest)", "AutoFarm", function(v)
	if v then
		refreshQuestData()
		notify("Auto farm ON")
	else
		notify("Auto farm OFF")
	end
end)
addToggle("Kill Aura", "KillAura", function(v) notify(v and "Kill aura ON" or "Kill aura OFF") end)
addToggle("Auto Skill (Z X C V F)", "AutoSkill")
addToggle("Fast Attack", "FastAttack")
addButton("Bring Mobs", bringMobs)
addSlider("Raio de ataque", "Radius", 8, 120)

section("Movimento")
addSlider("Speed", "Speed", 16, 220)
addSlider("Jump", "Jump", 50, 300)
addToggle("Infinite Jump", "InfJump")
addToggle("No Clip", "NoClip")
addToggle("Full Bright", "FullBright", setBright)
addToggle("Anti AFK", "AntiAFK")

section("Extra")
addToggle("ESP Jogadores", "ESP", setESP)
addToggle("Auto Haki (Buso/Ken)", "AutoHaki")
addToggle("Auto Chest", "AutoChest")
addToggle("Fruit Sniper", "FruitSniper")

section("Teleportes")
local islands = {
	"Starter Island", "Jungle", "Pirate Village", "Desert", "Snow Island",
	"Marine Fortress", "Sky Island", "Fountain City", "Colosseum", "Prison",
	"Magma Village", "Underwater City", "Kingdom of Rose", "Green Zone",
	"Graveyard", "Snow Mountain", "Cursed Ship", "Ice Castle", "Forgotten Island",
}
for _, isl in ipairs(islands) do
	addButton("» " .. isl, function() goIsland(isl) end)
end

section("Conta")
addButton("Reset Character", function()
	local c = plr.Character
	if c then
		local h = c:FindFirstChildOfClass("Humanoid")
		if h then h.Health = 0 end
	end
end)
addButton("Servidor: " .. game.JobId:sub(1, 8), function() end)

--==============================================================
-- RODAPÉ
--==============================================================
mk("TextLabel", {
	Size = UDim2.new(1, 0, 0, 20),
	Position = UDim2.new(0, 0, 1, -22),
	BackgroundTransparency = 1,
	Text = "venice hub · v1.0 · mobile",
	TextColor3 = C.dim,
	Font = Enum.Font.Gotham,
	TextSize = 9,
}, main)

--==============================================================
-- INIT / DESTROY
--==============================================================
applyStats()

local function destroy()
	for _, c in ipairs(Conns) do pcall(function() c:Disconnect() end) end
	for _, h in pairs(highlights) do pcall(function() h:Destroy() end) end
	if Flags.FullBright then pcall(function() setBright(false) end) end
	pcall(function() gui:Destroy() end)
	_G.VeniceBF = nil
end
_G.VeniceBF = { destroy = destroy }

notify("Venice Hub carregado")
```
