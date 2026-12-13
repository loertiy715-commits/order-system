-- TDIntro (LocalScript)  StarterPlayer > StarterPlayerScripts
-- 第一次進遊戲的「初始角色三選一」（沒有過場動畫，直接進遊戲）

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local player = Players.LocalPlayer
local Config = require(ReplicatedStorage:WaitForChild("TDConfig"))
local TDModels = require(ReplicatedStorage:WaitForChild("TDModels"))
local remotes = ReplicatedStorage:WaitForChild("TDRemotes")
local GetProfileFn = remotes:WaitForChild("GetProfile")
local ChooseStarterFn = remotes:WaitForChild("ChooseStarter")

local playerGui = player:WaitForChild("PlayerGui")
local FONT = Enum.Font.FredokaOne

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

----------------------------------------------------------------
-- 初始角色三選一（只有還沒選過的玩家才會看到）
----------------------------------------------------------------
local profile = GetProfileFn:InvokeServer()
local gui

if profile and not profile.StarterChosen then
	gui = new("ScreenGui", { Name = "TDStarter", ResetOnSpawn = false, IgnoreGuiInset = true, DisplayOrder = 100 }, playerGui)
	new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 0.45, BorderSizePixel = 0, ZIndex = 1 }, gui)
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
		TDModels.BuildUnit(name, CFrame.new(), { Static = true, NoFx = true }).Parent = vp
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
				cam.CFrame = CFrame.lookAt(Vector3.new(math.sin(a) * 9.5, 3.9, -math.cos(a) * 9.5), Vector3.new(0, 3.1, 0))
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

player:SetAttribute("IntroDone", true)
if gui then gui:Destroy() end
