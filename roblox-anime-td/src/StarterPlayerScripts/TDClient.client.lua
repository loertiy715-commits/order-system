-- TDClient (LocalScript)  放在 StarterPlayer > StarterPlayerScripts
-- 負責：介面、召喚畫面、隊伍編輯、放置預覽、角色升級/賣出

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local player = Players.LocalPlayer
local camera = workspace.CurrentCamera
local Config = require(ReplicatedStorage:WaitForChild("TDConfig"))
local TDModels = require(ReplicatedStorage:WaitForChild("TDModels"))
local remotes = ReplicatedStorage:WaitForChild("TDRemotes")
local UnitAction = remotes:WaitForChild("UnitAction")
local Notify = remotes:WaitForChild("Notify")
local ProfileUpdated = remotes:WaitForChild("ProfileUpdated")
local SummonFn = remotes:WaitForChild("Summon")
local EquipFn = remotes:WaitForChild("Equip")
local GetProfileFn = remotes:WaitForChild("GetProfile")
local StarUpFn = remotes:WaitForChild("StarUp")
local mapFolder = workspace:WaitForChild("TDMap")
local unitFolder = workspace:WaitForChild("TDUnits")

local profile = { Gems = 0, Units = {}, Equipped = {}, UnitLevel = {}, UnitXP = {} }

local function unitLevelOf(name)
	return (profile.UnitLevel and profile.UnitLevel[name]) or 1
end

local function starsOf(name)
	return (profile.UnitStars and profile.UnitStars[name]) or 1
end

----------------------------------------------------------------
-- UI 小工具
----------------------------------------------------------------
local FONT = Enum.Font.FredokaOne
local DARK = Color3.fromRGB(25, 22, 40)

local function new(className, props, parent)
	local o = Instance.new(className)
	for k, v in pairs(props) do
		o[k] = v
	end
	o.Parent = parent
	return o
end

local function corner(o, r)
	new("UICorner", { CornerRadius = UDim.new(0, r or 10) }, o)
end

