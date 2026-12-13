-- TDUI (ModuleScript)  ReplicatedStorage
-- 玩家端共用的介面工具：配色、按鈕、視窗、通知、頭像、存檔同步
-- 只給 LocalScript 使用

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local Debris = game:GetService("Debris")

local Config = require(ReplicatedStorage:WaitForChild("TDConfig"))
local TDModels = require(ReplicatedStorage:WaitForChild("TDModels"))

local TDUI = {}
local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local C = Color3.fromRGB

TDUI.Font = Enum.Font.FredokaOne
TDUI.Theme = {
	Bg = C(28, 24, 44),
	Panel = C(40, 34, 62),
	Card = C(55, 47, 84),
	Light = C(240, 235, 255),
	Dim = C(170, 160, 195),
	Pink = C(255, 110, 170),
	Blue = C(90, 150, 255),
	Green = C(80, 200, 120),
	Red = C(235, 70, 80),
	Gold = C(255, 205, 60),
	Cyan = C(60, 225, 220),
}
local T = TDUI.Theme

----------------------------------------------------------------
-- 基本工具
----------------------------------------------------------------
function TDUI.new(className, props, parent)
	local o = Instance.new(className)
	if props then
		for k, v in pairs(props) do o[k] = v end
	end
	if parent then o.Parent = parent end
	return o
end
local new = TDUI.new

function TDUI.corner(o, r)
	return new("UICorner", { CornerRadius = UDim.new(0, r or 10) }, o)
end

function TDUI.stroke(o, color, thickness, transparency)
	return new("UIStroke", {
		Color = color or C(255, 255, 255), Thickness = thickness or 2, Transparency = transparency or 0,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
	}, o)
end

function TDUI.gradient(o, c1, c2, rotation)
	return new("UIGradient", { Color = ColorSequence.new(c1, c2), Rotation = rotation or 90 }, o)
end

function TDUI.tween(o, time, goal, style, dir)
	local t = TweenService:Create(o, TweenInfo.new(time, style or Enum.EasingStyle.Quad, dir or Enum.EasingDirection.Out), goal)
	t:Play()
	return t
end

function TDUI.lighter(c, k)
	return c:Lerp(Color3.new(1, 1, 1), k or 0.25)
end

function TDUI.darker(c, k)
	return c:Lerp(Color3.new(0, 0, 0), k or 0.35)
end

function TDUI.label(parent, props)
	local l = new("TextLabel", {
		BackgroundTransparency = 1, Font = TDUI.Font, TextColor3 = T.Light, TextScaled = true,
		TextStrokeTransparency = 0.6, Size = UDim2.new(1, 0, 0, 24),
	})
	for k, v in pairs(props or {}) do l[k] = v end
	l.Parent = parent
	return l
end

-- 漂亮的按鈕：漸層、外框、按下會縮一下
function TDUI.button(parent, props, onClick)
	props = props or {}
	local color = props.Color or T.Blue
	local b = new("TextButton", {
		AutoButtonColor = false, BackgroundColor3 = color, BorderSizePixel = 0,
		Font = TDUI.Font, Text = props.Text or "", TextColor3 = C(255, 255, 255), TextScaled = true,
		TextStrokeTransparency = 0.5, Size = props.Size or UDim2.fromOffset(120, 40),
		Position = props.Position or UDim2.new(), AnchorPoint = props.AnchorPoint or Vector2.zero,
		ZIndex = props.ZIndex or 1, LayoutOrder = props.LayoutOrder or 0, Name = props.Name or "Button",
	}, parent)
	TDUI.corner(b, props.Radius or 10)
	TDUI.gradient(b, TDUI.lighter(color, 0.25), TDUI.darker(color, 0.15), 90)
	TDUI.stroke(b, TDUI.darker(color, 0.5), 2)
	new("UIPadding", {
		PaddingTop = UDim.new(0, 5), PaddingBottom = UDim.new(0, 5), PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8),
	}, b)
	local scale = new("UIScale", { Scale = 1 }, b)
	b.MouseEnter:Connect(function() TDUI.tween(scale, 0.12, { Scale = 1.05 }) end)
	b.MouseLeave:Connect(function() TDUI.tween(scale, 0.12, { Scale = 1 }) end)
	b.MouseButton1Down:Connect(function() TDUI.tween(scale, 0.06, { Scale = 0.94 }) end)
	b.MouseButton1Up:Connect(function() TDUI.tween(scale, 0.1, { Scale = 1.05 }) end)
	if onClick then b.MouseButton1Click:Connect(onClick) end
	return b
