-- TDFx (LocalScript)  StarterPlayer > StarterPlayerScripts
-- 負責：角色待機 / 攻擊動作、攻擊特效、傷害數字、波次與 BOSS 橫幅
-- 這些都只在玩家自己的電腦上播放，不會增加伺服器負擔。

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Debris = game:GetService("Debris")

local player = Players.LocalPlayer
local camera = workspace.CurrentCamera
local remotes = ReplicatedStorage:WaitForChild("TDRemotes")
local Fx = remotes:WaitForChild("Fx")
local arenas = workspace:WaitForChild("Arenas")

local fxFolder = Instance.new("Folder")
fxFolder.Name = "LocalFx"
fxFolder.Parent = workspace

----------------------------------------------------------------
-- 角色動作
----------------------------------------------------------------
local units = {} -- [model] = { root, body, neck, rs, ls, base, phase, attackAt, weapon }

local function register(model)
	local root = model:WaitForChild("Root", 5)
	if not root then return end
	units[model] = {
		root = root,
		body = root:WaitForChild("Body", 5),
		neck = root:FindFirstChild("Neck"),
		rs = root:FindFirstChild("RShoulder"),
		ls = root:FindFirstChild("LShoulder"),
		base = root.CFrame,
		phase = math.random() * math.pi * 2,
		attackAt = -10,
		anim = model:GetAttribute("Anim") or "Swing",
	}
end

-- 戰場的角色都放在 workspace.Arenas.<id>.Units 底下
local function isUnit(m)
	return m:IsA("Model") and m.Parent and m.Parent.Name == "Units"
end
for _, m in ipairs(arenas:GetDescendants()) do
	if isUnit(m) then task.spawn(register, m) end
end
arenas.DescendantAdded:Connect(function(m)
	if isUnit(m) then task.spawn(register, m) end
end)
arenas.DescendantRemoving:Connect(function(m) units[m] = nil end)

local ATTACK_TIME = 0.35

RunService.Stepped:Connect(function(t)
	local camPos = camera.CFrame.Position
	for model, u in pairs(units) do
		if not model.Parent or not u.body then
			continue
		end
		-- 太遠或不在畫面上的角色不播放動作，省效能
		local pos = u.base.Position
		if (pos - camPos).Magnitude > 150 then
			continue
		end
		local _, onScreen = camera:WorldToViewportPoint(pos + Vector3.new(0, 3, 0))
		if not onScreen and t - u.attackAt > ATTACK_TIME then
			continue
		end
		local bob = math.sin(t * 2.2 + u.phase)
		local body = CFrame.new(0, bob * 0.1, 0)
		local neck = CFrame.Angles(0, 0, math.sin(t * 1.3 + u.phase) * 0.06)
		local rs = CFrame.Angles(bob * 0.08, 0, 0)
		local ls = CFrame.Angles(-bob * 0.08, 0, 0)

		local a = (t - u.attackAt) / ATTACK_TIME
		if a >= 0 and a <= 1 then
			local k = math.sin(a * math.pi) -- 0 → 1 → 0
			if u.anim == "Aim" then
				ls = CFrame.Angles(math.rad(85) * k, 0, 0)
				rs = CFrame.Angles(math.rad(80) * k, 0, math.rad(20) * k)
				body = body * CFrame.new(0, 0, 0.25 * k)
			elseif u.anim == "Cast" then
				rs = CFrame.Angles(math.rad(120) * k, 0, 0)
				ls = CFrame.Angles(math.rad(40) * k, 0, math.rad(25) * k)
				body = body * CFrame.Angles(math.rad(-8) * k, 0, 0) * CFrame.new(0, 0.25 * k, 0)
			elseif u.anim == "Punch" then
				local left = a > 0.5
				rs = CFrame.Angles(math.rad(left and 0 or 95) * k, 0, 0)
				ls = CFrame.Angles(math.rad(left and 95 or 0) * k, 0, 0)
				body = body * CFrame.new(0, 0, -0.5 * k) * CFrame.Angles(0, math.rad(left and -15 or 15) * k, 0)
			elseif u.anim == "Swing" then
				rs = CFrame.Angles(math.rad(150) * k - math.rad(60) * a, 0, math.rad(-20) * k)
				body = body * CFrame.new(0, 0, -0.4 * k) * CFrame.Angles(0, math.rad(-20) * k, 0)
			else -- Idle（招財商人）：開心地揮手
				rs = CFrame.Angles(0, 0, math.rad(-120) * k)
			end
		end
		u.body.Transform = body
		if u.neck then u.neck.Transform = neck end
		if u.rs then u.rs.Transform = rs end
		if u.ls then u.ls.Transform = ls end
	end
end)