local function stroke(o, color, thickness)
	return new("UIStroke", { Color = color, Thickness = thickness or 2, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, o)
end

local function label(parent, props)
	local l = new("TextLabel", {
		BackgroundTransparency = 1,
		Font = FONT,
		TextColor3 = Color3.new(1, 1, 1),
		TextScaled = true,
		TextStrokeTransparency = 0.5,
	}, parent)
	for k, v in pairs(props) do l[k] = v end
	return l
end

local function button(parent, props)
	local b = new("TextButton", {
		Font = FONT,
		TextColor3 = Color3.new(1, 1, 1),
		TextScaled = true,
		AutoButtonColor = true,
		BorderSizePixel = 0,
	}, parent)
	for k, v in pairs(props) do b[k] = v end
	corner(b, 8)
	return b
end

local function rarityColor(name)
	return Config.Rarities[Config.Units[name].Rarity].Color
end

local gui = new("ScreenGui", { Name = "TDGui", ResetOnSpawn = false, IgnoreGuiInset = false }, player:WaitForChild("PlayerGui"))

----------------------------------------------------------------
-- 頂部資訊列
----------------------------------------------------------------
local top = new("Frame", {
	Size = UDim2.new(0, 560, 0, 70),
	Position = UDim2.new(0.5, -280, 0, 6),
	BackgroundColor3 = DARK,
	BackgroundTransparency = 0.2,
}, gui)
corner(top, 12)
local statusLabel = label(top, { Size = UDim2.new(1, -20, 0, 26), Position = UDim2.new(0, 10, 0, 4) })
local waveLabel = label(top, { Size = UDim2.new(0.33, -10, 0, 30), Position = UDim2.new(0, 10, 0, 34), TextColor3 = Color3.fromRGB(180, 200, 255) })
local hpLabel = label(top, { Size = UDim2.new(0.33, -10, 0, 30), Position = UDim2.new(0.33, 5, 0, 34), TextColor3 = Color3.fromRGB(255, 120, 140) })
local yenLabel = label(top, { Size = UDim2.new(0.33, -10, 0, 30), Position = UDim2.new(0.66, 0, 0, 34), TextColor3 = Color3.fromRGB(255, 225, 90) })

local function refreshTop()
	statusLabel.Text = ReplicatedStorage:GetAttribute("Status") or ""
	waveLabel.Text = ("🌊 波次 %d/%d"):format(ReplicatedStorage:GetAttribute("Wave") or 0, ReplicatedStorage:GetAttribute("TotalWaves") or 0)
	hpLabel.Text = ("❤️ 基地 %d"):format(ReplicatedStorage:GetAttribute("BaseHealth") or 0)
end
for _, attr in ipairs({ "Status", "Wave", "BaseHealth", "TotalWaves" }) do
	ReplicatedStorage:GetAttributeChangedSignal(attr):Connect(refreshTop)
end
refreshTop()

local yenValue
local function myYen()
	return yenValue and yenValue.Value or 0
end

----------------------------------------------------------------
-- 提示訊息
----------------------------------------------------------------
local toast = label(gui, {
	Size = UDim2.new(0, 500, 0, 36),
	Position = UDim2.new(0.5, -250, 0, 84),
	BackgroundColor3 = Color3.fromRGB(0, 0, 0),
	BackgroundTransparency = 0.4,
	Visible = false,
	ZIndex = 50,
})
corner(toast, 8)
local toastToken = 0
local function showToast(msg)
	toastToken += 1
	local my = toastToken
	toast.Text = msg
	toast.Visible = true
	task.delay(2.5, function()
		if toastToken == my then toast.Visible = false end
	end)
end
Notify.OnClientEvent:Connect(showToast)

----------------------------------------------------------------
-- 底部隊伍欄（點擊或按 1~4 選角色放置）
----------------------------------------------------------------
local hotbar = new("Frame", {
	Size = UDim2.new(0, 4 * 120 + 3 * 10, 0, 120),
	Position = UDim2.new(0.5, -(4 * 120 + 3 * 10) / 2, 1, -130),
	BackgroundTransparency = 1,
}, gui)
new("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 10) }, hotbar)

local selectedUnit -- 正在放置的角色名稱
local selectUnit   -- 先宣告，下面定義
local hotbarButtons = {}

local function countMyPlaced(name)
	local n = 0
	for _, m in ipairs(unitFolder:GetChildren()) do
		if m:GetAttribute("Owner") == player.UserId and m:GetAttribute("UnitName") == name then
			n += 1
		end
	end
	return n
end

local function refreshHotbar()
	for _, b in ipairs(hotbarButtons) do b:Destroy() end
	hotbarButtons = {}
	for i = 1, Config.MaxEquipped do
		local name = profile.Equipped[i]
		local slot = button(hotbar, {
			Size = UDim2.new(0, 120, 0, 120),
			BackgroundColor3 = DARK,
			BackgroundTransparency = 0.15,
			Text = "",
			LayoutOrder = i,
		})
		table.insert(hotbarButtons, slot)
		label(slot, { Size = UDim2.new(0, 20, 0, 20), Position = UDim2.new(0, 6, 0, 4), Text = tostring(i), TextColor3 = Color3.fromRGB(200, 200, 200) })
		if name then
			local def = Config.Units[name]
			local s = stroke(slot, rarityColor(name), selectedUnit == name and 5 or 3)
			label(slot, { Size = UDim2.new(0, 70, 0, 18), Position = UDim2.new(1, -76, 0, 5), Text = ("★%d Lv.%d"):format(starsOf(name), unitLevelOf(name)), TextColor3 = Color3.fromRGB(255, 225, 90), TextXAlignment = Enum.TextXAlignment.Right })
			label(slot, { Size = UDim2.new(1, -10, 0, 40), Position = UDim2.new(0, 5, 0, 22), Text = def.DisplayName, TextColor3 = rarityColor(name) })
			local affordable = myYen() >= def.Cost
			label(slot, {
				Size = UDim2.new(1, -10, 0, 26), Position = UDim2.new(0, 5, 0, 64),
				Text = "¥" .. def.Cost,
				TextColor3 = affordable and Color3.fromRGB(255, 225, 90) or Color3.fromRGB(255, 90, 90),
			})
			label(slot, {
				Size = UDim2.new(1, -10, 0, 22), Position = UDim2.new(0, 5, 0, 92),
				Text = ("%d/%d"):format(countMyPlaced(name), def.Limit),
				TextColor3 = Color3.fromRGB(200, 200, 220),
			})
			if selectedUnit == name then s.Color = Color3.new(1, 1, 1) end
			slot.MouseButton1Click:Connect(function()
				selectUnit(selectedUnit ~= name and name or nil)
			end)
		else
			label(slot, { Size = UDim2.new(1, -10, 0, 30), Position = UDim2.new(0, 5, 0.5, -15), Text = "空", TextColor3 = Color3.fromRGB(120, 120, 140) })
		end
	end
end

unitFolder.ChildAdded:Connect(refreshHotbar)
unitFolder.ChildRemoved:Connect(refreshHotbar)

----------------------------------------------------------------
-- 左側選單按鈕
----------------------------------------------------------------
local gemsLabel = label(gui, {
	Size = UDim2.new(0, 160, 0, 34),
	Position = UDim2.new(0, 12, 0.5, -110),
	TextColor3 = Color3.fromRGB(120, 230, 255),
	TextXAlignment = Enum.TextXAlignment.Left,
})
local summonOpenBtn = button(gui, {
	Size = UDim2.new(0, 160, 0, 60), Position = UDim2.new(0, 12, 0.5, -70),
	BackgroundColor3 = Color3.fromRGB(255, 80, 150), Text = "🎲 召喚",
})
local teamOpenBtn = button(gui, {
	Size = UDim2.new(0, 160, 0, 60), Position = UDim2.new(0, 12, 0.5, 0),
	BackgroundColor3 = Color3.fromRGB(80, 140, 255), Text = "🎒 角色 / 隊伍",
})

local function makeWindow(title, color)
	local win = new("Frame", {
		Size = UDim2.new(0, 640, 0, 440),
		Position = UDim2.new(0.5, -320, 0.5, -220),
		BackgroundColor3 = DARK,
		Visible = false,
		ZIndex = 10,
	}, gui)
	corner(win, 14)
	stroke(win, color, 3)
	label(win, { Size = UDim2.new(1, -80, 0, 40), Position = UDim2.new(0, 20, 0, 10), Text = title, TextColor3 = color, ZIndex = 11, TextXAlignment = Enum.TextXAlignment.Left })
	local close = button(win, {
		Size = UDim2.new(0, 40, 0, 40), Position = UDim2.new(1, -50, 0, 10),
		BackgroundColor3 = Color3.fromRGB(200, 60, 60), Text = "X", ZIndex = 11,
	})
	close.MouseButton1Click:Connect(function() win.Visible = false end)
	return win
end

----------------------------------------------------------------
-- 召喚視窗
----------------------------------------------------------------
local summonWin = makeWindow("🎲 角色召喚", Color3.fromRGB(255, 80, 150))

local ratesText = {}
for _, rar in ipairs(Config.RarityOrder) do
	table.insert(ratesText, ("%s %s%%"):format(Config.Rarities[rar].DisplayName, Config.Rarities[rar].Chance))
end
label(summonWin, {
	Size = UDim2.new(1, -40, 0, 24), Position = UDim2.new(0, 20, 0, 54),
	Text = "機率：" .. table.concat(ratesText, "  /  "), TextColor3 = Color3.fromRGB(200, 200, 220), ZIndex = 11,
})

local resultsFrame = new("Frame", {
	Size = UDim2.new(1, -40, 0, 250), Position = UDim2.new(0, 20, 0, 90),
	BackgroundColor3 = Color3.fromRGB(15, 12, 28), ZIndex = 11,
}, summonWin)
corner(resultsFrame, 10)
new("UIGridLayout", {
	CellSize = UDim2.new(0, 110, 0, 110), CellPadding = UDim2.new(0, 8, 0, 8),
	HorizontalAlignment = Enum.HorizontalAlignment.Center, VerticalAlignment = Enum.VerticalAlignment.Center,
	SortOrder = Enum.SortOrder.LayoutOrder,
}, resultsFrame)

local summon1Btn = button(summonWin, {
	Size = UDim2.new(0, 280, 0, 60), Position = UDim2.new(0, 20, 1, -80),
	BackgroundColor3 = Color3.fromRGB(255, 120, 170), Text = ("召喚 x1（%d 💎）"):format(Config.SummonCost1), ZIndex = 11,
})
local summon10Btn = button(summonWin, {
	Size = UDim2.new(0, 280, 0, 60), Position = UDim2.new(1, -300, 1, -80),
	BackgroundColor3 = Color3.fromRGB(255, 190, 40), Text = ("召喚 x10（%d 💎）"):format(Config.SummonCost10), ZIndex = 11,
})

local summoning = false
local function doSummon(count)
	if summoning then return end
	summoning = true
	local ok, result = SummonFn:InvokeServer(count)
	summoning = false
	if not ok then
		showToast(result)
		return
	end
	for _, c in ipairs(resultsFrame:GetChildren()) do
		if c:IsA("GuiObject") then c:Destroy() end
	end
	for i, name in ipairs(result) do
		local def = Config.Units[name]
		local rar = Config.Rarities[def.Rarity]
		local card = new("Frame", { BackgroundColor3 = rar.Color, BackgroundTransparency = 0.6, LayoutOrder = i, ZIndex = 12 }, resultsFrame)
		corner(card, 10)
		stroke(card, rar.Color, 3)
		-- 3D 角色頭像
		local vp = new("ViewportFrame", {
			Size = UDim2.new(1, -8, 0, 62), Position = UDim2.new(0, 4, 0, 4),
			BackgroundTransparency = 1, Ambient = Color3.fromRGB(190, 180, 200),
			LightDirection = Vector3.new(-0.5, -1, 0.6), ZIndex = 13,
		}, card)
		local vpCam = new("Camera", { FieldOfView = 35, CFrame = CFrame.lookAt(Vector3.new(1.5, 4, -6), Vector3.new(0, 3.4, 0)) }, vp)
		vp.CurrentCamera = vpCam
		TDModels.BuildUnit(name, CFrame.new(), { Static = true }).Parent = vp
		label(card, { Size = UDim2.new(1, -8, 0, 16), Position = UDim2.new(0, 4, 0, 66), Text = rar.DisplayName, TextColor3 = rar.Color, ZIndex = 13 })
		label(card, { Size = UDim2.new(1, -8, 0, 24), Position = UDim2.new(0, 4, 0, 82), Text = def.DisplayName, ZIndex = 13 })
		-- 彈出動畫
		local sizeConstraint = new("UIScale", { Scale = 0 }, card)
		task.delay(i * 0.08, function()
			TweenService:Create(sizeConstraint, TweenInfo.new(0.25, Enum.EasingStyle.Back), { Scale = 1 }):Play()
		end)
	end
end
summon1Btn.MouseButton1Click:Connect(function() doSummon(1) end)
summon10Btn.MouseButton1Click:Connect(function() doSummon(10) end)

----------------------------------------------------------------
-- 角色 / 隊伍視窗
----------------------------------------------------------------
local teamWin = makeWindow("🎒 我的角色（點擊裝備 / 卸下，最多 " .. Config.MaxEquipped .. " 個）", Color3.fromRGB(80, 140, 255))
local invScroll = new("ScrollingFrame", {
	Size = UDim2.new(1, -40, 1, -80), Position = UDim2.new(0, 20, 0, 60),
	BackgroundColor3 = Color3.fromRGB(15, 12, 28), BorderSizePixel = 0,
	ScrollBarThickness = 8, AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.new(),
	ZIndex = 11,
}, teamWin)
corner(invScroll, 10)
new("UIGridLayout", {
	CellSize = UDim2.new(0, 186, 0, 180), CellPadding = UDim2.new(0, 8, 0, 8),
	SortOrder = Enum.SortOrder.LayoutOrder,
}, invScroll)
new("UIPadding", { PaddingTop = UDim.new(0, 8), PaddingLeft = UDim.new(0, 8) }, invScroll)

local function rarityRank(name)
	return table.find(Config.RarityOrder, Config.Units[name].Rarity)
end

local function refreshInventory()
	for _, c in ipairs(invScroll:GetChildren()) do
		if c:IsA("GuiObject") then c:Destroy() end
	end
	local names = {}
	for name in pairs(profile.Units) do
		if Config.Units[name] then table.insert(names, name) end
	end
	table.sort(names, function(a, b)
		if rarityRank(a) ~= rarityRank(b) then return rarityRank(a) > rarityRank(b) end
		return a < b
	end)
	for i, name in ipairs(names) do
		local def = Config.Units[name]
		local rar = Config.Rarities[def.Rarity]
		local equipped = table.find(profile.Equipped, name) ~= nil
		local card = new("Frame", { BackgroundColor3 = Color3.fromRGB(40, 35, 65), LayoutOrder = i, ZIndex = 12 }, invScroll)
		corner(card, 10)
		stroke(card, rar.Color, equipped and 4 or 2)
		local stars = starsOf(name)
		label(card, { Size = UDim2.new(1, -10, 0, 20), Position = UDim2.new(0, 5, 0, 4), Text = ("%s %s  x%d"):format(rar.DisplayName, Config.StarText(stars), profile.Units[name]), TextColor3 = rar.Color, ZIndex = 13 })
		label(card, { Size = UDim2.new(1, -10, 0, 28), Position = UDim2.new(0, 5, 0, 26), Text = def.DisplayName, ZIndex = 13 })
		local lvl = unitLevelOf(name)
		local s = Config.GetStats(name, 1, lvl, stars)
		local info
		if def.Attack == "Farm" then
			info = ("每波收入 ¥%d\n價格 ¥%d  上限 %d"):format(s.Income, def.Cost, def.Limit)
		else
			info = ("%s 傷害 %d  射程 %d\n價格 ¥%d  上限 %d"):format(
				def.Attack == "Splash" and "範圍" or "單體", s.Damage, def.Range, def.Cost, def.Limit)
		end
		label(card, { Size = UDim2.new(1, -10, 0, 40), Position = UDim2.new(0, 5, 0, 56), Text = info, TextColor3 = Color3.fromRGB(200, 200, 220), ZIndex = 13 })

		-- 永久等級 + 經驗條
		local maxed = lvl >= Config.MaxUnitLevel
		local xp = (profile.UnitXP and profile.UnitXP[name]) or 0
		local need = Config.XPToNext(lvl)
		label(card, {
			Size = UDim2.new(1, -10, 0, 16), Position = UDim2.new(0, 5, 0, 100),
			Text = maxed and ("Lv.%d（MAX）"):format(lvl) or ("Lv.%d   XP %d/%d"):format(lvl, xp, need),
			TextColor3 = Color3.fromRGB(255, 225, 90), ZIndex = 13,
		})
		local barBg = new("Frame", {
			Size = UDim2.new(1, -20, 0, 8), Position = UDim2.new(0, 10, 0, 120),
			BackgroundColor3 = Color3.fromRGB(20, 18, 35), BorderSizePixel = 0, ZIndex = 13,
		}, card)
		corner(barBg, 4)
		local barFill = new("Frame", {
			Size = UDim2.fromScale(maxed and 1 or math.clamp(xp / need, 0, 1), 1),
			BackgroundColor3 = Color3.fromRGB(255, 200, 60), BorderSizePixel = 0, ZIndex = 14,
		}, barBg)
		corner(barFill, 4)
		-- 升星按鈕
		local dupes = profile.Units[name] - 1
		local maxStars = stars >= Config.MaxStars
		local starCost = Config.StarCost(stars)
		local canStar = not maxStars and dupes >= starCost
		local starBtn = button(card, {
			Size = UDim2.new(0.5, -12, 0, 36), Position = UDim2.new(0.5, 2, 1, -44),
			BackgroundColor3 = canStar and Color3.fromRGB(255, 170, 40) or Color3.fromRGB(80, 75, 100),
			Text = maxStars and "★MAX" or ("升星 %d/%d"):format(dupes, starCost), ZIndex = 13,
		})
		starBtn.MouseButton1Click:Connect(function()
			local ok, result = StarUpFn:InvokeServer(name)
			if ok then
				showToast(("🌟 %s 升到 %d 星！"):format(def.DisplayName, result))
			elseif result then
				showToast(result)
			end
		end)
		local b = button(card, {
			Size = UDim2.new(0.5, -12, 0, 36), Position = UDim2.new(0, 10, 1, -44),
			BackgroundColor3 = equipped and Color3.fromRGB(200, 70, 70) or Color3.fromRGB(70, 180, 90),
			Text = equipped and "卸下" or "裝備", ZIndex = 13,
		})
		b.MouseButton1Click:Connect(function()
			local ok, err = EquipFn:InvokeServer(name)
			if not ok and err then showToast(err) end
		end)
	end
end

summonOpenBtn.MouseButton1Click:Connect(function()
	teamWin.Visible = false
	summonWin.Visible = not summonWin.Visible
end)
teamOpenBtn.MouseButton1Click:Connect(function()
	summonWin.Visible = false
	teamWin.Visible = not teamWin.Visible
end)

----------------------------------------------------------------
-- 存檔資料
----------------------------------------------------------------
local function applyProfile(data)
	if type(data) ~= "table" then return end
	profile = data
	gemsLabel.Text = "💎 " .. profile.Gems
	if selectedUnit and not table.find(profile.Equipped, selectedUnit) then
		selectUnit(nil)
	end
	refreshHotbar()
	refreshInventory()
end
ProfileUpdated.OnClientEvent:Connect(applyProfile)

task.spawn(function()
	local ls = player:WaitForChild("leaderstats")
	yenValue = ls:WaitForChild("Yen")
	local function refreshYen()
		yenLabel.Text = "💰 ¥" .. yenValue.Value
		refreshHotbar()
	end
	yenValue.Changed:Connect(refreshYen)
	refreshYen()
end)

----------------------------------------------------------------
-- 射程圈
----------------------------------------------------------------
local function makeRangeRing(radius, color)
	local ring = Instance.new("Part")
	ring.Shape = Enum.PartType.Cylinder
	ring.Size = Vector3.new(0.15, radius * 2, radius * 2)
	ring.Anchored = true
	ring.CanCollide = false
	ring.CanQuery = false
	ring.CanTouch = false
	ring.Material = Enum.Material.Neon
	ring.Color = color
	ring.Transparency = 0.75
	ring.Parent = workspace
	return ring
end

local function ringCFrame(pos)
	return CFrame.new(pos.X, 0.2, pos.Z) * CFrame.Angles(0, 0, math.rad(90))
end

----------------------------------------------------------------
-- 放置預覽
----------------------------------------------------------------
local ghost, ghostRing, ghostPos, ghostValid

local function clearGhost()
	if ghost then ghost:Destroy() ghost = nil end
	if ghostRing then ghostRing:Destroy() ghostRing = nil end
	ghostPos = nil
end

selectUnit = function(name)
	clearGhost()
	selectedUnit = name
	if name then
		local def = Config.Units[name]
		-- 用真正的角色模型做半透明預覽
		ghost = TDModels.BuildUnit(name, CFrame.new(0, -50, 0), { Ghost = true })
		ghost.Parent = workspace
		ghostRing = makeRangeRing(math.max(def.Range, 2), rarityColor(name))
		showToast("點擊地面放置「" .. def.DisplayName .. "」（右鍵 / Q 取消）")
	end
	refreshHotbar()
end

local function raycastFrom(ray, includeList)
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Include
	params.FilterDescendantsInstances = includeList
	return workspace:Raycast(ray.Origin, ray.Direction * 1000, params)
end

local function otherUnitPositions()
	local list = {}
	for _, m in ipairs(unitFolder:GetChildren()) do
		table.insert(list, m:GetPivot().Position)
	end
	return list
end

RunService.RenderStepped:Connect(function()
	if not selectedUnit or not ghost then return end
	local mouse = UserInputService:GetMouseLocation()
	local hit = raycastFrom(camera:ViewportPointToRay(mouse.X, mouse.Y), { mapFolder })
	if hit then
		ghostPos = hit.Position
		ghostValid = Config.CheckPlacement(ghostPos, otherUnitPositions())
		local color = ghostValid and Color3.fromRGB(80, 255, 120) or Color3.fromRGB(255, 70, 70)
		ghost:PivotTo(CFrame.new(ghostPos.X, 0, ghostPos.Z))
		local platform = ghost:FindFirstChild("Platform")
		if platform then platform.Color = color end
		ghostRing.CFrame = ringCFrame(ghostPos)
		ghostRing.Color = color
	end
end)

----------------------------------------------------------------
-- 已放置角色資訊面板
----------------------------------------------------------------
local panel = new("Frame", {
	Size = UDim2.new(0, 240, 0, 250),
	Position = UDim2.new(1, -252, 0.5, -125),
	BackgroundColor3 = DARK,
	BackgroundTransparency = 0.1,
	Visible = false,
}, gui)
corner(panel, 12)
local panelStroke = stroke(panel, Color3.new(1, 1, 1), 3)
local panelTitle = label(panel, { Size = UDim2.new(1, -20, 0, 30), Position = UDim2.new(0, 10, 0, 8) })
local panelLevel = label(panel, { Size = UDim2.new(1, -20, 0, 24), Position = UDim2.new(0, 10, 0, 40), TextColor3 = Color3.fromRGB(255, 225, 90) })
local panelStats = label(panel, { Size = UDim2.new(1, -20, 0, 60), Position = UDim2.new(0, 10, 0, 66), TextColor3 = Color3.fromRGB(210, 210, 230) })
local upgradeBtn = button(panel, { Size = UDim2.new(1, -20, 0, 40), Position = UDim2.new(0, 10, 0, 134), BackgroundColor3 = Color3.fromRGB(70, 180, 90) })
local sellBtn = button(panel, { Size = UDim2.new(0.5, -15, 0, 36), Position = UDim2.new(0, 10, 0, 184), BackgroundColor3 = Color3.fromRGB(200, 70, 70) })
local closeBtn = button(panel, { Size = UDim2.new(0.5, -15, 0, 36), Position = UDim2.new(0.5, 5, 0, 184), BackgroundColor3 = Color3.fromRGB(90, 90, 110), Text = "關閉" })

local openModel, openRing, levelConn

local function closePanel()
	panel.Visible = false
	openModel = nil
	if openRing then openRing:Destroy() openRing = nil end
	if levelConn then levelConn:Disconnect() levelConn = nil end
end

local function refreshPanel()
	if not openModel or not openModel.Parent then
		closePanel()
		return
	end
	local name = openModel:GetAttribute("UnitName")
	local level = openModel:GetAttribute("Level")
	local def = Config.Units[name]
	local maxLevel = Config.MaxLevel(name)
	panelStroke.Color = rarityColor(name)
	panelTitle.Text = def.DisplayName
	panelTitle.TextColor3 = rarityColor(name)
	local unitLevel = openModel:GetAttribute("UnitLevel") or 1
	local stars = openModel:GetAttribute("Stars") or 1
	local s = Config.GetStats(name, level, unitLevel, stars)
	panelLevel.Text = ("%s Lv.%d（+%d%%）  強化 %s/%d"):format(
		string.rep("★", stars), unitLevel,
		math.floor((Config.LevelMultiplier(unitLevel) * Config.StarMultiplier(stars) - 1) * 100 + 0.5),
		level >= maxLevel and "MAX" or tostring(level), maxLevel)
	if def.Attack == "Farm" then
		panelStats.Text = ("每波收入 ¥%d"):format(s.Income)
	else
		local extra = ""
		if s.Splash then extra = ("\n範圍半徑 %d"):format(s.Splash) end
		if s.Slow then extra ..= ("\n緩速 %d%% / %.1f 秒"):format((1 - s.Slow) * 100, s.SlowTime) end
		panelStats.Text = ("傷害 %d   射程 %.0f\n攻速 %.2f 秒%s"):format(s.Damage, s.Range, s.Cooldown, extra)
	end
	local cost = Config.GetUpgradeCost(name, level)
	upgradeBtn.Text = cost and ("升級（¥%d）"):format(cost) or "已滿級"
	upgradeBtn.BackgroundColor3 = cost and Color3.fromRGB(70, 180, 90) or Color3.fromRGB(90, 90, 110)
	sellBtn.Text = ("賣出 ¥%d"):format(math.floor(openModel:GetAttribute("Spent") * Config.SellRatio))
	if openRing then openRing:Destroy() openRing = nil end
	if s.Range > 0 then
		openRing = makeRangeRing(s.Range, rarityColor(name))
		openRing.CFrame = ringCFrame(openModel:GetPivot().Position)
	end
end

local function openPanel(model)
	closePanel()
	openModel = model
	levelConn = model.AttributeChanged:Connect(refreshPanel)
	panel.Visible = true
	refreshPanel()
end

upgradeBtn.MouseButton1Click:Connect(function()
	if openModel then UnitAction:FireServer("Upgrade", openModel:GetAttribute("UnitId")) end
end)
sellBtn.MouseButton1Click:Connect(function()
	if openModel then
		UnitAction:FireServer("Sell", openModel:GetAttribute("UnitId"))
		closePanel()
	end
end)
closeBtn.MouseButton1Click:Connect(closePanel)
unitFolder.ChildRemoved:Connect(function(child)
	if child == openModel then closePanel() end
end)

----------------------------------------------------------------
-- 輸入
----------------------------------------------------------------
local function findUnitModel(inst)
	while inst and inst ~= unitFolder do
		if inst:IsA("Model") and inst:GetAttribute("UnitId") then return inst end
		inst = inst.Parent
	end
	return nil
end

UserInputService.InputBegan:Connect(function(input, gameProcessed)
	if gameProcessed then return end

	local isClick = input.UserInputType == Enum.UserInputType.MouseButton1
		or input.UserInputType == Enum.UserInputType.Touch

	if isClick then
		local ray = camera:ScreenPointToRay(input.Position.X, input.Position.Y)
		if selectedUnit then
			local hit = raycastFrom(ray, { mapFolder })
			if hit then
				local pos = hit.Position
				local ok, reason = Config.CheckPlacement(pos, otherUnitPositions())
				if ok then
					UnitAction:FireServer("Place", selectedUnit, pos)
					-- 按住 Shift 可以連續放置
					if not UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) then
						selectUnit(nil)
					end
				else
					showToast(reason)
				end
			end
		else
			local hit = raycastFrom(ray, { unitFolder })
			local model = hit and findUnitModel(hit.Instance)
			if model then
				if model:GetAttribute("Owner") == player.UserId then
					openPanel(model)
				else
					showToast("這是其他玩家的角色")
				end
			end
		end
	elseif input.UserInputType == Enum.UserInputType.MouseButton2 or input.KeyCode == Enum.KeyCode.Q then
		selectUnit(nil)
		closePanel()
	elseif input.KeyCode == Enum.KeyCode.E and openModel then
		UnitAction:FireServer("Upgrade", openModel:GetAttribute("UnitId"))
	else
		local hotkeys = { Enum.KeyCode.One, Enum.KeyCode.Two, Enum.KeyCode.Three, Enum.KeyCode.Four }
		local idx = table.find(hotkeys, input.KeyCode)
		if idx and profile.Equipped[idx] then
			local name = profile.Equipped[idx]
			selectUnit(selectedUnit ~= name and name or nil)
		end
	end
end)

----------------------------------------------------------------
-- 開始
----------------------------------------------------------------
refreshHotbar()
task.spawn(function()
	applyProfile(GetProfileFn:InvokeServer())
end)