end

function TDUI.setButtonColor(b, color)
	b.BackgroundColor3 = color
	local g = b:FindFirstChildOfClass("UIGradient")
	if g then g.Color = ColorSequence.new(TDUI.lighter(color, 0.25), TDUI.darker(color, 0.15)) end
	local s = b:FindFirstChildOfClass("UIStroke")
	if s then s.Color = TDUI.darker(color, 0.5) end
end

function TDUI.pop(o, from)
	-- 一個物件只能有一個 UIScale，有 AutoScale 就直接用它
	local s = o:FindFirstChildOfClass("UIScale") or new("UIScale", { Name = "PopScale" }, o)
	local target = s.Name == "AutoScale" and TDUI.scale() or 1
	s.Scale = target * (from or 0.6)
	TDUI.tween(s, 0.3, { Scale = target }, Enum.EasingStyle.Back)
end

function TDUI.format(n)
	local s = tostring(math.floor(n or 0))
	local out = s:reverse():gsub("(%d%d%d)", "%1,"):reverse()
	if out:sub(1, 1) == "," then out = out:sub(2) end
	return out
end

function TDUI.rarityColor(name)
	local def = Config.Units[name]
	return def and Config.Rarities[def.Rarity].Color or T.Light
end

----------------------------------------------------------------
-- 主畫面 ScreenGui
----------------------------------------------------------------
TDUI.Screen = new("ScreenGui", {
	Name = "TDMain", ResetOnSpawn = false, ZIndexBehavior = Enum.ZIndexBehavior.Sibling, DisplayOrder = 5,
}, playerGui)
TDUI.Overlay = new("ScreenGui", {
	Name = "TDOverlay", ResetOnSpawn = false, ZIndexBehavior = Enum.ZIndexBehavior.Sibling, DisplayOrder = 30,
	IgnoreGuiInset = true,
}, playerGui)

-- 小螢幕（手機）自動縮小介面：把 UIScale 加在每個最外層的框上（以 AnchorPoint 為中心縮放）
local scaled = {}
local currentScale = 1
local function computeScale()
	local v = workspace.CurrentCamera.ViewportSize
	currentScale = math.clamp(math.min(v.X / 1280, v.Y / 760), 0.5, 1)
	for _, s in ipairs(scaled) do s.Scale = currentScale end
end
workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(computeScale)
computeScale()

function TDUI.scale()
	return currentScale
end

function TDUI.autoScale(frame)
	local s = new("UIScale", { Name = "AutoScale", Scale = currentScale }, frame)
	table.insert(scaled, s)
	return s
end

----------------------------------------------------------------
-- 視窗：同時只開一個
----------------------------------------------------------------
local windows = {}
local openWindow

function TDUI.window(id, title, size, accent)
	accent = accent or T.Pink
	local frame = new("Frame", {
		Name = id, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
		Size = size, BackgroundColor3 = T.Bg, Visible = false, ZIndex = 10,
	}, TDUI.Screen)
	TDUI.corner(frame, 16)
	TDUI.stroke(frame, accent, 3)
	TDUI.autoScale(frame)
	local header = new("Frame", {
		Size = UDim2.new(1, 0, 0, 52), BackgroundColor3 = accent, BorderSizePixel = 0, ZIndex = 11,
	}, frame)
	TDUI.corner(header, 16)
	TDUI.gradient(header, TDUI.lighter(accent, 0.2), TDUI.darker(accent, 0.25), 0)
	-- 把標題列下面的圓角補平
	new("Frame", {
		Size = UDim2.new(1, 0, 0, 16), Position = UDim2.new(0, 0, 1, -16), BackgroundColor3 = TDUI.darker(accent, 0.12),
		BorderSizePixel = 0, ZIndex = 11,
	}, header)
	TDUI.label(header, {
		Text = title, Size = UDim2.new(1, -120, 0, 34), Position = UDim2.new(0, 18, 0, 9),
		TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 12, TextStrokeTransparency = 0.2,
	})
	local close = TDUI.button(header, {
		Text = "✕", Size = UDim2.fromOffset(40, 40), Position = UDim2.new(1, -48, 0, 6), Color = T.Red, ZIndex = 13,
	})
	local content = new("Frame", {
		Name = "Content", Size = UDim2.new(1, -24, 1, -68), Position = UDim2.new(0, 12, 0, 60),
		BackgroundTransparency = 1, ZIndex = 11,
	}, frame)
	local w = { Frame = frame, Content = content, OnOpen = nil, OnClose = nil }
	windows[id] = w
	close.MouseButton1Click:Connect(function() TDUI.close(id) end)
	return w
