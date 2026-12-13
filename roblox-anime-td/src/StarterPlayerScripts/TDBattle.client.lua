-- TDBattle (LocalScript)  StarterPlayer > StarterPlayerScripts
-- 戰鬥介面：關卡資訊、基地血量、波次、放置角色（可旋轉）、強化面板、小地圖、結算畫面

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local Config = require(ReplicatedStorage:WaitForChild("TDConfig"))
local TDModels = require(ReplicatedStorage:WaitForChild("TDModels"))
local UI = require(ReplicatedStorage:WaitForChild("TDUI"))
local player = Players.LocalPlayer
local camera = workspace.CurrentCamera
local remotes = UI.Remotes
local UnitAction = remotes:WaitForChild("UnitAction")
local T = UI.Theme
local new, label, button, tween = UI.new, UI.label, UI.button, UI.tween
local C = Color3.fromRGB
local matchesFolder = ReplicatedStorage:WaitForChild("Matches")
local arenas = workspace:WaitForChild("Arenas")

local match, arena, origin, worldId -- 目前所在的戰鬥
local selectUnit -- 後面才定義

----------------------------------------------------------------
-- 介面
----------------------------------------------------------------
local hud = new("Frame", { Name = "BattleHud", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Visible = false }, UI.Screen)

-- 上方：關卡資訊
local top = new("Frame", {
	AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 8), Size = UDim2.fromOffset(460, 112),
	BackgroundColor3 = T.Bg, BackgroundTransparency = 0.15,
}, hud)
UI.corner(top, 14)
UI.stroke(top, T.Pink, 2)
UI.autoScale(top)
local mapTitle = label(top, { Size = UDim2.new(1, -20, 0, 26), Position = UDim2.fromOffset(10, 6), TextStrokeTransparency = 0.2 })
local hpBg = new("Frame", { Size = UDim2.new(1, -20, 0, 24), Position = UDim2.fromOffset(10, 36), BackgroundColor3 = C(40, 10, 20) }, top)
UI.corner(hpBg, 8)
local hpFill = new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = T.Green }, hpBg)
UI.corner(hpFill, 8)
UI.gradient(hpFill, C(255, 255, 255), C(190, 190, 190), 90)
local hpText = label(hpBg, { Size = UDim2.new(1, 0, 1, -4), Position = UDim2.fromOffset(0, 2), ZIndex = 2, TextStrokeTransparency = 0.2 })
local waveText = label(top, { Size = UDim2.new(0.5, -15, 0, 24), Position = UDim2.fromOffset(10, 66), TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = T.Gold })
local enemyText = label(top, { Size = UDim2.new(0.5, -15, 0, 24), Position = UDim2.new(0.5, 5, 0, 66), TextXAlignment = Enum.TextXAlignment.Right, TextColor3 = C(255, 150, 150) })
local modText = label(top, { Size = UDim2.new(1, -20, 0, 16), Position = UDim2.fromOffset(10, 92), TextColor3 = T.Red, TextStrokeTransparency = 0.5 })

-- 準備時間
local prep = new("Frame", {
	AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 128), Size = UDim2.fromOffset(300, 92),
	BackgroundColor3 = T.Bg, BackgroundTransparency = 0.2, Visible = false,
}, hud)
UI.corner(prep, 12)
UI.autoScale(prep)
local prepText = label(prep, { Size = UDim2.new(1, -20, 0, 28), Position = UDim2.fromOffset(10, 6) })
local readyBtn = button(prep, { Text = "▶ 開始戰鬥", Size = UDim2.new(1, -20, 0, 44), Position = UDim2.fromOffset(10, 40), Color = T.Green }, function()
	UnitAction:FireServer("Ready")
end)

-- 左上：離開
local leaveBtn = button(hud, { Text = "🚪 離開", Size = UDim2.fromOffset(110, 42), Position = UDim2.fromOffset(12, 12), Color = T.Red })
UI.autoScale(leaveBtn)
local leaveConfirm = 0
leaveBtn.MouseButton1Click:Connect(function()
	if os.clock() - leaveConfirm < 3 then
		UnitAction:FireServer("Leave")
	else
		leaveConfirm = os.clock()
		UI.toast("再按一次「離開」回到大廳（這場不會有獎勵）", "Error")
	end
end)

