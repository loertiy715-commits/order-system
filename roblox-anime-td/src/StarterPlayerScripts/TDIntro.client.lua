-- TDIntro (LocalScript)  放在 StarterPlayer > StarterPlayerScripts
-- 負責：開場動畫（鏡頭飛越小鎮 + 標題 + 櫻花）以及第一次進遊戲的「初始角色三選一」

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Debris = game:GetService("Debris")

local player = Players.LocalPlayer
local camera = workspace.CurrentCamera
local Config = require(ReplicatedStorage:WaitForChild("TDConfig"))
local TDModels = require(ReplicatedStorage:WaitForChild("TDModels"))
local remotes = ReplicatedStorage:WaitForChild("TDRemotes")
local GetProfileFn = remotes:WaitForChild("GetProfile")
local ChooseStarterFn = remotes:WaitForChild("ChooseStarter")
workspace:WaitForChild("TDMap")

local playerGui = player:WaitForChild("PlayerGui")
local FONT = Enum.Font.FredokaOne
local WP = Config.Waypoints

local function new(className, props, parent)
	local o = Instance.new(className)
	for k, v in pairs(props) do o[k] = v end
	o.Parent = parent
	return o
end

local function tween(obj, time, goal, style, dir)
	local t = TweenService:Create(obj, TweenInfo.new(time, style or Enum.EasingStyle.Sine, dir or Enum.EasingDirection.InOut), goal)
	t:Play()
	return t
end

-- 開場時先把遊戲介面藏起來
local hud = playerGui:WaitForChild("TDGui", 10)
if hud then hud.Enabled = false end

local gui = new("ScreenGui", { Name = "TDIntro", ResetOnSpawn = false, IgnoreGuiInset = true, DisplayOrder = 100 }, playerGui)

local black = new("Frame", {
	Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(0, 0, 0), BorderSizePixel = 0, ZIndex = 50,
}, gui)

-- 電影黑邊
local topBar = new("Frame", { Size = UDim2.fromScale(1, 0.11), BackgroundColor3 = Color3.new(0, 0, 0), BorderSizePixel = 0, ZIndex = 10 }, gui)
local bottomBar = new("Frame", { Size = UDim2.fromScale(1, 0.11), Position = UDim2.fromScale(0, 0.89), BackgroundColor3 = Color3.new(0, 0, 0), BorderSizePixel = 0, ZIndex = 10 }, gui)

local skipBtn = new("TextButton", {
	Size = UDim2.new(0, 120, 0, 40), Position = UDim2.new(1, -140, 0.11, 12),
	BackgroundColor3 = Color3.fromRGB(0, 0, 0), BackgroundTransparency = 0.4,
	Text = "跳過 ▶▶", Font = FONT, TextScaled = true, TextColor3 = Color3.new(1, 1, 1), ZIndex = 60,
}, gui)
new("UICorner", { CornerRadius = UDim.new(0, 8) }, skipBtn)

-- 標題
local title = new("TextLabel", {
	AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.38), Size = UDim2.fromScale(0.7, 0.18),
	BackgroundTransparency = 1, Text = Config.GameTitle, Font = FONT, TextScaled = true,
	TextColor3 = Color3.new(1, 1, 1), TextTransparency = 1, ZIndex = 20,
}, gui)
new("UIGradient", {
	Color = ColorSequence.new(Color3.fromRGB(255, 240, 160), Color3.fromRGB(255, 140, 190)), Rotation = 90,
}, title)
local titleStroke = new("UIStroke", { Color = Color3.fromRGB(90, 20, 60), Thickness = 4, Transparency = 1 }, title)
local titleScale = new("UIScale", { Scale = 1.6 }, title)
local subtitle = new("TextLabel", {
	AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(0.5, 0.06),
	BackgroundTransparency = 1, Text = Config.GameSubtitle, Font = FONT, TextScaled = true,
	TextColor3 = Color3.fromRGB(255, 220, 235), TextTransparency = 1, TextStrokeTransparency = 1, ZIndex = 20,
}, gui)