----------------------------------------------------------------
-- 特效
----------------------------------------------------------------
local function fxPart(props, life)
	local p = Instance.new("Part")
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.CastShadow = false
	p.Material = Enum.Material.Neon
	for k, v in pairs(props) do p[k] = v end
	p.Parent = fxFolder
	Debris:AddItem(p, life)
	return p
end

local function fadeOut(p, time, extra)
	local goal = { Transparency = 1 }
	if extra then for k, v in pairs(extra) do goal[k] = v end end
	TweenService:Create(p, TweenInfo.new(time, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), goal):Play()
end

local function beam(from, to, color, width, life)
	local dist = (to - from).Magnitude
	local p = fxPart({
		Size = Vector3.new(width, width, dist),
		CFrame = CFrame.lookAt(from, to) * CFrame.new(0, 0, -dist / 2),
		Color = color,
	}, life or 0.25)
	fadeOut(p, life or 0.25, { Size = Vector3.new(width * 0.2, width * 0.2, dist) })
end

local function burst(pos, radius, color)
	local p = fxPart({
		Shape = Enum.PartType.Ball,
		Size = Vector3.new(1, 1, 1),
		Position = pos,
		Color = color,
		Transparency = 0.3,
	}, 0.4)
	fadeOut(p, 0.35, { Size = Vector3.new(radius * 2, radius * 2, radius * 2) })
	-- 地面衝擊圈
	local ring = fxPart({
		Shape = Enum.PartType.Cylinder,
		Size = Vector3.new(0.2, 1, 1),
		CFrame = CFrame.new(pos.X, 0.3, pos.Z) * CFrame.Angles(0, 0, math.rad(90)),
		Color = color,
		Transparency = 0.2,
	}, 0.5)
	fadeOut(ring, 0.45, { Size = Vector3.new(0.2, radius * 2.4, radius * 2.4) })
end

local function slash(pos, color)
	local base = CFrame.new(pos) * CFrame.Angles(0, math.random() * math.pi, math.rad(math.random(-35, 35)))
	for i = -1, 1 do
		local p = fxPart({
			Size = Vector3.new(0.25, 0.25, 7 - math.abs(i) * 2),
			CFrame = base * CFrame.new(0, i * 0.5, 0) * CFrame.Angles(0, math.rad(i * 15), 0),
			Color = color,
		}, 0.25)
		fadeOut(p, 0.22)
	end
end

local function lightning(pos, radius, color)
	local points = { pos + Vector3.new(math.random(-4, 4), 45, math.random(-4, 4)) }
	for i = 1, 5 do
		local tt = i / 6
		local p = points[1]:Lerp(pos, tt) + Vector3.new(math.random(-3, 3), 0, math.random(-3, 3))
		table.insert(points, p)
	end
	table.insert(points, pos)
	for i = 1, #points - 1 do
		beam(points[i], points[i + 1], color, 0.9, 0.3)
	end
	burst(pos, radius, color)
end

local function floatingText(pos, text, color)
	local anchor = fxPart({ Size = Vector3.new(0.1, 0.1, 0.1), Position = pos, Transparency = 1 }, 1.2)
	local bb = Instance.new("BillboardGui")
	bb.Size = UDim2.fromOffset(120, 40)
	bb.AlwaysOnTop = true
	bb.MaxDistance = 150
	bb.Parent = anchor
	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.Text = text
	label.TextColor3 = color
	label.TextStrokeTransparency = 0
	label.Font = Enum.Font.FredokaOne
	label.TextScaled = true
	label.Parent = bb
	TweenService:Create(bb, TweenInfo.new(1.1), { StudsOffset = Vector3.new(0, 3, 0) }):Play()
	TweenService:Create(label, TweenInfo.new(1.1, Enum.EasingStyle.Quad, Enum.EasingDirection.In),
		{ TextTransparency = 1, TextStrokeTransparency = 1 }):Play()
end

----------------------------------------------------------------
-- 橫幅（波次開始 / BOSS / 勝利 / 失敗）
----------------------------------------------------------------
local bannerGui = Instance.new("ScreenGui")
bannerGui.Name = "TDBanner"
bannerGui.ResetOnSpawn = false
bannerGui.DisplayOrder = 20
bannerGui.Parent = player:WaitForChild("PlayerGui")

local BANNER_COLORS = {
	Wave = Color3.fromRGB(90, 160, 255),
	Boss = Color3.fromRGB(230, 40, 60),
	Victory = Color3.fromRGB(255, 200, 40),
	Defeat = Color3.fromRGB(90, 90, 110),
}