-- 右上：金錢 / 數量 / 自動跳過
local rightTop = new("Frame", {
	AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -12, 0, 12), Size = UDim2.fromOffset(200, 140), BackgroundTransparency = 1,
}, hud)
UI.autoScale(rightTop)
new("UIListLayout", { Padding = UDim.new(0, 6), HorizontalAlignment = Enum.HorizontalAlignment.Right }, rightTop)
local yenPill = new("Frame", { Size = UDim2.fromOffset(196, 44), BackgroundColor3 = T.Bg, BackgroundTransparency = 0.1, LayoutOrder = 1 }, rightTop)
UI.corner(yenPill, 22)
UI.stroke(yenPill, T.Gold, 2)
local yenText = label(yenPill, { Size = UDim2.new(1, -24, 1, -10), Position = UDim2.fromOffset(12, 5), TextColor3 = T.Gold, TextXAlignment = Enum.TextXAlignment.Right })
local placedText = label(rightTop, { Size = UDim2.fromOffset(196, 22), TextXAlignment = Enum.TextXAlignment.Right, LayoutOrder = 2 })
local autoBtn = button(rightTop, { Text = "自動跳過：關", Size = UDim2.fromOffset(196, 40), Color = C(110, 100, 130), LayoutOrder = 3 })
local autoOn = false
autoBtn.MouseButton1Click:Connect(function()
	autoOn = not autoOn
	UnitAction:FireServer("AutoSkip", autoOn)
	autoBtn.Text = autoOn and "自動跳過：開" or "自動跳過：關"
	UI.setButtonColor(autoBtn, autoOn and T.Green or C(110, 100, 130))
end)

-- 下方：角色欄
local bar = new("Frame", {
	AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -10), Size = UDim2.fromOffset(6 * 96 + 16, 116),
	BackgroundColor3 = T.Bg, BackgroundTransparency = 0.25,
}, hud)
UI.corner(bar, 14)
UI.autoScale(bar)
local barList = new("Frame", { Size = UDim2.new(1, -16, 1, -12), Position = UDim2.fromOffset(8, 6), BackgroundTransparency = 1 }, bar)
new("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, barList)

-- 放置提示
local placeBar = new("Frame", {
	AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -136), Size = UDim2.fromOffset(470, 50),
	BackgroundColor3 = T.Bg, BackgroundTransparency = 0.2, Visible = false,
}, hud)
UI.corner(placeBar, 12)
UI.autoScale(placeBar)
local placeHint = label(placeBar, { Text = "點地面放置　R 旋轉　Q 取消", Size = UDim2.new(0, 200, 1, -14), Position = UDim2.fromOffset(10, 7), TextColor3 = T.Dim })
local placeBtn = button(placeBar, { Text = "放置", Size = UDim2.fromOffset(78, 38), Position = UDim2.new(1, -258, 0, 6), Color = T.Green })
local rotateBtn = button(placeBar, { Text = "旋轉", Size = UDim2.fromOffset(78, 38), Position = UDim2.new(1, -172, 0, 6), Color = T.Blue })
local cancelBtn = button(placeBar, { Text = "取消", Size = UDim2.fromOffset(78, 38), Position = UDim2.new(1, -86, 0, 6), Color = T.Red })

-- 強化面板
local panel = new("Frame", {
	AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 12, 0.5, 10), Size = UDim2.fromOffset(300, 420),
	BackgroundColor3 = T.Bg, BackgroundTransparency = 0.05, Visible = false,
}, hud)
UI.corner(panel, 14)
local panelStroke = UI.stroke(panel, T.Pink, 3)
UI.autoScale(panel)
local pPortraitHolder = new("Frame", { Size = UDim2.fromOffset(84, 84), Position = UDim2.fromOffset(10, 10), BackgroundTransparency = 1 }, panel)
local pName = label(panel, { Size = UDim2.new(1, -150, 0, 26), Position = UDim2.fromOffset(102, 12), TextXAlignment = Enum.TextXAlignment.Left, TextStrokeTransparency = 0.2 })
local pStars = label(panel, { Size = UDim2.new(1, -110, 0, 20), Position = UDim2.fromOffset(102, 40), TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = T.Gold })
local pLevel = label(panel, { Size = UDim2.new(1, -110, 0, 20), Position = UDim2.fromOffset(102, 64), TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = T.Cyan })
button(panel, { Text = "✕", Size = UDim2.fromOffset(34, 34), Position = UDim2.new(1, -42, 0, 8), Color = T.Red }, function() selectUnit(nil) end)
local statRows = {}
for i = 1, 4 do
	local row = new("Frame", { Size = UDim2.new(1, -20, 0, 30), Position = UDim2.fromOffset(10, 102 + (i - 1) * 34), BackgroundColor3 = T.Panel }, panel)
	UI.corner(row, 8)
	statRows[i] = {
		Row = row,
		Name = label(row, { Size = UDim2.new(0.4, 0, 1, -8), Position = UDim2.fromOffset(8, 4), TextXAlignment = Enum.TextXAlignment.Left }),
		Value = label(row, { Size = UDim2.new(0.6, -12, 1, -8), Position = UDim2.new(0.4, 0, 0, 4), TextXAlignment = Enum.TextXAlignment.Right, RichText = true }),
	}