end

function TDUI.open(id, ...)
	local w = windows[id]
	if not w then return end
	if openWindow and openWindow ~= id then TDUI.close(openWindow) end
	openWindow = id
	w.Frame.Visible = true
	TDUI.pop(w.Frame, 0.8)
	if w.OnOpen then w.OnOpen(...) end
end

function TDUI.close(id)
	local w = windows[id or openWindow]
	if not w then return end
	w.Frame.Visible = false
	if openWindow == (id or openWindow) then openWindow = nil end
	if w.OnClose then w.OnClose() end
end

function TDUI.toggle(id, ...)
	if openWindow == id then TDUI.close(id) else TDUI.open(id, ...) end
end

function TDUI.isOpen(id)
	return openWindow == id
end

----------------------------------------------------------------
-- 通知
----------------------------------------------------------------
local toastHolder = new("Frame", {
	AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 110), Size = UDim2.fromOffset(460, 300),
	BackgroundTransparency = 1, ZIndex = 50,
}, TDUI.Overlay)
new("UIListLayout", { Padding = UDim.new(0, 6), HorizontalAlignment = Enum.HorizontalAlignment.Center }, toastHolder)

local TOAST_COLORS = { Info = T.Blue, Good = T.Green, Error = T.Red, Gold = T.Gold }

function TDUI.toast(text, kind)
	local color = TOAST_COLORS[kind] or T.Blue
	local f = new("Frame", {
		Size = UDim2.fromOffset(440, 42), BackgroundColor3 = TDUI.darker(color, 0.45), BackgroundTransparency = 0.1, ZIndex = 50,
	}, toastHolder)
	TDUI.corner(f, 10)
	local s = TDUI.stroke(f, color, 2)
	local l = TDUI.label(f, {
		Text = text, Size = UDim2.new(1, -20, 1, -12), Position = UDim2.fromOffset(10, 6), ZIndex = 51, TextStrokeTransparency = 0.3,
	})
	TDUI.pop(f, 0.7)
	task.delay(2.6, function()
		TDUI.tween(f, 0.3, { BackgroundTransparency = 1 })
		TDUI.tween(l, 0.3, { TextTransparency = 1, TextStrokeTransparency = 1 })
		TDUI.tween(s, 0.3, { Transparency = 1 })
		Debris:AddItem(f, 0.35)
	end)
end

----------------------------------------------------------------
-- 頭像（ViewportFrame）
----------------------------------------------------------------
function TDUI.portrait(parent, name, props, mode)
	local vp = new("ViewportFrame", {
		BackgroundColor3 = TDUI.darker(TDUI.rarityColor(name), 0.55), BorderSizePixel = 0,
		Size = UDim2.fromScale(1, 1),
	})
	for k, v in pairs(props or {}) do vp[k] = v end
	TDUI.gradient(vp, C(255, 255, 255), C(150, 150, 170), 90)
	vp.Parent = parent
	TDModels.Portrait(vp, name, mode)
	return vp
end

----------------------------------------------------------------
-- 存檔同步（所有 LocalScript 共用同一份）
----------------------------------------------------------------
local remotes = ReplicatedStorage:WaitForChild("TDRemotes")
TDUI.Remotes = remotes
local profile
local listeners = {}