local startBtn = new("TextButton", {
	AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.68), Size = UDim2.new(0, 300, 0, 70),
	BackgroundColor3 = Color3.fromRGB(255, 100, 160), Text = "點擊開始", Font = FONT, TextScaled = true,
	TextColor3 = Color3.new(1, 1, 1), Visible = false, ZIndex = 30,
}, gui)
new("UICorner", { CornerRadius = UDim.new(0, 14) }, startBtn)
new("UIStroke", { Color = Color3.new(1, 1, 1), Thickness = 3, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, startBtn)

----------------------------------------------------------------
-- 櫻花花瓣（畫面上飄落）
----------------------------------------------------------------
local petalsOn = true
task.spawn(function()
	while petalsOn do
		local size = math.random(10, 18)
		local petal = new("Frame", {
			Size = UDim2.fromOffset(size, size * 0.7),
			Position = UDim2.new(math.random(), 0, -0.05, 0),
			BackgroundColor3 = Color3.fromRGB(255, math.random(170, 205), math.random(200, 225)),
			BorderSizePixel = 0, Rotation = math.random(0, 360), ZIndex = 40,
		}, gui)
		new("UICorner", { CornerRadius = UDim.new(1, 0) }, petal)
		local dur = math.random(40, 70) / 10
		tween(petal, dur, {
			Position = UDim2.new(petal.Position.X.Scale + math.random(5, 25) / 100, 0, 1.05, 0),
			Rotation = petal.Rotation + math.random(180, 540),
		}, Enum.EasingStyle.Linear)
		Debris:AddItem(petal, dur)
		task.wait(0.12)
	end
end)

----------------------------------------------------------------
-- 鏡頭飛越
----------------------------------------------------------------
local portal = WP[1] + Vector3.new(-3, 7, 0)
local base = WP[#WP]
local function look(from, at) return CFrame.lookAt(from, at) end

local SHOTS = {
	{ look(portal + Vector3.new(28, 6, 22), portal), look(portal + Vector3.new(18, 3, -16), portal), 3 },
	{ look(Vector3.new(-62, 6, -48), Vector3.new(-25, 3, 0)), look(Vector3.new(-34, 9, 22), Vector3.new(-70, 3, 60)), 3.2 },
	{ look(Vector3.new(-25, 14, 72), Vector3.new(30, 5, 88)), look(Vector3.new(42, 12, 68), Vector3.new(84, 6, 50)), 3.2 },
	{ look(base + Vector3.new(-18, 8, 22), base + Vector3.new(6, 6, 0)), look(base + Vector3.new(-28, 20, -22), base + Vector3.new(6, 4, 0)), 3 },
}
local FINAL = look(Vector3.new(0, 115, 95), Vector3.new(0, 0, -5))

local skipped = false
skipBtn.MouseButton1Click:Connect(function() skipped = true end)

local function waitOrSkip(t)
	local start = os.clock()
	while os.clock() - start < t and not skipped do
		RunService.RenderStepped:Wait()
	end
end

camera.CameraType = Enum.CameraType.Scriptable

local function fadeFromBlack(t) tween(black, t or 0.5, { BackgroundTransparency = 1 }) end
local function fadeToBlack(t) tween(black, t or 0.25, { BackgroundTransparency = 0 }) waitOrSkip(t or 0.25) end

task.wait(0.5)
for _, shot in ipairs(SHOTS) do
	if skipped then break end
	camera.CFrame = shot[1]
	fadeFromBlack(0.4)
	local t = tween(camera, shot[3], { CFrame = shot[2] })
	waitOrSkip(shot[3] - 0.25)
	if skipped then t:Cancel() break end
	fadeToBlack(0.25)
end

-- 最後：俯瞰全鎮 + 標題
skipBtn.Visible = false
camera.CFrame = FINAL * CFrame.new(0, 0, 25)
black.BackgroundTransparency = 0
fadeFromBlack(0.6)
local finalTween = tween(camera, 2.5, { CFrame = FINAL }, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
task.wait(0.4)
tween(title, 0.6, { TextTransparency = 0 })
tween(titleStroke, 0.6, { Transparency = 0 })
tween(titleScale, 0.7, { Scale = 1 }, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
task.wait(0.5)
tween(subtitle, 0.6, { TextTransparency = 0, TextStrokeTransparency = 0.5 })
task.wait(0.4)
startBtn.Visible = true

-- 按鈕呼吸效果
local pulse = new("UIScale", { Scale = 1 }, startBtn)
local pulseTween = TweenService:Create(pulse, TweenInfo.new(0.7, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), { Scale = 1.08 })
pulseTween:Play()

-- 鏡頭慢慢繞著小鎮轉
local orbiting = true
task.spawn(function()
	if finalTween.PlaybackState == Enum.PlaybackState.Playing then
		finalTween.Completed:Wait()
	end
	local a = 0
	while orbiting do
		local dt = RunService.RenderStepped:Wait()
		a += dt * 0.05
		camera.CFrame = CFrame.Angles(0, a, 0) * FINAL
	end
end)

startBtn.MouseButton1Click:Wait()
pulseTween:Cancel()
startBtn.Visible = false
tween(title, 0.3, { TextTransparency = 1 })
tween(titleStroke, 0.3, { Transparency = 1 })
tween(subtitle, 0.3, { TextTransparency = 1, TextStrokeTransparency = 1 })

----------------------------------------------------------------
-- 初始角色三選一（只有還沒選過的玩家才會看到）
----------------------------------------------------------------
local profile = GetProfileFn:InvokeServer()

if profile and not profile.StarterChosen then
	local panel = new("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.52), Size = UDim2.new(0, 780, 0, 430),
		BackgroundColor3 = Color3.fromRGB(25, 22, 40), BackgroundTransparency = 0.1, ZIndex = 30,
	}, gui)
	new("UICorner", { CornerRadius = UDim.new(0, 16) }, panel)
	new("UIStroke", { Color = Color3.fromRGB(255, 150, 200), Thickness = 3 }, panel)
	new("TextLabel", {
		Size = UDim2.new(1, -40, 0, 46), Position = UDim2.new(0, 20, 0, 12), BackgroundTransparency = 1,
		Text = "選擇你的初始夥伴！", Font = FONT, TextScaled = true, TextColor3 = Color3.fromRGB(255, 220, 240), ZIndex = 31,
	}, panel)
	local panelScale = new("UIScale", { Scale = 0.6 }, panel)
	tween(panelScale, 0.4, { Scale = 1 }, Enum.EasingStyle.Back, Enum.EasingDirection.Out)

	local chosen = nil
	local confirmed = false
	local viewports = {}
	for i, name in ipairs(Config.StarterChoices) do
		local def = Config.Units[name]
		local rar = Config.Rarities[def.Rarity]
		local card = new("Frame", {
			Size = UDim2.new(0, 236, 0, 340), Position = UDim2.new(0, 20 + (i - 1) * 250, 0, 70),
			BackgroundColor3 = Color3.fromRGB(45, 38, 70), ZIndex = 31,
		}, panel)
		new("UICorner", { CornerRadius = UDim.new(0, 12) }, card)
		new("UIStroke", { Color = rar.Color, Thickness = 2 }, card)

		-- 3D 角色展示
		local vp = new("ViewportFrame", {
			Size = UDim2.new(1, -16, 0, 180), Position = UDim2.new(0, 8, 0, 8),
			BackgroundColor3 = Color3.fromRGB(70, 60, 110), Ambient = Color3.fromRGB(190, 180, 200),
			LightColor = Color3.new(1, 1, 1), LightDirection = Vector3.new(-0.5, -1, 0.6), ZIndex = 32,
		}, card)
		new("UICorner", { CornerRadius = UDim.new(0, 10) }, vp)
		local vpCam = new("Camera", { FieldOfView = 40 }, vp)
		vp.CurrentCamera = vpCam
		TDModels.BuildUnit(name, CFrame.new(), { Static = true }).Parent = vp
		table.insert(viewports, vpCam)

		new("TextLabel", {
			Size = UDim2.new(1, -16, 0, 30), Position = UDim2.new(0, 8, 0, 194), BackgroundTransparency = 1,
			Text = def.DisplayName, Font = FONT, TextScaled = true, TextColor3 = rar.Color, ZIndex = 32,
		}, card)
		new("TextLabel", {
			Size = UDim2.new(1, -16, 0, 56), Position = UDim2.new(0, 8, 0, 226), BackgroundTransparency = 1,
			Text = Config.StarterInfo[name] or "", Font = FONT, TextScaled = true, TextWrapped = true,
			TextColor3 = Color3.fromRGB(215, 210, 230), ZIndex = 32,
		}, card)
		local pick = new("TextButton", {
			Size = UDim2.new(1, -30, 0, 44), Position = UDim2.new(0, 15, 1, -54),
			BackgroundColor3 = Color3.fromRGB(80, 190, 110), Text = "選擇", Font = FONT, TextScaled = true,
			TextColor3 = Color3.new(1, 1, 1), ZIndex = 32,
		}, card)
		new("UICorner", { CornerRadius = UDim.new(0, 10) }, pick)
		pick.MouseButton1Click:Connect(function()
			if chosen then return end
			chosen = name
			local ok, err = ChooseStarterFn:InvokeServer(name)
			if not ok then
				chosen = nil
				pick.Text = err or "失敗，請再試一次"
				return
			end
			pick.Text = "✔ 已選擇"
			confirmed = true
		end)
	end

	-- 展示中的角色慢慢左右轉
	local spinning = true
	task.spawn(function()
		while spinning do
			local t = os.clock()
			for i, cam in ipairs(viewports) do
				local a = math.sin(t * 0.8 + i) * 0.7
				cam.CFrame = CFrame.lookAt(Vector3.new(math.sin(a) * 8, 3.4, -math.cos(a) * 8), Vector3.new(0, 2.8, 0))
			end
			RunService.RenderStepped:Wait()
		end
	end)

	repeat
		task.wait(0.1)
	until confirmed

	local def = Config.Units[chosen]
	local got = new("TextLabel", {
		AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(0.6, 0.1),
		BackgroundTransparency = 1, Text = ("🎉 獲得【%s】！"):format(def.DisplayName), Font = FONT, TextScaled = true,
		TextColor3 = Color3.fromRGB(255, 230, 120), TextStrokeTransparency = 0, ZIndex = 45,
	}, gui)
	local gotScale = new("UIScale", { Scale = 0.3 }, got)
	tween(panelScale, 0.25, { Scale = 0 }, Enum.EasingStyle.Back, Enum.EasingDirection.In)
	tween(gotScale, 0.4, { Scale = 1 }, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
	task.wait(1.8)
	spinning = false
	got:Destroy()
	panel:Destroy()
end

----------------------------------------------------------------
-- 回到遊戲
----------------------------------------------------------------
fadeToBlack(0.4)
orbiting = false
petalsOn = false
topBar:Destroy()
bottomBar:Destroy()
camera.CameraType = Enum.CameraType.Custom
local char = player.Character
if char and char:FindFirstChildOfClass("Humanoid") then
	camera.CameraSubject = char:FindFirstChildOfClass("Humanoid")
end
if hud then hud.Enabled = true end
player:SetAttribute("IntroDone", true)
tween(black, 0.6, { BackgroundTransparency = 1 })
task.wait(0.7)
gui:Destroy()