end
local pDamage = label(panel, { Size = UDim2.new(1, -20, 0, 20), Position = UDim2.fromOffset(10, 242), TextColor3 = C(255, 170, 120) })
local targetBtn = button(panel, { Text = "目標：最前", Size = UDim2.new(1, -20, 0, 40), Position = UDim2.fromOffset(10, 270), Color = C(120, 90, 200) })
local upgradeBtn = button(panel, { Text = "強化", Size = UDim2.new(1, -20, 0, 50), Position = UDim2.fromOffset(10, 316), Color = T.Green })
local sellBtn = button(panel, { Text = "賣出", Size = UDim2.new(1, -20, 0, 36), Position = UDim2.fromOffset(10, 372), Color = T.Red })

-- 小地圖
local mini = new("Frame", {
	AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -12, 1, -12), Size = UDim2.fromOffset(180, 180),
	BackgroundColor3 = C(20, 30, 25), BackgroundTransparency = 0.15, ClipsDescendants = true,
}, hud)
UI.corner(mini, 12)
UI.stroke(mini, C(255, 255, 255), 2, 0.4)
UI.autoScale(mini)
local miniPath = new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1 }, mini)
local miniDots = new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ZIndex = 3 }, mini)

----------------------------------------------------------------
-- 工具
----------------------------------------------------------------
local function myYen() return player:GetAttribute("Yen") or 0 end
local function attr(k) return match and match:GetAttribute(k) end

local function unitsFolder() return arena and arena:FindFirstChild("Units") end

local function countMine(name)
	local n = 0
	local f = unitsFolder()
	if f then
		for _, m in ipairs(f:GetChildren()) do
			if m:GetAttribute("Owner") == player.UserId and (not name or m:GetAttribute("UnitName") == name) then n += 1 end
		end
	end
	return n
end

local function otherPositions()
	local list = {}
	local f = unitsFolder()
	if f then
		for _, m in ipairs(f:GetChildren()) do
			if m.PrimaryPart then table.insert(list, m.PrimaryPart.Position - origin) end
		end
	end
	return list
end

local function makeRing(radius, color)
	local ring = new("Part", {
		Shape = Enum.PartType.Cylinder, Size = Vector3.new(0.15, radius * 2, radius * 2), Anchored = true, CanCollide = false,
		CanQuery = false, CanTouch = false, CastShadow = false, Material = Enum.Material.Neon, Color = color, Transparency = 0.75,
	}, workspace)
	return ring
end
local function ringCF(pos)
	return CFrame.new(pos.X, origin.Y + 0.2, pos.Z) * CFrame.Angles(0, 0, math.rad(90))
end

----------------------------------------------------------------
-- 角色欄
----------------------------------------------------------------
local slots = {}
local startPlacing

local function buildBar()
	for _, s in ipairs(slots) do s.Frame:Destroy() end
	slots = {}
	local p = UI.profile()
	if not p then return end
	for i, name in ipairs(p.Equipped) do
		local def = Config.Units[name]
		local rc = UI.rarityColor(name)
		local f = new("TextButton", { Size = UDim2.fromOffset(90, 104), BackgroundColor3 = UI.darker(rc, 0.5), AutoButtonColor = false, Text = "", LayoutOrder = i }, barList)
		UI.corner(f, 10)
		local st = UI.stroke(f, rc, 3)
		UI.portrait(f, name, { Size = UDim2.new(1, -8, 1, -34), Position = UDim2.fromOffset(4, 4) })
		label(f, { Text = tostring(i), Size = UDim2.fromOffset(18, 18), Position = UDim2.fromOffset(6, 4), ZIndex = 3, TextStrokeTransparency = 0 })
		local count = label(f, { Size = UDim2.fromOffset(40, 16), AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -6, 0, 5), ZIndex = 3, TextStrokeTransparency = 0, TextXAlignment = Enum.TextXAlignment.Right })
		local cost = label(f, { Text = "¥" .. def.Cost, Size = UDim2.new(1, -8, 0, 24), Position = UDim2.new(0, 4, 1, -28), TextColor3 = T.Gold, ZIndex = 3, TextStrokeTransparency = 0 })
		local shade = new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = C(0, 0, 0), BackgroundTransparency = 1, ZIndex = 4 }, f)
		UI.corner(shade, 10)
		f.MouseButton1Click:Connect(function() startPlacing(name) end)
		slots[i] = { Frame = f, Name = name, Count = count, Cost = cost, Shade = shade, Stroke = st }
	end
end

local placingName
local function refreshBar()
	local yen = myYen()
	for _, s in ipairs(slots) do
		local def = Config.Units[s.Name]
		local n = countMine(s.Name)
		s.Count.Text = n .. "/" .. def.Limit
		local ok = yen >= def.Cost and n < def.Limit
		s.Shade.BackgroundTransparency = ok and 1 or 0.45
		s.Cost.TextColor3 = yen >= def.Cost and T.Gold or T.Red
		s.Stroke.Color = placingName == s.Name and C(255, 255, 255) or UI.rarityColor(s.Name)
	end
	yenText.Text = "¥ " .. UI.format(yen)
	placedText.Text = ("場上角色 %d / %d"):format(countMine(), Config.MaxPlacedUnits)