function TDUI.profile()
	return profile
end

function TDUI.onProfile(fn)
	table.insert(listeners, fn)
	if profile then task.spawn(fn, profile) end
end

local function setProfile(data)
	if not data then return end
	profile = data
	for _, fn in ipairs(listeners) do task.spawn(fn, data) end
end

remotes:WaitForChild("ProfileUpdated").OnClientEvent:Connect(setProfile)
remotes:WaitForChild("Notify").OnClientEvent:Connect(function(text, kind) TDUI.toast(text, kind) end)
task.spawn(function()
	setProfile(remotes:WaitForChild("GetProfile"):InvokeServer())
end)

function TDUI.progress(name)
	if not profile or not profile.Units[name] then return { Level = 1, Stars = 1, Potential = {} } end
	return { Level = profile.UnitLevel[name], Stars = profile.UnitStars[name], Potential = profile.UnitPotential[name] }
end

function TDUI.inMatch()
	return player:GetAttribute("MatchId") ~= nil
end

----------------------------------------------------------------
-- 角色展示畫面：放射光芒 + 大大的 3D 角色（可以左右旋轉），點畫面關閉
-- opts.Subtitle：名字下面多一行字（例如 NEW!）
-- opts.Wait   ：true = 等玩家關掉才回傳
----------------------------------------------------------------
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