local function showBanner(text, kind)
	local color = BANNER_COLORS[kind] or BANNER_COLORS.Wave
	local strip = Instance.new("Frame")
	strip.AnchorPoint = Vector2.new(0.5, 0.5)
	strip.Position = UDim2.fromScale(-0.5, 0.35)
	strip.Size = UDim2.new(1.2, 0, 0, kind == "Wave" and 80 or 120)
	strip.BackgroundColor3 = color
	strip.BackgroundTransparency = 0.15
	strip.BorderSizePixel = 0
	strip.Rotation = -3
	strip.Parent = bannerGui
	local grad = Instance.new("UIGradient")
	grad.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.2, 0),
		NumberSequenceKeypoint.new(0.8, 0), NumberSequenceKeypoint.new(1, 1),
	})
	grad.Parent = strip
	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.Font = Enum.Font.FredokaOne
	label.Text = text
	label.TextScaled = true
	label.TextColor3 = Color3.new(1, 1, 1)
	label.TextStrokeTransparency = 0
	label.Parent = strip
	local pad = Instance.new("UIPadding")
	pad.PaddingTop = UDim.new(0, 12)
	pad.PaddingBottom = UDim.new(0, 12)
	pad.Parent = label

	local inTween = TweenService:Create(strip, TweenInfo.new(0.4, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
		{ Position = UDim2.fromScale(0.5, 0.35) })
	inTween:Play()
	if kind == "Boss" then
		-- 畫面紅光閃爍
		local flash = Instance.new("Frame")
		flash.Size = UDim2.fromScale(1, 1)
		flash.BackgroundColor3 = Color3.fromRGB(255, 0, 30)
		flash.BackgroundTransparency = 1
		flash.BorderSizePixel = 0
		flash.ZIndex = 0
		flash.Parent = bannerGui
		local blink = TweenService:Create(flash, TweenInfo.new(0.25, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, 5, true),
			{ BackgroundTransparency = 0.7 })
		blink:Play()
		Debris:AddItem(flash, 3)
	end
	task.delay(kind == "Wave" and 1.6 or 2.8, function()
		TweenService:Create(strip, TweenInfo.new(0.35, Enum.EasingStyle.Quad, Enum.EasingDirection.In),
			{ Position = UDim2.fromScale(1.6, 0.35) }):Play()
		Debris:AddItem(strip, 0.5)
	end)
end

-- 基地被打到：畫面紅框閃一下 + 鏡頭小震動
local function baseHit()
	local flash = Instance.new("Frame")
	flash.Size = UDim2.fromScale(1, 1)
	flash.BackgroundTransparency = 1
	flash.BorderSizePixel = 0
	flash.Parent = bannerGui
	local stroke = Instance.new("UIStroke")
	stroke.Color = Color3.fromRGB(255, 30, 50)
	stroke.Thickness = 18
	stroke.Transparency = 0.2
	stroke.Parent = flash
	TweenService:Create(stroke, TweenInfo.new(0.5), { Transparency = 1 }):Play()
	Debris:AddItem(flash, 0.6)
	local start = os.clock()
	local conn
	conn = RunService.RenderStepped:Connect(function()
		local t = os.clock() - start
		if t > 0.25 then
			conn:Disconnect()
			return
		end
		local s = (0.25 - t) * 1.2
		camera.CFrame *= CFrame.new(math.random(-10, 10) / 100 * s, math.random(-10, 10) / 100 * s, 0)
	end)
end

----------------------------------------------------------------
-- 伺服器事件
----------------------------------------------------------------
Fx.OnClientEvent:Connect(function(kind, ...)
	if kind == "Attack" then
		local model, effect, hitPos, color, radius = ...
		local u = model and units[model]
		if u then
			-- 轉身面向敵人（只在本機轉，不經過伺服器）
			local p = u.base.Position
			u.base = CFrame.lookAt(p, Vector3.new(hitPos.X, p.Y, hitPos.Z))
			u.root.CFrame = u.base
			u.attackAt = workspace.DistributedGameTime
		end
		local from = (u and u.root.Position or hitPos) + Vector3.new(0, 3, 0)
		if (hitPos - camera.CFrame.Position).Magnitude > 160 then
			return -- 太遠就不畫特效
		end
		if effect == "Slash" then
			slash(hitPos, color)
		elseif effect == "Beam" then
			beam(from, hitPos, color, 0.35, 0.2)
		elseif effect == "Burst" then
			beam(from, hitPos, color, 0.5, 0.2)
			burst(hitPos, radius, color)
		elseif effect == "Lightning" then
			lightning(hitPos, radius, color)
		end
	elseif kind == "Burst" then
		local pos, radius, color = ...
		burst(pos, radius, color)
	elseif kind == "Text" then
		local pos, text, color = ...
		floatingText(pos, text, color)
	elseif kind == "Banner" then
		showBanner(...)
	elseif kind == "BaseHit" then
		local pos, dmg = ...
		baseHit()
		floatingText(pos + Vector3.new(0, 8, 0), "-" .. tostring(dmg), Color3.fromRGB(255, 60, 60))
	end
end)