end

----------------------------------------------------------------
-- 放置
----------------------------------------------------------------
local ghost, ghostRing, ghostPos, ghostValid
local yaw = 0
local usingTouch = false
local lastTouchPos

local function stopPlacing()
	if ghost then ghost:Destroy() end
	if ghostRing then ghostRing:Destroy() end
	ghost, ghostRing, ghostPos, placingName = nil, nil, nil, nil
	placeBar.Visible = false
	refreshBar()
end

startPlacing = function(name)
	if not match or attr("State") == "Ended" then return end
	if placingName == name then
		stopPlacing()
		return
	end
	stopPlacing()
	local def = Config.Units[name]
	if countMine(name) >= def.Limit then
		return UI.toast(("%s 最多只能放 %d 個"):format(def.DisplayName, def.Limit), "Error")
	end
	if myYen() < def.Cost then
		return UI.toast(("金錢不足！需要 ¥%d"):format(def.Cost), "Error")
	end
	selectUnit(nil)
	placingName = name
	ghost = TDModels.BuildUnit(name, CFrame.new(0, -100, 0), { Ghost = true })
	ghost.Parent = workspace
	local s = Config.GetStats(name, 1, UI.progress(name))
	ghostRing = makeRing(math.max(s.Range, 2), UI.rarityColor(name))
	placeBar.Visible = true
	placeBtn.Visible = usingTouch
	refreshBar()
end

local function screenRaycast(screenPos)
	if not arena then return nil end
	local ray = camera:ViewportPointToRay(screenPos.X, screenPos.Y)
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Include
	params.FilterDescendantsInstances = { arena.Map.Placeable }
	return workspace:Raycast(ray.Origin, ray.Direction * 1000, params)
end

local function updateGhost()
	if not ghost then return end
	local screenPos = usingTouch and lastTouchPos or UserInputService:GetMouseLocation()
	if not screenPos then return end
	local hit = screenRaycast(screenPos)
	if not hit then return end
	ghostPos = Vector3.new(hit.Position.X, origin.Y, hit.Position.Z)
	local ok = Config.CheckPlacement(worldId, ghostPos - origin, otherPositions())
	ghostValid = ok and myYen() >= Config.Units[placingName].Cost
	local color = ghostValid and C(80, 255, 120) or C(255, 70, 70)
	ghost:PivotTo(CFrame.new(ghostPos) * CFrame.Angles(0, yaw, 0))
	local platform = ghost:FindFirstChild("Platform")
	if platform then platform.Color = color end
	ghostRing.CFrame = ringCF(ghostPos)
	ghostRing.Color = color
end

local function confirmPlace()
	if not ghost or not ghostPos then return end
	if not ghostValid then
		local _, reason = Config.CheckPlacement(worldId, ghostPos - origin, otherPositions())
		UI.toast(reason or "金錢不足！", "Error")
		return
	end
	UnitAction:FireServer("Place", placingName, ghostPos, yaw)
	local name = placingName
	stopPlacing()
	-- 按住 Shift 可以連續放
	if UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) then
		task.delay(0.15, function() startPlacing(name) end)
	end
end

local function rotate()
	yaw = (yaw + math.rad(45)) % (math.pi * 2)
	updateGhost()
end
placeBtn.MouseButton1Click:Connect(confirmPlace)
rotateBtn.MouseButton1Click:Connect(rotate)
cancelBtn.MouseButton1Click:Connect(stopPlacing)

----------------------------------------------------------------
-- 選取 / 強化
----------------------------------------------------------------
local selected, selRing, selConn, selPortrait

local function findUnitModel(inst)
	local f = unitsFolder()
	while inst and f do
		if inst.Parent == f then return inst end
		inst = inst.Parent
	end
	return nil
end

local function statsOf(model, level)
	local name = model:GetAttribute("UnitName")
	local prog = { Level = model:GetAttribute("UnitLevel"), Stars = model:GetAttribute("Stars") }
	-- 潛能只有角色主人知道精確值；別人的角色用 B 估算
	if model:GetAttribute("Owner") == player.UserId then prog.Potential = UI.progress(name).Potential end
	return Config.GetStats(name, level, prog)
end