function TDUI.showcase(name, opts)
	opts = opts or {}
	local def = Config.Units[name]
	if not def then return end
	local rar = Config.Rarities[def.Rarity]
	local col = rar.Color
	local closed = false

	local ov = new("TextButton", {
		Size = UDim2.fromScale(1, 1), BackgroundColor3 = C(8, 6, 16), BackgroundTransparency = 0.05,
		Text = "", AutoButtonColor = false, ZIndex = 80,
	}, TDUI.Overlay)

	-- 放射光芒（慢慢旋轉）
	local rays = new("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.6, 0.5), Size = UDim2.fromOffset(1700, 1700),
		BackgroundTransparency = 1, ZIndex = 81,
	}, ov)
	for i = 1, 18 do
		local r = new("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.new(1, 0, 0, 24 + (i % 3) * 26), Rotation = i * 10,
			BackgroundColor3 = TDUI.lighter(col, 0.25), BackgroundTransparency = 0.25, BorderSizePixel = 0, ZIndex = 81,
		}, rays)
		TDUI.gradient(r, C(255, 255, 255), C(255, 255, 255), 0).Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.5, 0), NumberSequenceKeypoint.new(1, 1),
		})
	end
	local glow = new("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.6, 0.5), Size = UDim2.fromOffset(560, 560),
		BackgroundColor3 = TDUI.lighter(col, 0.5), BackgroundTransparency = 0.45, ZIndex = 82,
	}, ov)
	TDUI.corner(glow, 1000)
	TDUI.pop(glow, 0.3)

	-- 3D 角色
	local vp = new("ViewportFrame", {
		AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.6, 0.52), Size = UDim2.fromScale(0.5, 0.95),
		BackgroundTransparency = 1, ZIndex = 83, Ambient = C(210, 200, 225), LightColor = C(255, 255, 255),
		LightDirection = Vector3.new(-0.4, -1, 0.7),
	}, ov)
	local model = TDModels.BuildUnit(name, CFrame.new(), { Static = true, NoFx = true })
	model.Parent = vp
	local cam = new("Camera", { FieldOfView = 34 }, vp)
	vp.CurrentCamera = cam
	local yaw, spin = math.rad(-20), 0
	local function placeCam()
		cam.CFrame = CFrame.lookAt(Vector3.new(math.sin(yaw) * 12.5, 3.7, -math.cos(yaw) * 12.5), Vector3.new(0, 3.0, 0))
	end
	placeCam()

	-- 左邊的資料
	local info = new("Frame", {
		AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 40, 0.45, 0), Size = UDim2.fromOffset(420, 360),
		BackgroundTransparency = 1, ZIndex = 84,
	}, ov)
	new("UIScale", { Scale = TDUI.scale() }, info)
	TDUI.label(info, { Text = def.DisplayName, Size = UDim2.new(1, 0, 0, 56), TextXAlignment = Enum.TextXAlignment.Left, TextStrokeTransparency = 0, ZIndex = 85 })
	local line = new("Frame", { Size = UDim2.new(0.8, 0, 0, 3), Position = UDim2.fromOffset(0, 60), BackgroundColor3 = col, BorderSizePixel = 0, ZIndex = 85 }, info)
	TDUI.gradient(line, C(255, 255, 255), C(255, 255, 255), 0).Transparency = NumberSequence.new(0, 1)
	TDUI.label(info, { Text = rar.DisplayName .. (opts.Subtitle and ("　" .. opts.Subtitle) or ""), Size = UDim2.new(1, 0, 0, 34), Position = UDim2.fromOffset(0, 70),
		TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = col, TextStrokeTransparency = 0, ZIndex = 85 })
	local prog = TDUI.progress(name)
	local s = Config.GetStats(name, 1, prog)
	local lines = { ("Lv.%d　%s"):format(prog.Level, Config.StarText(prog.Stars)) }
	if def.Attack == "Farm" then
		table.insert(lines, "💰 每波收入　¥" .. s.Income)
	else
		table.insert(lines, "⚔️ 傷害　" .. s.Damage)
		table.insert(lines, ("⏱️ 冷卻　%.2f 秒"):format(s.Cooldown))
		table.insert(lines, ("🎯 射程　%.1f"):format(s.Range))
	end
	table.insert(lines, "💴 放置費用　¥" .. def.Cost)
	for i, text in ipairs(lines) do
		TDUI.label(info, { Text = text, Size = UDim2.new(1, 0, 0, 30), Position = UDim2.fromOffset(0, 116 + (i - 1) * 36),
			TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 85, TextStrokeTransparency = 0.2 })
	end

	-- 下方按鈕：按住旋轉
	local bar = new("Frame", {
		AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -24), Size = UDim2.fromOffset(470, 46),
		BackgroundTransparency = 1, ZIndex = 85,
	}, ov)
	new("UIScale", { Scale = TDUI.scale() }, bar)
	local function holdButton(text, x, dir)
		local b = TDUI.button(bar, { Text = text, Size = UDim2.fromOffset(140, 42), Position = UDim2.fromOffset(x, 2), Color = T.Card, ZIndex = 86 })
		b.MouseButton1Down:Connect(function() spin = dir end)
		b.MouseButton1Up:Connect(function() spin = 0 end)
		b.MouseLeave:Connect(function() if spin == dir then spin = 0 end end)
		return b
	end
	holdButton("◀ 左轉 (Q)", 0, -1)
	TDUI.button(bar, { Text = "關閉", Size = UDim2.fromOffset(150, 42), Position = UDim2.fromOffset(160, 2), Color = T.Pink, ZIndex = 86 }, function()
		closed = true
	end)
	holdButton("右轉 (E) ▶", 330, 1)
	TDUI.label(ov, { Text = "點擊畫面任何地方繼續", AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -76),
		Size = UDim2.fromOffset(300, 22), TextColor3 = T.Dim, ZIndex = 85 })

	ov.MouseButton1Click:Connect(function() closed = true end)
	local keyConn = UserInputService.InputBegan:Connect(function(input)
		if input.KeyCode == Enum.KeyCode.Q then spin = -1 elseif input.KeyCode == Enum.KeyCode.E then spin = 1 end
	end)
	local keyUp = UserInputService.InputEnded:Connect(function(input)
		if input.KeyCode == Enum.KeyCode.Q or input.KeyCode == Enum.KeyCode.E then spin = 0 end
	end)
	local stepConn = RunService.RenderStepped:Connect(function(dt)
		rays.Rotation += dt * 12
		if spin ~= 0 then
			yaw += spin * dt * 2.2
			placeCam()
		end
	end)

	local function cleanup()
		stepConn:Disconnect()
		keyConn:Disconnect()
		keyUp:Disconnect()
		ov:Destroy()
	end
	if opts.Wait then
		repeat task.wait() until closed
		cleanup()
	else
		task.spawn(function()
			repeat task.wait() until closed
			cleanup()
		end)
	end
end

return TDUI