local function refreshPanel()
	local m = selected
	if not m or not m.Parent then
		selectUnit(nil)
		return
	end
	local name = m:GetAttribute("UnitName")
	local def = Config.Units[name]
	local level = m:GetAttribute("Level")
	local max = Config.MaxLevel(name)
	local mine = m:GetAttribute("Owner") == player.UserId
	pName.Text = def.DisplayName
	pName.TextColor3 = UI.rarityColor(name)
	panelStroke.Color = UI.rarityColor(name)
	pStars.Text = Config.StarText(m:GetAttribute("Stars")) .. "　Lv." .. (m:GetAttribute("UnitLevel") or 1)
	pLevel.Text = level >= max and "強化 MAX" or ("強化 %d / %d"):format(level, max)
	local cur = statsOf(m, level)
	local nxt = level < max and statsOf(m, level + 1) or nil
	local function fmt(a, b, f)
		if not nxt then return f(a) end
		return f(a) .. ' <font color="#7CFF9A">→ ' .. f(b) .. "</font>"
	end
	local rows
	if def.Attack == "Farm" then
		rows = { { "💰 每波收入", fmt(cur.Income, nxt and nxt.Income, function(v) return "¥" .. v end) } }
	else
		rows = {
			{ "⚔️ 傷害", fmt(cur.Damage, nxt and nxt.Damage, tostring) },
			{ "🎯 射程", fmt(cur.Range, nxt and nxt.Range, function(v) return ("%.1f"):format(v) end) },
			{ "⏱️ 冷卻", fmt(cur.Cooldown, nxt and nxt.Cooldown, function(v) return ("%.2f"):format(v) end) },
		}
		if cur.Splash then table.insert(rows, { "💥 範圍", tostring(cur.Splash) }) end
		if cur.Slow then table.insert(rows, { "❄️ 緩速", fmt(cur.SlowTime, nxt and nxt.SlowTime, function(v) return ("%.1f 秒"):format(v) end) }) end
	end
	for i, r in ipairs(statRows) do
		local data = rows[i]
		r.Row.Visible = data ~= nil
		if data then
			r.Name.Text = data[1]
			r.Value.Text = data[2]
		end
	end
	pDamage.Text = def.Attack == "Farm" and "" or ("總傷害：%s"):format(UI.format(m:GetAttribute("Damage") or 0))
	targetBtn.Text = "目標：" .. (Config.TargetModeNames[m:GetAttribute("Target")] or "最前")
	targetBtn.Visible = mine and def.Attack ~= "Farm"
	upgradeBtn.Visible = mine
	sellBtn.Visible = mine
	if mine then
		local cost = Config.GetUpgradeCost(name, level)
		if cost then
			upgradeBtn.Text = ("強化　¥%s"):format(UI.format(cost))
			UI.setButtonColor(upgradeBtn, myYen() >= cost and T.Green or C(110, 100, 130))
		else
			upgradeBtn.Text = "已達最高強化"
			UI.setButtonColor(upgradeBtn, C(110, 100, 130))
		end
		sellBtn.Text = ("賣出　+¥%s"):format(UI.format(math.floor((m:GetAttribute("Spent") or 0) * Config.SellRatio)))
	end
	if selRing then
		selRing.Size = Vector3.new(0.15, cur.Range * 2, cur.Range * 2)
	end
end

selectUnit = function(m)
	if selConn then selConn:Disconnect() selConn = nil end
	if selRing then selRing:Destroy() selRing = nil end
	selected = m
	if not m then
		panel.Visible = false
		return
	end
	local name = m:GetAttribute("UnitName")
	if selPortrait then selPortrait:Destroy() end
	selPortrait = UI.portrait(pPortraitHolder, name)
	UI.corner(selPortrait, 10)
	selRing = makeRing(1, UI.rarityColor(name))
	if m.PrimaryPart then selRing.CFrame = ringCF(m.PrimaryPart.Position) end
	selConn = m.AttributeChanged:Connect(refreshPanel)
	panel.Visible = true
	UI.pop(panel, 0.85)
	refreshPanel()
end

targetBtn.MouseButton1Click:Connect(function()
	if selected then UnitAction:FireServer("Target", selected:GetAttribute("UnitId")) end
end)
upgradeBtn.MouseButton1Click:Connect(function()
	if selected then UnitAction:FireServer("Upgrade", selected:GetAttribute("UnitId")) end
end)
sellBtn.MouseButton1Click:Connect(function()
	if selected then
		UnitAction:FireServer("Sell", selected:GetAttribute("UnitId"))
		selectUnit(nil)
	end
end)

----------------------------------------------------------------
-- 輸入
----------------------------------------------------------------
local function clickAt(screenPos)
	if ghost then
		if usingTouch then
			lastTouchPos = screenPos
			updateGhost()
		else
			confirmPlace()
		end
		return
	end
	local ray = camera:ViewportPointToRay(screenPos.X, screenPos.Y)
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Include
	params.FilterDescendantsInstances = { unitsFolder() }
	local hit = workspace:Raycast(ray.Origin, ray.Direction * 1000, params)
	local m = hit and findUnitModel(hit.Instance)
	if m then selectUnit(m) elseif selected then selectUnit(nil) end
end

UserInputService.InputBegan:Connect(function(input, processed)
	if not match then return end
	if input.UserInputType == Enum.UserInputType.Touch then usingTouch = true end
	if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.MouseButton1 then usingTouch = false end
	if processed then return end
	if input.UserInputType == Enum.UserInputType.MouseButton1 then
		clickAt(UserInputService:GetMouseLocation())
	elseif input.UserInputType == Enum.UserInputType.Touch then
		local inset = game:GetService("GuiService"):GetGuiInset()
		clickAt(Vector2.new(input.Position.X, input.Position.Y + inset.Y))
	elseif input.KeyCode == Enum.KeyCode.R and ghost then
		rotate()
	elseif input.KeyCode == Enum.KeyCode.Q or input.UserInputType == Enum.UserInputType.MouseButton2 then
		if ghost then stopPlacing() end
	elseif input.KeyCode == Enum.KeyCode.F and selected then
		UnitAction:FireServer("Upgrade", selected:GetAttribute("UnitId"))
	else
		local idx = input.KeyCode.Value - Enum.KeyCode.One.Value + 1
		if idx >= 1 and idx <= #slots then startPlacing(slots[idx].Name) end
	end
end)

RunService.RenderStepped:Connect(function()
	if not match then return end
	if ghost then updateGhost() end
	if selRing and selected and selected.PrimaryPart then selRing.CFrame = ringCF(selected.PrimaryPart.Position) end
end)

----------------------------------------------------------------
-- 小地圖
----------------------------------------------------------------
local MINI_SCALE = 180 / (Config.MapSize + 20)
local function miniPos(localPos)
	return UDim2.fromOffset(90 + localPos.X * MINI_SCALE, 90 + localPos.Z * MINI_SCALE)
end

local function buildMinimap()
	miniPath:ClearAllChildren()
	miniDots:ClearAllChildren()
	local world = Config.Worlds[worldId]
	mini.BackgroundColor3 = UI.darker(world.Color, 0.75)
	local wp = world.Waypoints
	for i = 1, #wp - 1 do
		local a, b = wp[i], wp[i + 1]
		local mid = (a + b) / 2
		local len = (b - a).Magnitude * MINI_SCALE + 6
		local seg = new("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5), Position = miniPos(mid), Size = UDim2.fromOffset(len, 6),
			Rotation = math.deg(math.atan2(b.Z - a.Z, b.X - a.X)), BackgroundColor3 = C(220, 210, 190), BorderSizePixel = 0,
		}, miniPath)
		UI.corner(seg, 3)
	end
	local function marker(pos, color, size)
		local m = new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = miniPos(pos), Size = UDim2.fromOffset(size, size), BackgroundColor3 = color, ZIndex = 2 }, miniPath)
		UI.corner(m, size)
		UI.stroke(m, C(255, 255, 255), 1)
	end
	marker(wp[1], C(170, 80, 255), 12)
	marker(wp[#wp], C(90, 220, 255), 14)
end

local dotPool = {}
local function dot(i, color, size)
	local d = dotPool[i]
	if not d then
		d = new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), BorderSizePixel = 0, ZIndex = 3 }, miniDots)
		UI.corner(d, 6)
		dotPool[i] = d
	end
	d.Visible = true
	d.BackgroundColor3 = color
	d.Size = UDim2.fromOffset(size, size)
	return d
end

task.spawn(function()
	while true do
		task.wait(0.1)
		if match and arena then
			local i = 0
			local enemies = arena:FindFirstChild("Enemies")
			if enemies then
				for _, e in ipairs(enemies:GetChildren()) do
					if e:IsA("BasePart") then
						i += 1
						dot(i, C(255, 70, 70), e.Size.X >= 5 and 10 or 5).Position = miniPos(e.Position - origin)
					end
				end
			end
			local f = unitsFolder()
			if f then
				for _, m in ipairs(f:GetChildren()) do
					if m.PrimaryPart then
						i += 1
						local mine = m:GetAttribute("Owner") == player.UserId
						dot(i, mine and C(90, 200, 255) or C(120, 255, 140), 6).Position = miniPos(m.PrimaryPart.Position - origin)
					end
				end
			end
			local char = player.Character
			if char and char.PrimaryPart then
				i += 1
				dot(i, C(255, 255, 255), 8).Position = miniPos(char.PrimaryPart.Position - origin)
			end
			for j = i + 1, #dotPool do dotPool[j].Visible = false end
		end
	end
end)

----------------------------------------------------------------
-- 關卡資訊更新
----------------------------------------------------------------
local results -- 結算畫面
local function closeResults()
	if results then results:Destroy() results = nil end
end

local function refreshTop()
	if not match then return end
	local diff = Config.Difficulties[attr("Difficulty")]
	mapTitle.Text = ("%s・Act %d（%s）"):format(attr("MapName"), attr("Act"), diff and diff.DisplayName or "")
	local hp, max = attr("BaseHealth") or 0, attr("BaseMax") or 100
	hpText.Text = ("🏯 基地 %d / %d"):format(hp, max)
	local k = math.clamp(hp / max, 0, 1)
	tween(hpFill, 0.25, { Size = UDim2.fromScale(k, 1) })
	hpFill.BackgroundColor3 = k > 0.5 and T.Green or (k > 0.25 and T.Gold or T.Red)
	local state = attr("State")
	waveText.Text = ("🌊 第 %d / %d 波"):format(attr("Wave") or 0, attr("TotalWaves") or 0)
	enemyText.Text = ("👾 剩餘 %d"):format(attr("EnemiesLeft") or 0)
	local mod = Config.Modifiers[attr("Modifier") or ""]
	modText.Text = mod and ("⚠️ 挑戰規則：%s（%s）"):format(mod.DisplayName, mod.Description) or ""
	prep.Visible = state == "Prep"
	if state == "Prep" then
		local ready = player:GetAttribute("Ready")
		prepText.Text = ("⏳ 準備時間 %d 秒"):format(attr("Countdown") or 0)
		readyBtn.Text = ready and "等待隊友…" or "▶ 開始戰鬥"
		UI.setButtonColor(readyBtn, ready and C(110, 100, 130) or T.Green)
		closeResults()
	end
	if state == "Ended" and ghost then stopPlacing() end
end

----------------------------------------------------------------
-- 結算畫面
----------------------------------------------------------------
local function showResults(r)
	closeResults()
	selectUnit(nil)
	stopPlacing()
	local ov = new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = C(0, 0, 0), BackgroundTransparency = 0.45, ZIndex = 40 }, UI.Overlay)
	results = ov
	local color = r.Won and T.Gold or C(130, 130, 160)
	local box = new("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(660, 540), BackgroundColor3 = T.Bg, ZIndex = 41,
	}, ov)
	UI.corner(box, 18)
	UI.stroke(box, color, 4)
	UI.autoScale(box)
	UI.pop(box, 0.6)
	local title = label(box, { Text = r.Won and "🎉 勝利！" or "💀 戰敗…", Size = UDim2.new(1, -40, 0, 60), Position = UDim2.fromOffset(20, 14), TextColor3 = color, ZIndex = 42, TextStrokeTransparency = 0 })
	UI.gradient(title, C(255, 255, 255), r.Won and C(255, 200, 80) or C(160, 160, 190), 90)
	label(box, {
		Text = ("%s・Act %d（%s）　波數 %d / %d　擊倒 %d"):format(r.MapName, r.Act, Config.Difficulties[r.Difficulty].DisplayName, r.Waves, r.TotalWaves, r.Kills),
		Size = UDim2.new(1, -40, 0, 24), Position = UDim2.fromOffset(20, 78), TextColor3 = T.Dim, ZIndex = 42,
	})
	-- 獎勵
	local rewardRow = new("Frame", { Size = UDim2.new(1, -40, 0, 70), Position = UDim2.fromOffset(20, 112), BackgroundTransparency = 1, ZIndex = 42 }, box)
	new("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 10), HorizontalAlignment = Enum.HorizontalAlignment.Center }, rewardRow)
	local function reward(icon, text, c)
		local f = new("Frame", { Size = UDim2.fromOffset(150, 70), BackgroundColor3 = T.Panel, ZIndex = 42 }, rewardRow)
		UI.corner(f, 12)
		UI.stroke(f, c, 2)
		label(f, { Text = icon, Size = UDim2.new(1, 0, 0, 30), Position = UDim2.fromOffset(0, 4), ZIndex = 43 })
		label(f, { Text = text, Size = UDim2.new(1, -10, 0, 26), Position = UDim2.fromOffset(5, 38), TextColor3 = c, ZIndex = 43 })
		UI.pop(f, 0.3)
	end
	reward("💎", "+" .. r.Gems, C(120, 220, 255))
	reward("⭐", "+" .. r.XP .. " 經驗", T.Gold)
	if r.Cubes > 0 then reward("🧊", "+" .. r.Cubes, T.Cyan) end
	local tags = {}
	if r.FirstClear then table.insert(tags, "🏅 首次通關！") end
	if r.Challenge then table.insert(tags, "🔥 每日挑戰獎勵已領取") end
	if r.LevelUps > 0 then table.insert(tags, "🎊 玩家升級！") end
	label(box, { Text = table.concat(tags, "　"), Size = UDim2.new(1, -40, 0, 24), Position = UDim2.fromOffset(20, 190), TextColor3 = T.Pink, ZIndex = 42 })
	-- 角色經驗 / 傷害
	label(box, { Text = "角色經驗與傷害", Size = UDim2.new(1, -40, 0, 22), Position = UDim2.fromOffset(20, 222), TextColor3 = T.Dim, ZIndex = 42, TextXAlignment = Enum.TextXAlignment.Left })
	local unitRow = new("Frame", { Size = UDim2.new(1, -40, 0, 170), Position = UDim2.fromOffset(20, 248), BackgroundTransparency = 1, ZIndex = 42 }, box)
	new("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 8), HorizontalAlignment = Enum.HorizontalAlignment.Center }, unitRow)
	for _, u in ipairs(r.Units) do
		local f = new("Frame", { Size = UDim2.fromOffset(96, 170), BackgroundColor3 = UI.darker(UI.rarityColor(u.Name), 0.5), ZIndex = 42 }, unitRow)
		UI.corner(f, 10)
		UI.stroke(f, UI.rarityColor(u.Name), 2)
		UI.portrait(f, u.Name, { Size = UDim2.new(1, -8, 0, 90), Position = UDim2.fromOffset(4, 4), ZIndex = 43 })
		label(f, { Text = "Lv." .. u.Level, Size = UDim2.new(1, -8, 0, 20), Position = UDim2.fromOffset(4, 98), ZIndex = 43 })
		label(f, { Text = u.LevelUp and "⬆ 升級！" or ("+" .. u.XP .. " XP"), Size = UDim2.new(1, -8, 0, 20), Position = UDim2.fromOffset(4, 120), TextColor3 = u.LevelUp and T.Gold or T.Cyan, ZIndex = 43 })
		label(f, { Text = "⚔ " .. UI.format(r.Damage[u.Name] or 0), Size = UDim2.new(1, -8, 0, 18), Position = UDim2.fromOffset(4, 144), TextColor3 = C(255, 170, 120), ZIndex = 43 })
	end
	local timer = label(box, { Text = "", Size = UDim2.new(1, -40, 0, 20), Position = UDim2.new(0, 20, 1, -96), TextColor3 = T.Dim, ZIndex = 42 })
	local again = button(box, { Text = "🔁 再玩一次", Size = UDim2.new(0.5, -30, 0, 56), Position = UDim2.new(0, 20, 1, -70), Color = T.Blue, ZIndex = 42 })
	button(box, { Text = "🏠 回到大廳", Size = UDim2.new(0.5, -30, 0, 56), Position = UDim2.new(0.5, 10, 1, -70), Color = T.Pink, ZIndex = 42 }, function()
		UnitAction:FireServer("Leave")
	end)
	again.MouseButton1Click:Connect(function()
		UnitAction:FireServer("Replay")
		again.Text = "等待隊友…"
		UI.setButtonColor(again, C(110, 100, 130))
	end)
	task.spawn(function()
		for t = 30, 0, -1 do
			if results ~= ov then return end
			timer.Text = ("%d 秒後自動回到大廳"):format(t)
			task.wait(1)
		end
	end)
end

remotes.MatchEvent.OnClientEvent:Connect(function(kind, info)
	if kind == "Result" then
		showResults(info)
	elseif kind == "WaveDone" then
		UI.toast(("✅ 第 %d 波完成！+¥%d"):format(info.Wave, info.Yen), "Good")
	end
end)

----------------------------------------------------------------
-- 進入 / 離開戰鬥
----------------------------------------------------------------
local matchConns = {}
local function leaveMatch()
	for _, c in ipairs(matchConns) do c:Disconnect() end
	matchConns = {}
	stopPlacing()
	selectUnit(nil)
	closeResults()
	match, arena = nil, nil
	hud.Visible = false
end

local function enterMatch(id)
	leaveMatch()
	match = matchesFolder:WaitForChild(id, 10)
	arena = arenas:WaitForChild(id, 10)
	if not match or not arena or player:GetAttribute("MatchId") ~= id then
		match, arena = nil, nil
		return
	end
	arena:WaitForChild("Map"):WaitForChild("Placeable")
	origin = match:GetAttribute("Origin")
	worldId = match:GetAttribute("WorldId")
	hud.Visible = true
	autoOn = player:GetAttribute("AutoSkip") == true
	autoBtn.Text = autoOn and "自動跳過：開" or "自動跳過：關"
	UI.setButtonColor(autoBtn, autoOn and T.Green or C(110, 100, 130))
	buildBar()
	buildMinimap()
	refreshTop()
	refreshBar()
	table.insert(matchConns, match.AttributeChanged:Connect(refreshTop))
	table.insert(matchConns, player:GetAttributeChangedSignal("Yen"):Connect(function()
		refreshBar()
		if selected then refreshPanel() end
	end))
	table.insert(matchConns, player:GetAttributeChangedSignal("Placed"):Connect(refreshBar))
	table.insert(matchConns, player:GetAttributeChangedSignal("Ready"):Connect(refreshTop))
	local uf = arena:WaitForChild("Units")
	table.insert(matchConns, uf.ChildAdded:Connect(function() task.defer(refreshBar) end))
	table.insert(matchConns, uf.ChildRemoved:Connect(function(m)
		if m == selected then selectUnit(nil) end
		task.defer(refreshBar)
	end))
end

player:GetAttributeChangedSignal("MatchId"):Connect(function()
	local id = player:GetAttribute("MatchId")
	if id then enterMatch(id) else leaveMatch() end
end)
UI.onProfile(function()
	if match and #slots == 0 then buildBar() refreshBar() end
end)
if player:GetAttribute("MatchId") then enterMatch(player:GetAttribute("MatchId")) end
