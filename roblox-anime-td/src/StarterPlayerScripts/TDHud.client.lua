-- TDHud (LocalScript)  StarterPlayer > StarterPlayerScripts
-- 大廳介面：頂部資訊、左右功能鍵、隊伍欄、角色收藏、召喚、潛能、組隊選關、傳送畫面

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local ProximityPromptService = game:GetService("ProximityPromptService")
local Debris = game:GetService("Debris")

local Config = require(ReplicatedStorage:WaitForChild("TDConfig"))
local UI = require(ReplicatedStorage:WaitForChild("TDUI"))
local player = Players.LocalPlayer
local remotes = UI.Remotes
local T = UI.Theme
local new, label, button, tween = UI.new, UI.label, UI.button, UI.tween
local C = Color3.fromRGB

local function profile() return UI.profile() end

----------------------------------------------------------------
-- 大廳 HUD 容器（進入戰鬥時整個藏起來）
----------------------------------------------------------------
local hud = new("Frame", { Name = "LobbyHud", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1 }, UI.Screen)

-- 左上：玩家等級
local profileBar = new("Frame", {
	Position = UDim2.fromOffset(12, 12), Size = UDim2.fromOffset(310, 66), BackgroundColor3 = T.Bg, BackgroundTransparency = 0.15,
}, hud)
UI.corner(profileBar, 14)
UI.stroke(profileBar, T.Pink, 2)
UI.autoScale(profileBar)
local lvBadge = new("Frame", { Size = UDim2.fromOffset(54, 54), Position = UDim2.fromOffset(6, 6), BackgroundColor3 = T.Pink }, profileBar)
UI.corner(lvBadge, 27)
UI.gradient(lvBadge, C(255, 170, 210), C(220, 70, 140))
UI.stroke(lvBadge, C(255, 255, 255), 2)
local lvText = label(lvBadge, { Size = UDim2.new(1, -10, 0, 30), Position = UDim2.fromOffset(5, 12), Text = "1" })
label(lvBadge, { Size = UDim2.new(1, 0, 0, 12), Position = UDim2.fromOffset(0, 4), Text = "LV", TextColor3 = C(255, 230, 240) })
label(profileBar, {
	Text = player.DisplayName, Size = UDim2.new(1, -76, 0, 24), Position = UDim2.fromOffset(68, 6), TextXAlignment = Enum.TextXAlignment.Left,
})
local xpBg = new("Frame", { Size = UDim2.new(1, -78, 0, 18), Position = UDim2.fromOffset(68, 38), BackgroundColor3 = C(20, 16, 30) }, profileBar)
UI.corner(xpBg, 9)
local xpFill = new("Frame", { Size = UDim2.fromScale(0, 1), BackgroundColor3 = T.Cyan }, xpBg)
UI.corner(xpFill, 9)
UI.gradient(xpFill, C(120, 255, 240), C(40, 170, 200), 0)
local xpText = label(xpBg, { Size = UDim2.fromScale(1, 1), Text = "0 / 100", TextStrokeTransparency = 0.2, ZIndex = 2 })

-- 上方：跑馬燈公告
local marquee = new("Frame", {
	AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 10), Size = UDim2.fromOffset(560, 32),
	BackgroundColor3 = T.Bg, BackgroundTransparency = 0.3, ClipsDescendants = true,
}, hud)
UI.corner(marquee, 16)
UI.autoScale(marquee)
local marqueeText = label(marquee, {
	Text = Config.Announcement, Size = UDim2.new(0, 900, 1, -8), Position = UDim2.new(1, 0, 0, 4), TextScaled = false, TextSize = 20,
	TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = C(255, 230, 245),
})
task.spawn(function()
	while true do
		marqueeText.Position = UDim2.new(1, 0, 0, 4)
		tween(marqueeText, 16, { Position = UDim2.new(0, -900, 0, 4) }, Enum.EasingStyle.Linear).Completed:Wait()
	end
end)

-- 右上：貨幣
local currency = new("Frame", {
	AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -12, 0, 12), Size = UDim2.fromOffset(200, 86), BackgroundTransparency = 1,
}, hud)
UI.autoScale(currency)
new("UIListLayout", { Padding = UDim.new(0, 6), HorizontalAlignment = Enum.HorizontalAlignment.Right }, currency)
local function pill(icon, color)
	local f = new("Frame", { Size = UDim2.fromOffset(190, 38), BackgroundColor3 = T.Bg, BackgroundTransparency = 0.15 }, currency)
	UI.corner(f, 19)
	UI.stroke(f, color, 2)
	label(f, { Text = icon, Size = UDim2.fromOffset(30, 30), Position = UDim2.fromOffset(6, 4) })
	return label(f, { Text = "0", Size = UDim2.new(1, -50, 0, 26), Position = UDim2.fromOffset(40, 6), TextXAlignment = Enum.TextXAlignment.Right, TextColor3 = color })
end
local gemsText = pill("💎", C(120, 220, 255))
local cubesText = pill("🧊", C(120, 255, 220))

-- 左右功能鍵
local function sideColumn(anchorX, x)
	local col = new("Frame", {
		AnchorPoint = Vector2.new(anchorX, 0.5), Position = UDim2.new(anchorX, x, 0.5, -20), Size = UDim2.fromOffset(92, 420), BackgroundTransparency = 1,
	}, hud)
	UI.autoScale(col)
	new("UIListLayout", { Padding = UDim.new(0, 8), VerticalAlignment = Enum.VerticalAlignment.Center }, col)
	return col
end
local leftCol = sideColumn(0, 12)
local rightCol = sideColumn(1, -12)

local function sideButton(col, icon, text, color, onClick)
	local b = button(col, { Text = "", Size = UDim2.fromOffset(88, 74), Color = color, Radius = 14 }, onClick)
	label(b, { Text = icon, Size = UDim2.new(1, 0, 0, 34), Position = UDim2.fromOffset(0, -2) })
	label(b, { Text = text, Size = UDim2.new(1, 0, 0, 22), Position = UDim2.new(0, 0, 1, -24), TextStrokeTransparency = 0.3 })
	return b
end

local function teleport(pos)
	local char = player.Character
	if char then char:PivotTo(CFrame.new(pos)) end
end

-- 隊伍欄（下方）
local teamBar = new("Frame", {
	AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -12), Size = UDim2.fromOffset(6 * 92 + 20, 118),
	BackgroundColor3 = T.Bg, BackgroundTransparency = 0.25,
}, hud)
UI.corner(teamBar, 16)
UI.stroke(teamBar, C(255, 255, 255), 1, 0.7)
UI.autoScale(teamBar)
label(teamBar, { Text = "我的隊伍", Size = UDim2.fromOffset(140, 20), Position = UDim2.fromOffset(12, 4), TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = T.Dim })
local hint = label(teamBar, {
	Text = "➡ 走到東邊的「冒險之門」開始戰鬥", Size = UDim2.fromOffset(330, 20), AnchorPoint = Vector2.new(1, 0),
	Position = UDim2.new(1, -12, 0, 4), TextXAlignment = Enum.TextXAlignment.Right, TextColor3 = T.Gold,
})
local slotHolder = new("Frame", { Size = UDim2.new(1, -20, 0, 88), Position = UDim2.fromOffset(10, 26), BackgroundTransparency = 1 }, teamBar)
new("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 6) }, slotHolder)

----------------------------------------------------------------
-- 角色卡（收藏與隊伍共用）
----------------------------------------------------------------
local function unitCard(parent, name, size, onClick)
	local def = Config.Units[name]
	local rc = UI.rarityColor(name)
	local card = new("TextButton", {
		Name = name, Size = size, BackgroundColor3 = UI.darker(rc, 0.5), AutoButtonColor = false, Text = "",
	}, parent)
	UI.corner(card, 10)
	local st = UI.stroke(card, rc, 3)
	UI.portrait(card, name, { Size = UDim2.new(1, -8, 1, -30), Position = UDim2.fromOffset(4, 4), ZIndex = 1 })
	local nameL = label(card, {
		Text = def.DisplayName:match("・(.+)") or def.DisplayName, Size = UDim2.new(1, -6, 0, 20), Position = UDim2.new(0, 3, 1, -24),
		TextColor3 = UI.lighter(rc, 0.4), ZIndex = 2, TextStrokeTransparency = 0.2,
	})
	local lv = label(card, {
		Text = "Lv.1", Size = UDim2.fromOffset(46, 16), Position = UDim2.fromOffset(6, 6), TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 3, TextStrokeTransparency = 0,
	})
	local stars = label(card, {
		Text = "★", Size = UDim2.new(1, -12, 0, 14), Position = UDim2.new(0, 6, 1, -40), TextXAlignment = Enum.TextXAlignment.Left,
		TextColor3 = T.Gold, ZIndex = 3, TextStrokeTransparency = 0,
	})
	local badge = label(card, {
		Text = "", Size = UDim2.fromOffset(26, 18), AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -4, 0, 4),
		ZIndex = 3, TextColor3 = T.Green, TextStrokeTransparency = 0,
	})
	if onClick then card.MouseButton1Click:Connect(function() onClick(name) end) end
	return { Card = card, Lv = lv, Stars = stars, Badge = badge, Name = nameL, Stroke = st }
end

local function updateCard(c, name)
	local p = profile()
	local prog = UI.progress(name)
	c.Lv.Text = "Lv." .. prog.Level
	c.Stars.Text = string.rep("★", prog.Stars)
	c.Badge.Text = (p and table.find(p.Equipped, name)) and "✔" or ""
end

----------------------------------------------------------------
-- 角色收藏視窗
----------------------------------------------------------------
local unitsWin = UI.window("Units", "📖 角色收藏", UDim2.fromOffset(940, 580), T.Pink)
local uc = unitsWin.Content
local search = new("TextBox", {
	Size = UDim2.fromOffset(300, 36), BackgroundColor3 = T.Panel, PlaceholderText = "🔍 搜尋角色名稱", Text = "", ClearTextOnFocus = false,
	Font = UI.Font, TextScaled = true, TextColor3 = T.Light, PlaceholderColor3 = T.Dim, ZIndex = 12,
}, uc)
UI.corner(search, 10)
new("UIPadding", { PaddingLeft = UDim.new(0, 10), PaddingTop = UDim.new(0, 6), PaddingBottom = UDim.new(0, 6) }, search)
local SORTS = { { "Rarity", "稀有度" }, { "Level", "等級" }, { "Name", "名稱" } }
local sortIndex = 1
local sortBtn = button(uc, { Text = "排序：稀有度", Size = UDim2.fromOffset(150, 36), Position = UDim2.fromOffset(310, 0), Color = T.Blue, ZIndex = 12 })
local countText = label(uc, {
	Text = "", Size = UDim2.fromOffset(100, 30), Position = UDim2.fromOffset(470, 3), TextColor3 = T.Dim, ZIndex = 12,
	TextXAlignment = Enum.TextXAlignment.Left,
})
local grid = new("ScrollingFrame", {
	Size = UDim2.new(0, 560, 1, -46), Position = UDim2.fromOffset(0, 46), BackgroundColor3 = T.Panel, BackgroundTransparency = 0.3,
	ScrollBarThickness = 6, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, ZIndex = 11, BorderSizePixel = 0,
}, uc)
UI.corner(grid, 12)
new("UIGridLayout", { CellSize = UDim2.fromOffset(100, 128), CellPadding = UDim2.fromOffset(8, 8), SortOrder = Enum.SortOrder.LayoutOrder }, grid)
new("UIPadding", { PaddingLeft = UDim.new(0, 8), PaddingTop = UDim.new(0, 8), PaddingRight = UDim.new(0, 8), PaddingBottom = UDim.new(0, 8) }, grid)

-- 右邊：角色詳細
local detail = new("Frame", {
	Size = UDim2.new(1, -572, 1, 0), Position = UDim2.fromOffset(572, 0), BackgroundColor3 = T.Panel, ZIndex = 11,
}, uc)
UI.corner(detail, 12)
local detailEmpty = label(detail, { Text = "點選左邊的角色查看詳細資料", Size = UDim2.new(1, -20, 0, 26), Position = UDim2.new(0, 10, 0.5, -13), TextColor3 = T.Dim, ZIndex = 12 })
local detailBody = new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Visible = false, ZIndex = 12 }, detail)

local selectedUnit
local detailPortrait
local dName = label(detailBody, { Size = UDim2.new(1, -20, 0, 30), Position = UDim2.fromOffset(10, 8), ZIndex = 13, TextStrokeTransparency = 0.2 })
local dRarity = label(detailBody, { Size = UDim2.new(1, -20, 0, 20), Position = UDim2.fromOffset(10, 38), ZIndex = 13 })
local vpHolder = new("Frame", { Size = UDim2.new(0, 150, 0, 170), Position = UDim2.fromOffset(10, 64), BackgroundTransparency = 1, ZIndex = 12 }, detailBody)
local viewBtn = button(detailBody, { Text = "👁 查看", Size = UDim2.fromOffset(70, 26), Position = UDim2.fromOffset(84, 204), Color = T.Pink, ZIndex = 15 })
viewBtn.MouseButton1Click:Connect(function()
	if selectedUnit then UI.showcase(selectedUnit) end
end)
local statsBox = new("Frame", { Size = UDim2.new(1, -176, 0, 170), Position = UDim2.fromOffset(168, 64), BackgroundTransparency = 1, ZIndex = 12 }, detailBody)
new("UIListLayout", { Padding = UDim.new(0, 2) }, statsBox)
local statLines = {}
for i = 1, 7 do
	statLines[i] = label(statsBox, { Size = UDim2.new(1, 0, 0, 22), TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 13, LayoutOrder = i, TextStrokeTransparency = 0.8 })
end
-- 等級經驗
local dLevel = label(detailBody, { Size = UDim2.new(1, -20, 0, 20), Position = UDim2.fromOffset(10, 242), TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 13 })
local dXpBg = new("Frame", { Size = UDim2.new(1, -20, 0, 10), Position = UDim2.fromOffset(10, 266), BackgroundColor3 = C(20, 16, 30), ZIndex = 13 }, detailBody)
UI.corner(dXpBg, 5)
local dXpFill = new("Frame", { Size = UDim2.fromScale(0, 1), BackgroundColor3 = T.Cyan, ZIndex = 14 }, dXpBg)
UI.corner(dXpFill, 5)
-- 星級
local dStars = label(detailBody, { Size = UDim2.new(1, -20, 0, 24), Position = UDim2.fromOffset(10, 284), TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = T.Gold, ZIndex = 13 })
local dDupes = label(detailBody, { Size = UDim2.new(1, -20, 0, 18), Position = UDim2.fromOffset(10, 308), TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = T.Dim, ZIndex = 13 })
-- 潛能
label(detailBody, { Text = "潛能", Size = UDim2.new(0, 60, 0, 20), Position = UDim2.fromOffset(10, 334), TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = T.Dim, ZIndex = 13 })
local potChips = {}
for i, s in ipairs(Config.PotentialStats) do
	local chip = new("Frame", { Size = UDim2.fromOffset(100, 30), Position = UDim2.fromOffset(10 + (i - 1) * 106, 356), BackgroundColor3 = T.Card, ZIndex = 13 }, detailBody)
	UI.corner(chip, 8)
	label(chip, { Text = s.Icon .. s.Name, Size = UDim2.new(0.6, 0, 1, -8), Position = UDim2.fromOffset(4, 4), ZIndex = 14, TextXAlignment = Enum.TextXAlignment.Left })
	potChips[s.Key] = label(chip, { Text = "B", Size = UDim2.new(0.4, -6, 1, -6), Position = UDim2.new(0.6, 0, 0, 3), ZIndex = 14, TextStrokeTransparency = 0 })
end
local equipBtn = button(detailBody, { Text = "加入隊伍", Size = UDim2.new(0.5, -15, 0, 42), Position = UDim2.new(0, 10, 1, -52), Color = T.Green, ZIndex = 13 })
local starBtn = button(detailBody, { Text = "升星", Size = UDim2.new(0.5, -15, 0, 42), Position = UDim2.new(0.5, 5, 1, -52), Color = T.Gold, ZIndex = 13 })
local rerollBtn = button(detailBody, { Text = "🧊 重骰潛能", Size = UDim2.new(1, -20, 0, 36), Position = UDim2.new(0, 10, 1, -96), Color = C(60, 190, 180), ZIndex = 13 })

local ATTACK_NAMES = { Single = "單體攻擊", Splash = "範圍攻擊", Farm = "每波產錢" }

local function refreshDetail()
	local name = selectedUnit
	local p = profile()
	if not name or not p or not p.Units[name] then
		detailBody.Visible = false
		detailEmpty.Visible = true
		return
	end
	detailBody.Visible = true
	detailEmpty.Visible = false
	local def = Config.Units[name]
	local rar = Config.Rarities[def.Rarity]
	local prog = UI.progress(name)
	dName.Text = def.DisplayName
	dName.TextColor3 = UI.lighter(rar.Color, 0.3)
	dRarity.Text = "【" .. rar.DisplayName .. "】" .. ATTACK_NAMES[def.Attack]
	dRarity.TextColor3 = rar.Color
	if not detailPortrait or detailPortrait:GetAttribute("Unit") ~= name then
		if detailPortrait then detailPortrait:Destroy() end
		detailPortrait = UI.portrait(vpHolder, name, { ZIndex = 13 }, "Full")
		detailPortrait:SetAttribute("Unit", name)
		UI.corner(detailPortrait, 10)
	end
	local s = Config.GetStats(name, 1, prog)
	local lines
	if def.Attack == "Farm" then
		lines = { "💰 每波收入：¥" .. s.Income, "", "", "" }
	else
		lines = {
			"⚔️ 傷害：" .. s.Damage,
			("🎯 射程：%.1f"):format(s.Range),
			("⏱️ 冷卻：%.2f 秒"):format(s.Cooldown),
			s.Splash and ("💥 範圍：%d"):format(s.Splash) or (s.Slow and ("❄️ 緩速 %d%%"):format((1 - s.Slow) * 100) or ""),
		}
	end
	table.insert(lines, "💴 放置費用：¥" .. def.Cost)
	table.insert(lines, "📦 場上上限：" .. def.Limit)
	table.insert(lines, "⬆️ 強化次數：" .. #def.Upgrades)
	for i, l in ipairs(statLines) do l.Text = lines[i] or "" end
	local maxed = prog.Level >= Config.MaxUnitLevel
	dLevel.Text = maxed and ("等級 Lv.%d（MAX）"):format(prog.Level)
		or ("等級 Lv.%d　經驗 %d / %d"):format(prog.Level, p.UnitXP[name], Config.XPToNext(prog.Level))
	dXpFill.Size = UDim2.fromScale(maxed and 1 or p.UnitXP[name] / Config.XPToNext(prog.Level), 1)
	dStars.Text = Config.StarText(prog.Stars) .. ("　傷害 +%d%%"):format((Config.StarMultiplier(prog.Stars) - 1) * 100)
	local dupes = p.Units[name] - 1
	if prog.Stars >= Config.MaxStars then
		dDupes.Text = "已達最高星級"
		starBtn.Text = "★ MAX"
		UI.setButtonColor(starBtn, C(110, 100, 130))
	else
		local cost = Config.StarCost(prog.Stars)
		dDupes.Text = ("重複角色：%d（升星需要 %d）"):format(dupes, cost)
		starBtn.Text = "升星 ★" .. (prog.Stars + 1)
		UI.setButtonColor(starBtn, dupes >= cost and T.Gold or C(110, 100, 130))
	end
	for key, l in pairs(potChips) do
		local g = Config.GradeInfo(prog.Potential[key] or "B")
		l.Text = g.Grade
		l.TextColor3 = g.Color
	end
	local equipped = table.find(p.Equipped, name) ~= nil
	equipBtn.Text = equipped and "移出隊伍" or "加入隊伍"
	UI.setButtonColor(equipBtn, equipped and T.Red or T.Green)
end

local cards = {}
local function refreshUnits()
	local p = profile()
	if not p then return end
	local owned = {}
	for name in pairs(p.Units) do table.insert(owned, name) end
	local mode = SORTS[sortIndex][1]
	table.sort(owned, function(a, b)
		local da, db = Config.Units[a], Config.Units[b]
		if mode == "Level" and p.UnitLevel[a] ~= p.UnitLevel[b] then return p.UnitLevel[a] > p.UnitLevel[b] end
		if mode ~= "Name" then
			local ra, rb = Config.RarityRank(da.Rarity), Config.RarityRank(db.Rarity)
			if ra ~= rb then return ra > rb end
		end
		return da.DisplayName < db.DisplayName
	end)
	local query = search.Text:lower()
	local total = 0
	for _ in pairs(Config.Units) do total += 1 end
	countText.Text = ("%d / %d"):format(#owned, total)
	for i, name in ipairs(owned) do
		local c = cards[name]
		if not c then
			c = unitCard(grid, name, UDim2.fromOffset(100, 128), function(n)
				selectedUnit = n
				refreshDetail()
				for other, oc in pairs(cards) do oc.Stroke.Thickness = other == n and 5 or 3 end
			end)
			c.Card.ZIndex = 12
			cards[name] = c
		end
		c.Card.LayoutOrder = i
		c.Card.Visible = query == "" or Config.Units[name].DisplayName:lower():find(query, 1, true) ~= nil
		updateCard(c, name)
	end
	refreshDetail()
end

search:GetPropertyChangedSignal("Text"):Connect(refreshUnits)
sortBtn.MouseButton1Click:Connect(function()
	sortIndex = sortIndex % #SORTS + 1
	sortBtn.Text = "排序：" .. SORTS[sortIndex][2]
	refreshUnits()
end)
equipBtn.MouseButton1Click:Connect(function()
	if selectedUnit then remotes.Equip:InvokeServer(selectedUnit) end
end)
starBtn.MouseButton1Click:Connect(function()
	if selectedUnit then remotes.StarUp:InvokeServer(selectedUnit) end
end)
unitsWin.OnOpen = function(name)
	if name then selectedUnit = name end
	refreshUnits()
end

----------------------------------------------------------------
-- 潛能視窗
----------------------------------------------------------------
local potWin = UI.window("Potential", "🧊 潛能工坊", UDim2.fromOffset(820, 520), C(60, 200, 190))
local pc = potWin.Content
local potList = new("ScrollingFrame", {
	Size = UDim2.new(0, 230, 1, 0), BackgroundColor3 = T.Panel, BackgroundTransparency = 0.3, ScrollBarThickness = 6,
	AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.new(), BorderSizePixel = 0, ZIndex = 11,
}, pc)
UI.corner(potList, 12)
new("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, potList)
new("UIPadding", { PaddingLeft = UDim.new(0, 6), PaddingRight = UDim.new(0, 10), PaddingTop = UDim.new(0, 6) }, potList)
local potRight = new("Frame", { Size = UDim2.new(1, -242, 1, 0), Position = UDim2.fromOffset(242, 0), BackgroundColor3 = T.Panel, ZIndex = 11 }, pc)
UI.corner(potRight, 12)
local potCubes = label(potRight, { Size = UDim2.fromOffset(200, 28), AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -12, 0, 10), TextXAlignment = Enum.TextXAlignment.Right, TextColor3 = T.Cyan, ZIndex = 12 })
local potName = label(potRight, { Size = UDim2.new(1, -240, 0, 30), Position = UDim2.fromOffset(150, 12), TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 12 })
local potVp = new("Frame", { Size = UDim2.fromOffset(126, 126), Position = UDim2.fromOffset(12, 12), BackgroundTransparency = 1, ZIndex = 12 }, potRight)
label(potRight, {
	Text = "用潛能方塊重骰角色的潛能等級。\n等級越高，加成越多（C → B → A → S → SS）", Size = UDim2.new(1, -170, 0, 50), Position = UDim2.fromOffset(150, 52),
	TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = T.Dim, ZIndex = 12, TextStrokeTransparency = 1,
})
local potRows = {}
local potSelected
local rolling = false
for i, s in ipairs(Config.PotentialStats) do
	local row = new("Frame", { Size = UDim2.new(1, -24, 0, 64), Position = UDim2.fromOffset(12, 150 + (i - 1) * 72), BackgroundColor3 = T.Card, ZIndex = 12 }, potRight)
	UI.corner(row, 12)
	label(row, { Text = s.Icon .. " " .. s.Name, Size = UDim2.fromOffset(120, 30), Position = UDim2.fromOffset(14, 17), TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 13 })
	local gradeBox = new("Frame", { Size = UDim2.fromOffset(64, 50), Position = UDim2.fromOffset(150, 7), BackgroundColor3 = T.Bg, ZIndex = 13 }, row)
	UI.corner(gradeBox, 10)
	local gStroke = UI.stroke(gradeBox, C(255, 255, 255), 3)
	local gText = label(gradeBox, { Text = "B", Size = UDim2.new(1, -8, 1, -8), Position = UDim2.fromOffset(4, 4), ZIndex = 14, TextStrokeTransparency = 0 })
	local bonus = label(row, { Text = "+0%", Size = UDim2.fromOffset(90, 26), Position = UDim2.fromOffset(226, 19), TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 13 })
	local rb = button(row, {
		Text = "重骰 🧊" .. Config.RerollCost, Size = UDim2.fromOffset(140, 42), AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -12, 0.5, 0), Color = C(60, 190, 180), ZIndex = 13,
	})
	potRows[s.Key] = { Text = gText, Stroke = gStroke, Bonus = bonus, Button = rb }
end
local rerollAllBtn = button(potRight, {
	Text = "三項全部重骰 🧊" .. Config.RerollAllCost, Size = UDim2.new(1, -24, 0, 46), Position = UDim2.new(0, 12, 1, -58), Color = C(40, 160, 200), ZIndex = 12,
})
-- 機率表
local oddsText = {}
for _, g in ipairs(Config.PotentialGrades) do table.insert(oddsText, g.Grade .. " " .. g.Weight .. "%") end
label(potRight, {
	Text = "機率：" .. table.concat(oddsText, "　"), Size = UDim2.new(1, -24, 0, 20), Position = UDim2.new(0, 12, 1, -84),
	TextColor3 = T.Dim, ZIndex = 12, TextStrokeTransparency = 1,
})

local function showGrade(row, grade)
	local g = Config.GradeInfo(grade)
	row.Text.Text = g.Grade
	row.Text.TextColor3 = g.Color
	row.Stroke.Color = g.Color
	row.Bonus.Text = (g.Bonus >= 0 and "+" or "") .. math.floor(g.Bonus * 100 + 0.5) .. "%"
	row.Bonus.TextColor3 = g.Bonus > 0 and T.Green or (g.Bonus < 0 and T.Red or T.Dim)
end

local potButtons = {}
local potPortrait
local function refreshPotential()
	local p = profile()
	if not p then return end
	potCubes.Text = "🧊 潛能方塊：" .. p.Cubes
	local owned = {}
	for name in pairs(p.Units) do table.insert(owned, name) end
	table.sort(owned, function(a, b)
		local ra, rb = Config.RarityRank(Config.Units[a].Rarity), Config.RarityRank(Config.Units[b].Rarity)
		if ra ~= rb then return ra > rb end
		return a < b
	end)
	if not potSelected or not p.Units[potSelected] then potSelected = owned[1] end
	for i, name in ipairs(owned) do
		local b = potButtons[name]
		if not b then
			b = button(potList, { Text = Config.Units[name].DisplayName, Size = UDim2.new(1, 0, 0, 40), Color = UI.darker(UI.rarityColor(name), 0.25), ZIndex = 12 }, function()
				potSelected = name
				refreshPotential()
			end)
			potButtons[name] = b
		end
		b.LayoutOrder = i
		b:FindFirstChildOfClass("UIStroke").Color = name == potSelected and C(255, 255, 255) or UI.darker(UI.rarityColor(name), 0.5)
	end
	if not potSelected then return end
	potName.Text = Config.Units[potSelected].DisplayName
	potName.TextColor3 = UI.rarityColor(potSelected)
	if not potPortrait or potPortrait:GetAttribute("Unit") ~= potSelected then
		if potPortrait then potPortrait:Destroy() end
		potPortrait = UI.portrait(potVp, potSelected, { ZIndex = 13 })
		potPortrait:SetAttribute("Unit", potSelected)
		UI.corner(potPortrait, 10)
	end
	if not rolling then
		for key, row in pairs(potRows) do showGrade(row, p.UnitPotential[potSelected][key]) end
	end
end

local function doReroll(stat)
	if rolling or not potSelected then return end
	local p = profile()
	local cost = stat == "All" and Config.RerollAllCost or Config.RerollCost
	if not p or p.Cubes < cost then
		UI.toast("潛能方塊不足！打通 Act 3 以上或困難模式可以獲得", "Error")
		return
	end
	rolling = true
	-- 先轉一下動畫
	local spinning = true
	task.spawn(function()
		while spinning do
			for key, row in pairs(potRows) do
				if stat == "All" or stat == key then
					showGrade(row, Config.PotentialGrades[math.random(1, #Config.PotentialGrades)].Grade)
				end
			end
			task.wait(0.06)
		end
	end)
	local result = remotes.RerollPotential:InvokeServer(potSelected, stat)
	task.wait(0.5)
	spinning = false
	rolling = false
	if result and result.Ok then
		for key, row in pairs(potRows) do
			if stat == "All" or stat == key then
				UI.pop(row.Text.Parent, 0.5)
				local g = result.Potential[key]
				if g == "S" or g == "SS" then UI.toast(("✨ %s 骰出 %s！"):format(Config.Units[potSelected].DisplayName, g), "Gold") end
			end
		end
	elseif result and result.Error then
		UI.toast(result.Error, "Error")
	end
	refreshPotential()
end
for key, row in pairs(potRows) do
	row.Button.MouseButton1Click:Connect(function() doReroll(key) end)
end
rerollAllBtn.MouseButton1Click:Connect(function() doReroll("All") end)
potWin.OnOpen = function(name)
	if name then potSelected = name end
	refreshPotential()
end
rerollBtn.MouseButton1Click:Connect(function() UI.open("Potential", selectedUnit) end)

----------------------------------------------------------------
-- 召喚視窗
----------------------------------------------------------------
local summonWin = UI.window("Summon", "✨ 召喚神殿", UDim2.fromOffset(960, 580), C(170, 90, 255))
local sc = summonWin.Content
local bannerId = Config.BannerOrder[#Config.BannerOrder]
local tabHolder = new("Frame", { Size = UDim2.new(0, 190, 1, 0), BackgroundTransparency = 1, ZIndex = 11 }, sc)
new("UIListLayout", { Padding = UDim.new(0, 10) }, tabHolder)
local showcase = new("Frame", { Size = UDim2.new(1, -202, 1, 0), Position = UDim2.fromOffset(202, 0), BackgroundColor3 = T.Panel, ClipsDescendants = true, ZIndex = 11 }, sc)
UI.corner(showcase, 14)
local showGrad = UI.gradient(showcase, C(255, 255, 255), C(255, 255, 255), 120)
-- 背景旋轉光芒
local rays = new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.28, 0.55), Size = UDim2.fromOffset(700, 700), BackgroundTransparency = 1, ZIndex = 11 }, showcase)
for i = 1, 12 do
	local r = new("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(700, 26),
		Rotation = i * 15, BackgroundColor3 = C(255, 255, 255), BackgroundTransparency = 0.88, BorderSizePixel = 0, ZIndex = 11,
	}, rays)
	UI.gradient(r, C(255, 255, 255), C(255, 255, 255), 0).Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.5, 0), NumberSequenceKeypoint.new(1, 1),
	})
end
RunService.RenderStepped:Connect(function(dt)
	if summonWin.Frame.Visible then rays.Rotation = (rays.Rotation + dt * 10) % 360 end
end)
local featuredVpHolder = new("Frame", { Size = UDim2.new(0.5, 0, 1, -90), Position = UDim2.fromOffset(10, 10), BackgroundTransparency = 1, ZIndex = 12 }, showcase)
local featuredVp
local bTitle = label(showcase, { Size = UDim2.new(0.5, -20, 0, 40), Position = UDim2.new(0.5, 0, 0, 14), TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 13, TextStrokeTransparency = 0.2 })
local bDesc = label(showcase, { Size = UDim2.new(0.5, -20, 0, 24), Position = UDim2.new(0.5, 0, 0, 56), TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = C(255, 235, 200), ZIndex = 13 })
local ratesBox = new("Frame", { Size = UDim2.new(0.5, -20, 0, 150), Position = UDim2.new(0.5, 0, 0, 92), BackgroundColor3 = T.Bg, BackgroundTransparency = 0.3, ZIndex = 12 }, showcase)
UI.corner(ratesBox, 10)
new("UIListLayout", { Padding = UDim.new(0, 2), SortOrder = Enum.SortOrder.LayoutOrder }, ratesBox)
new("UIPadding", { PaddingLeft = UDim.new(0, 10), PaddingTop = UDim.new(0, 6) }, ratesBox)
local rateLines = {}
for i, rarity in ipairs(Config.RarityOrder) do
	rateLines[rarity] = label(ratesBox, {
		Size = UDim2.new(1, -10, 0, 26), TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 13, LayoutOrder = #Config.RarityOrder - i,
		TextColor3 = Config.Rarities[rarity].Color, TextStrokeTransparency = 0.3,
	})
end
local function pityBar(y, text, color)
	local l = label(showcase, { Text = text, Size = UDim2.new(0.5, -20, 0, 20), Position = UDim2.new(0.5, 0, 0, y), TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 13 })
	local bg = new("Frame", { Size = UDim2.new(0.5, -20, 0, 14), Position = UDim2.new(0.5, 0, 0, y + 22), BackgroundColor3 = C(20, 16, 30), ZIndex = 13 }, showcase)
	UI.corner(bg, 7)
	local fill = new("Frame", { Size = UDim2.fromScale(0, 1), BackgroundColor3 = color, ZIndex = 14 }, bg)
	UI.corner(fill, 7)
	return l, fill
end
local pityMythicL, pityMythicFill = pityBar(254, "", Config.Rarities.Mythic.Color)
local pitySecretL, pitySecretFill = pityBar(296, "", Config.Rarities.Secret.Color)
local sGems = label(showcase, { Size = UDim2.new(0.5, -20, 0, 26), Position = UDim2.new(0.5, 0, 0, 340), TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = C(120, 220, 255), ZIndex = 13 })
local pull1 = button(showcase, { Text = ("召喚 ×1　💎%d"):format(Config.SummonCost1), Size = UDim2.new(0.25, -15, 0, 58), Position = UDim2.new(0.5, 0, 1, -72), Color = T.Blue, ZIndex = 13 })
local pull10 = button(showcase, { Text = ("召喚 ×10　💎%d"):format(Config.SummonCost10), Size = UDim2.new(0.25, -15, 0, 58), Position = UDim2.new(0.75, -5, 1, -72), Color = T.Pink, ZIndex = 13 })

local tabs = {}
local function refreshSummon()
	local p = profile()
	local b = Config.Banners[bannerId]
	for id, t in pairs(tabs) do
		t:FindFirstChildOfClass("UIStroke").Color = id == bannerId and C(255, 255, 255) or UI.darker(Config.Banners[id].Color, 0.5)
		t:FindFirstChildOfClass("UIStroke").Thickness = id == bannerId and 4 or 2
	end
	showGrad.Color = ColorSequence.new(UI.darker(b.Color, 0.35), UI.darker(b.Color, 0.75))
	bTitle.Text = b.DisplayName
	bDesc.Text = b.Description
	for rarity, l in pairs(rateLines) do
		l.Text = ("%s　%.1f%%"):format(Config.Rarities[rarity].DisplayName, b.Rates[rarity] or 0)
	end
	local star = next(b.Featured) or "VoidEmpress"
	if not featuredVp or featuredVp:GetAttribute("Unit") ~= star then
		if featuredVp then featuredVp:Destroy() end
		featuredVp = UI.portrait(featuredVpHolder, star, { BackgroundTransparency = 1, ZIndex = 12 }, "Full")
		featuredVp:SetAttribute("Unit", star)
	end
	if p then
		local pity = p.Pity[bannerId] or { Mythic = 0, Secret = 0 }
		pityMythicL.Text = ("神話保底　%d / %d"):format(pity.Mythic, b.Pity.Mythic)
		pityMythicFill.Size = UDim2.fromScale(math.min(1, pity.Mythic / b.Pity.Mythic), 1)
		pitySecretL.Text = ("神秘保底　%d / %d"):format(pity.Secret, b.Pity.Secret)
		pitySecretFill.Size = UDim2.fromScale(math.min(1, pity.Secret / b.Pity.Secret), 1)
		sGems.Text = "💎 擁有：" .. UI.format(p.Gems)
	end
end
for i, id in ipairs(Config.BannerOrder) do
	local b = Config.Banners[id]
	tabs[id] = button(tabHolder, { Text = b.DisplayName, Size = UDim2.new(1, 0, 0, 70), Color = b.Color, ZIndex = 12, LayoutOrder = -i }, function()
		bannerId = id
		refreshSummon()
	end)
end
summonWin.OnOpen = refreshSummon

-- 召喚結果動畫
local summoning = false
local function reveal(results)
	local best = 1
	for _, r in ipairs(results) do best = math.max(best, Config.RarityRank(Config.Units[r.Name].Rarity)) end
	local bestColor = Config.Rarities[Config.RarityOrder[best]].Color

	local ov = new("TextButton", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = C(8, 6, 16), BackgroundTransparency = 0.05, Text = "", AutoButtonColor = false, ZIndex = 60 }, UI.Overlay)
	local skip = false
	ov.MouseButton1Click:Connect(function() skip = true end)
	-- 階段一：光球聚集
	local orb = new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(40, 40), BackgroundColor3 = bestColor, ZIndex = 62 }, ov)
	UI.corner(orb, 200)
	UI.stroke(orb, C(255, 255, 255), 4)
	local burst = new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(900, 900), BackgroundTransparency = 1, ZIndex = 61 }, ov)
	for i = 1, 16 do
		local r = new("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(900, 10 + (i % 3) * 8),
			Rotation = i * 11.25, BackgroundColor3 = bestColor, BackgroundTransparency = 0.6, BorderSizePixel = 0, ZIndex = 61,
		}, burst)
		UI.gradient(r, C(255, 255, 255), C(255, 255, 255), 0).Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.5, 0), NumberSequenceKeypoint.new(1, 1),
		})
	end
	local burstScale = new("UIScale", { Scale = 0.1 }, burst)
	tween(burstScale, 1.3, { Scale = 1 }, Enum.EasingStyle.Quad)
	tween(orb, 1.3, { Size = UDim2.fromOffset(best >= 4 and 220 or 150, best >= 4 and 220 or 150) }, Enum.EasingStyle.Back)
	local spinConn = RunService.RenderStepped:Connect(function(dt) burst.Rotation += dt * (best >= 4 and 90 or 40) end)
	local t0 = os.clock()
	while os.clock() - t0 < (best >= 4 and 2 or 1.3) and not skip do task.wait() end
	skip = false
	-- 白光
	local flash = new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = C(255, 255, 255), ZIndex = 70 }, ov)
	tween(flash, 0.5, { BackgroundTransparency = 1 })
	Debris:AddItem(flash, 0.6)
	orb:Destroy()
	burst.Position = UDim2.fromScale(0.5, 0.5)
	tween(burst, 0.4, { BackgroundTransparency = 1 })
	for _, r in ipairs(burst:GetChildren()) do
		if r:IsA("Frame") then r.BackgroundTransparency = 0.85 end
	end
	-- 階段二：卡片一張張翻出
	local cols = #results == 1 and 1 or 5
	local cw, ch = 150, 200
	local gridF = new("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.47),
		Size = UDim2.fromOffset(cols * (cw + 12), math.ceil(#results / cols) * (ch + 12)), BackgroundTransparency = 1, ZIndex = 63,
	}, ov)
	UI.autoScale(gridF)
	new("UIGridLayout", { CellSize = UDim2.fromOffset(cw, ch), CellPadding = UDim2.fromOffset(12, 12), HorizontalAlignment = Enum.HorizontalAlignment.Center, SortOrder = Enum.SortOrder.LayoutOrder }, gridF)
	for i, r in ipairs(results) do
		local def = Config.Units[r.Name]
		local rar = Config.Rarities[def.Rarity]
		local holder = new("Frame", { BackgroundTransparency = 1, LayoutOrder = i, ZIndex = 63 }, gridF)
		local card = new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = UI.darker(rar.Color, 0.5), ZIndex = 63 }, holder)
		UI.corner(card, 12)
		UI.stroke(card, rar.Color, 4)
		UI.portrait(card, r.Name, { Size = UDim2.new(1, -10, 1, -60), Position = UDim2.fromOffset(5, 5), ZIndex = 64 })
		label(card, { Text = def.DisplayName, Size = UDim2.new(1, -8, 0, 22), Position = UDim2.new(0, 4, 1, -52), TextColor3 = UI.lighter(rar.Color, 0.4), ZIndex = 65, TextStrokeTransparency = 0.2 })
		label(card, { Text = rar.DisplayName, Size = UDim2.new(1, -8, 0, 20), Position = UDim2.new(0, 4, 1, -28), TextColor3 = rar.Color, ZIndex = 65, TextStrokeTransparency = 0 })
		if r.New then
			local nb = label(card, { Text = "NEW!", Size = UDim2.fromOffset(60, 22), Position = UDim2.fromOffset(6, 6), TextColor3 = T.Gold, ZIndex = 66, TextStrokeTransparency = 0, Rotation = -10 })
			UI.pop(nb, 2)
		end
		if Config.HighRarity[def.Rarity] then
			-- 閃光掃過
			local shine = new("Frame", { Size = UDim2.new(0.35, 0, 1.4, 0), Position = UDim2.new(-0.5, 0, -0.2, 0), Rotation = 20, BackgroundColor3 = C(255, 255, 255), BackgroundTransparency = 0.6, BorderSizePixel = 0, ZIndex = 66 }, card)
			card.ClipsDescendants = true
			tween(shine, 0.9, { Position = UDim2.new(1.2, 0, -0.2, 0) }, Enum.EasingStyle.Quad)
		end
		local s = new("UIScale", { Scale = 0 }, card)
		tween(s, 0.35, { Scale = 1 }, Enum.EasingStyle.Back)
		if not skip then task.wait(def.Rarity == "Mythic" and 0.6 or (def.Rarity == "Secret" and 0.9 or 0.12)) end
	end
	-- 抽到神話 / 神秘：直接進入角色展示畫面
	for _, r in ipairs(results) do
		local rarity = Config.Units[r.Name].Rarity
		if rarity == "Mythic" or rarity == "Secret" then
			UI.showcase(r.Name, { Wait = true, Subtitle = r.New and "NEW!" or nil })
		end
	end
	local cont = label(ov, { Text = "點擊畫面繼續", AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -30), Size = UDim2.fromOffset(300, 30), ZIndex = 65, TextColor3 = T.Dim })
	tween(cont, 0.8, { TextTransparency = 0.6 }, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut)
	skip = false
	repeat task.wait() until skip
	spinConn:Disconnect()
	ov:Destroy()
end

local function doSummon(count)
	if summoning then return end
	local p = profile()
	local cost = count == 10 and Config.SummonCost10 or Config.SummonCost1
	if not p or p.Gems < cost then
		UI.toast("寶石不足！打關卡、升等可以獲得寶石", "Error")
		return
	end
	summoning = true
	local result = remotes.Summon:InvokeServer(bannerId, count)
	if result and result.Ok then
		reveal(result.Results)
	elseif result then
		UI.toast(result.Error or "召喚失敗", "Error")
	end
	summoning = false
	refreshSummon()
end
pull1.MouseButton1Click:Connect(function() doSummon(1) end)
pull10.MouseButton1Click:Connect(function() doSummon(10) end)

----------------------------------------------------------------
-- 資料 / 說明視窗
----------------------------------------------------------------
local infoWin = UI.window("Profile", "👤 玩家資料", UDim2.fromOffset(480, 420), T.Blue)
local infoText = label(infoWin.Content, { Size = UDim2.fromScale(1, 1), TextScaled = false, TextSize = 22, TextWrapped = true, TextYAlignment = Enum.TextYAlignment.Top, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 12, TextStrokeTransparency = 1, RichText = true })
infoWin.OnOpen = function()
	local p = profile()
	if not p then return end
	local owned, total, cleared = 0, 0, 0
	for _ in pairs(p.Units) do owned += 1 end
	for _ in pairs(Config.Units) do total += 1 end
	for _ in pairs(p.Cleared) do cleared += 1 end
	infoText.Text = table.concat({
		("<b>%s</b>　Lv.%d"):format(player.DisplayName, p.Level),
		"",
		("💎 寶石：%s"):format(UI.format(p.Gems)),
		("🧊 潛能方塊：%d"):format(p.Cubes),
		("📖 收集角色：%d / %d"):format(owned, total),
		("🏆 勝利場數：%d"):format(p.Stats.Wins),
		("🗡️ 擊倒敵人：%s"):format(UI.format(p.Stats.Kills)),
		("✨ 召喚次數：%d"):format(p.Stats.Summons),
		("🗺️ 通關紀錄：%d 關"):format(cleared),
	}, "\n")
end

local helpWin = UI.window("Help", "❓ 遊戲說明", UDim2.fromOffset(620, 470), T.Green)
label(helpWin.Content, {
	Size = UDim2.fromScale(1, 1), TextScaled = false, TextSize = 20, TextWrapped = true, TextYAlignment = Enum.TextYAlignment.Top,
	TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 12, TextStrokeTransparency = 1,
	Text = table.concat({
		"⚔️ 冒險：走到東邊「冒險之門」的傳送台，選世界、Act 和難度，最多 4 人一起出發。",
		"🔥 每日挑戰：西邊的紅色傳送台，每天規則不同，第一次通關有額外獎勵。",
		"✨ 召喚：北邊的召喚神殿。每抽都會累積保底，神話 / 神秘保證會出！",
		"🧊 潛能：西南的潛能工坊，用方塊重骰角色的 傷害 / 攻速 / 射程 等級。",
		"⭐ 升星：抽到重複角色可以升星，傷害和射程都會提升。",
		"",
		"戰鬥中：點下方角色 → 移動滑鼠 → 點地面放置（R 旋轉、Q 取消）。",
		"點場上的角色可以強化、切換攻擊目標、賣出。",
	}, "\n"),
})

-- 功能鍵
sideButton(leftCol, "📖", "角色", T.Pink, function() UI.toggle("Units") end)
sideButton(leftCol, "✨", "召喚", C(170, 90, 255), function() UI.toggle("Summon") end)
sideButton(leftCol, "🧊", "潛能", C(60, 190, 180), function() UI.toggle("Potential") end)
sideButton(leftCol, "⚔️", "冒險", T.Blue, function() teleport(Vector3.new(46, 4, 0)) end)
sideButton(leftCol, "🔥", "挑戰", T.Red, function() teleport(Vector3.new(-46, 4, 0)) end)
sideButton(rightCol, "👤", "資料", C(90, 120, 200), function() UI.toggle("Profile") end)
sideButton(rightCol, "❓", "說明", T.Green, function() UI.toggle("Help") end)

-- 走到神殿 / 工坊按 E 開啟
ProximityPromptService.PromptTriggered:Connect(function(prompt)
	local tag = prompt:GetAttribute("TDOpen")
	if tag then UI.open(tag) end
end)

----------------------------------------------------------------
-- 隊伍欄
----------------------------------------------------------------
local slots = {}
local function refreshTeam()
	local p = profile()
	if not p then return end
	for i = 1, Config.MaxEquipped do
		local name = p.Equipped[i]
		local s = slots[i]
		if s and s.Unit ~= name then
			s.Frame:Destroy()
			s = nil
		end
		if not s then
			if name then
				local c = unitCard(slotHolder, name, UDim2.fromOffset(86, 88), function(n) UI.open("Units", n) end)
				c.Name.Visible = false
				c.Card.LayoutOrder = i
				s = { Frame = c.Card, Card = c, Unit = name }
			else
				local f = button(slotHolder, { Text = "+", Size = UDim2.fromOffset(86, 88), Color = T.Card, LayoutOrder = i }, function() UI.open("Units") end)
				f.TextColor3 = T.Dim
				s = { Frame = f }
			end
			slots[i] = s
		end
		if s.Card then updateCard(s.Card, name) end
	end
end

----------------------------------------------------------------
-- 存檔更新
----------------------------------------------------------------
local lastLevel
UI.onProfile(function(p)
	lvText.Text = tostring(p.Level)
	local need = Config.PlayerXPToNext(p.Level)
	xpText.Text = ("%d / %d"):format(p.XP, need)
	tween(xpFill, 0.4, { Size = UDim2.fromScale(math.clamp(p.XP / need, 0, 1), 1) })
	gemsText.Text = UI.format(p.Gems)
	cubesText.Text = tostring(p.Cubes)
	if lastLevel and p.Level > lastLevel then
		UI.toast(("🎉 玩家升到 Lv.%d！獲得 💎%d"):format(p.Level, 25 * (p.Level - lastLevel)), "Gold")
		UI.pop(lvBadge, 1.6)
	end
	lastLevel = p.Level
	hint.Visible = p.StarterChosen
	refreshTeam()
	if UI.isOpen("Units") then refreshUnits() end
	if UI.isOpen("Potential") then refreshPotential() end
	if UI.isOpen("Summon") then refreshSummon() end
end)

----------------------------------------------------------------
-- 組隊 / 選關
----------------------------------------------------------------
local partyWin = UI.window("Party", "🗺️ 選擇關卡", UDim2.fromOffset(900, 540), T.Blue)
local pw = partyWin.Content
local worldList = new("Frame", { Size = UDim2.new(0, 250, 1, 0), BackgroundTransparency = 1, ZIndex = 11 }, pw)
new("UIListLayout", { Padding = UDim.new(0, 10) }, worldList)
local worldRight = new("Frame", { Size = UDim2.new(1, -262, 1, 0), Position = UDim2.fromOffset(262, 0), BackgroundColor3 = T.Panel, ZIndex = 11 }, pw)
UI.corner(worldRight, 12)
local wTitle = label(worldRight, { Size = UDim2.new(1, -24, 0, 36), Position = UDim2.fromOffset(12, 10), TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 12 })
local actGrid = new("Frame", { Size = UDim2.new(1, -24, 0, 150), Position = UDim2.fromOffset(12, 56), BackgroundTransparency = 1, ZIndex = 12 }, worldRight)
new("UIGridLayout", { CellSize = UDim2.new(1 / 3, -8, 0, 68), CellPadding = UDim2.fromOffset(10, 10), SortOrder = Enum.SortOrder.LayoutOrder }, actGrid)
local diffHolder = new("Frame", { Size = UDim2.new(1, -24, 0, 46), Position = UDim2.fromOffset(12, 222), BackgroundTransparency = 1, ZIndex = 12 }, worldRight)
new("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 10) }, diffHolder)
local wInfo = label(worldRight, {
	Size = UDim2.new(1, -24, 0, 130), Position = UDim2.fromOffset(12, 280), TextScaled = false, TextSize = 20, TextWrapped = true,
	TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top, ZIndex = 12, TextStrokeTransparency = 1,
})
local goBtn = button(worldRight, { Text = "出發！", Size = UDim2.new(1, -24, 0, 56), Position = UDim2.new(0, 12, 1, -68), Color = T.Green, ZIndex = 12 })

local sel = { World = 1, Act = 1, Difficulty = "Normal" }
local worldBtns, actBtns, diffBtns = {}, {}, {}
local refreshParty

local function cleared() return profile() and profile().Cleared or {} end

for i, w in ipairs(Config.Worlds) do
	worldBtns[i] = button(worldList, { Text = w.Name, Size = UDim2.new(1, 0, 0, 80), Color = UI.darker(w.Color, 0.2), ZIndex = 12, LayoutOrder = i }, function()
		if not Config.IsUnlocked(cleared(), i, 1, "Normal") then
			UI.toast(("先通關 %s Act %d 才能解鎖"):format(Config.Worlds[w.Unlock.World].Name, w.Unlock.Act), "Error")
			return
		end
		sel.World, sel.Act, sel.Difficulty = i, 1, "Normal"
		refreshParty()
	end)
end
for a = 1, Config.ActsPerWorld do
	actBtns[a] = button(actGrid, { Text = "Act " .. a, Color = T.Card, ZIndex = 13, LayoutOrder = a }, function()
		if not Config.IsUnlocked(cleared(), sel.World, a, "Normal") then
			UI.toast("先通關上一個 Act", "Error")
			return
		end
		sel.Act = a
		if not Config.IsUnlocked(cleared(), sel.World, a, sel.Difficulty) then sel.Difficulty = "Normal" end
		refreshParty()
	end)
end
for i, id in ipairs(Config.DifficultyOrder) do
	local d = Config.Difficulties[id]
	diffBtns[id] = button(diffHolder, { Text = d.DisplayName, Size = UDim2.new(0.5, -5, 1, 0), Color = d.Color, ZIndex = 13, LayoutOrder = i }, function()
		if not Config.IsUnlocked(cleared(), sel.World, sel.Act, id) then
			UI.toast("先用普通難度通關這個 Act", "Error")
			return
		end
		sel.Difficulty = id
		refreshParty()
	end)
end

refreshParty = function()
	local cl = cleared()
	for i, b in ipairs(worldBtns) do
		local unlocked = Config.IsUnlocked(cl, i, 1, "Normal")
		b.Text = (unlocked and "" or "🔒 ") .. Config.Worlds[i].Name
		b:FindFirstChildOfClass("UIStroke").Color = i == sel.World and C(255, 255, 255) or UI.darker(Config.Worlds[i].Color, 0.5)
		b:FindFirstChildOfClass("UIStroke").Thickness = i == sel.World and 4 or 2
	end
	local w = Config.Worlds[sel.World]
	wTitle.Text = "🌍 " .. w.Name
	wTitle.TextColor3 = w.Color
	for a, b in ipairs(actBtns) do
		local unlocked = Config.IsUnlocked(cl, sel.World, a, "Normal")
		local done = cl[Config.ClearKey(sel.World, a, "Normal")]
		local boss = a >= 6 and "👑" or (a >= 3 and "💀" or "")
		b.Text = (unlocked and "" or "🔒") .. "Act " .. a .. boss .. (done and " ✔" or "")
		UI.setButtonColor(b, a == sel.Act and T.Blue or (unlocked and T.Card or C(50, 45, 60)))
	end
	for id, b in pairs(diffBtns) do
		local ok = Config.IsUnlocked(cl, sel.World, sel.Act, id)
		b.Text = (ok and "" or "🔒 ") .. Config.Difficulties[id].DisplayName
		b:FindFirstChildOfClass("UIStroke").Color = id == sel.Difficulty and C(255, 255, 255) or UI.darker(Config.Difficulties[id].Color, 0.5)
		b:FindFirstChildOfClass("UIStroke").Thickness = id == sel.Difficulty and 4 or 2
	end
	local first = not cl[Config.ClearKey(sel.World, sel.Act, sel.Difficulty)]
	local r = Config.GetRewards(sel.Act, sel.Difficulty, true, 0, first)
	local bossName = sel.Act >= 6 and Config.Enemies[w.Boss].DisplayName or (sel.Act >= 3 and Config.Enemies[w.MidBoss].DisplayName or "無")
	wInfo.Text = table.concat({
		("📜 共 %d 波　BOSS：%s"):format(Config.TotalWaves(sel.Act), bossName),
		("💴 起始金錢：¥%d"):format(w.StartYen),
		("🎁 通關獎勵：💎%d　⭐經驗 %d%s%s"):format(r.Gems, r.XP, r.Cubes > 0 and ("　🧊" .. r.Cubes) or "", first and "（含首次通關 +100💎）" or ""),
	}, "\n")
end
partyWin.OnOpen = refreshParty
goBtn.MouseButton1Click:Connect(function()
	remotes.PartyAction:FireServer("Select", sel.World, sel.Act, sel.Difficulty)
end)
partyWin.OnClose = function()
	-- 房主關掉選關視窗 = 離開房間（選好了就不算）
	if not partyWin.Chosen then remotes.PartyAction:FireServer("Leave") end
end

-- 右側的房間資訊
local partyPanel = new("Frame", {
	AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -116, 0.5, 0), Size = UDim2.fromOffset(300, 330),
	BackgroundColor3 = T.Bg, BackgroundTransparency = 0.1, Visible = false,
}, hud)
UI.corner(partyPanel, 14)
UI.stroke(partyPanel, T.Blue, 3)
UI.autoScale(partyPanel)
local ppTitle = label(partyPanel, { Size = UDim2.new(1, -20, 0, 30), Position = UDim2.fromOffset(10, 10) })
local ppInfo = label(partyPanel, { Size = UDim2.new(1, -20, 0, 70), Position = UDim2.fromOffset(10, 44), TextScaled = false, TextSize = 19, TextWrapped = true, TextColor3 = T.Gold, TextYAlignment = Enum.TextYAlignment.Top })
local ppMembers = label(partyPanel, { Size = UDim2.new(1, -20, 0, 110), Position = UDim2.fromOffset(10, 118), TextScaled = false, TextSize = 19, TextYAlignment = Enum.TextYAlignment.Top, TextXAlignment = Enum.TextXAlignment.Left })
local ppCount = label(partyPanel, { Size = UDim2.new(1, -20, 0, 26), Position = UDim2.new(0, 10, 1, -104), TextColor3 = T.Cyan })
local ppStart = button(partyPanel, { Text = "立即出發", Size = UDim2.new(0.5, -15, 0, 46), Position = UDim2.new(0, 10, 1, -60), Color = T.Green }, function()
	remotes.PartyAction:FireServer("Start")
end)
button(partyPanel, { Text = "離開", Size = UDim2.new(0.5, -15, 0, 46), Position = UDim2.new(0.5, 5, 1, -60), Color = T.Red }, function()
	remotes.PartyAction:FireServer("Leave")
end)

remotes.PartyState.OnClientEvent:Connect(function(state)
	if not state then
		partyPanel.Visible = false
		if UI.isOpen("Party") then
			partyWin.Chosen = true
			UI.close("Party")
		end
		return
	end
	if state.Mode == "Story" and state.Host and not state.Chosen then
		partyWin.Chosen = false
		if not UI.isOpen("Party") then UI.open("Party") end
		partyPanel.Visible = false
		return
	end
	if UI.isOpen("Party") then
		partyWin.Chosen = true
		UI.close("Party")
	end
	partyPanel.Visible = true
	if state.Mode == "Challenge" then
		local mod = Config.Modifiers[state.Modifier]
		ppTitle.Text = "🔥 每日挑戰"
		ppInfo.Text = ("%s Act %d\n規則：%s（%s）"):format(Config.Worlds[state.World].Name, state.Act, mod.DisplayName, mod.Description)
	elseif state.Chosen then
		ppTitle.Text = "⚔️ 冒險隊伍"
		ppInfo.Text = ("%s Act %d\n難度：%s"):format(Config.Worlds[state.World].Name, state.Act, Config.Difficulties[state.Difficulty].DisplayName)
	else
		ppTitle.Text = "⚔️ 冒險隊伍"
		ppInfo.Text = state.HostName .. " 正在選擇關卡…"
	end
	local lines = {}
	for i, n in ipairs(state.Members) do table.insert(lines, (i == 1 and "👑 " or "・ ") .. n) end
	ppMembers.Text = ("隊員（%d/%d）\n"):format(#state.Members, state.Max) .. table.concat(lines, "\n")
	ppCount.Text = state.Countdown and ("%d 秒後出發"):format(state.Countdown) or ""
	ppStart.Visible = state.Host and state.Chosen == true
end)

----------------------------------------------------------------
-- 傳送轉場
----------------------------------------------------------------
remotes.MatchEvent.OnClientEvent:Connect(function(kind, info)
	if kind ~= "Travel" then return end
	UI.close()
	local ov = new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = C(20, 14, 34), BackgroundTransparency = 1, ZIndex = 80 }, UI.Overlay)
	UI.gradient(ov, C(255, 255, 255), C(150, 120, 190), 90)
	local text = label(ov, {
		AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.45), Size = UDim2.fromScale(0.6, 0.08),
		Text = ("前往 %s・Act %d"):format(info.MapName, info.Act), ZIndex = 81, TextTransparency = 1, TextStrokeTransparency = 1,
	})
	local dots = label(ov, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.55), Size = UDim2.fromScale(0.2, 0.05), Text = "", ZIndex = 81 })
	tween(ov, 0.4, { BackgroundTransparency = 0 })
	tween(text, 0.4, { TextTransparency = 0, TextStrokeTransparency = 0.3 })
	local t0 = os.clock()
	while os.clock() - t0 < 4 and not (player:GetAttribute("MatchId") and os.clock() - t0 > 0.5) do
		dots.Text = string.rep("🌸", math.floor((os.clock() - t0) * 3) % 4)
		task.wait(0.1)
	end
	tween(ov, 0.6, { BackgroundTransparency = 1 })
	tween(text, 0.4, { TextTransparency = 1, TextStrokeTransparency = 1 })
	dots:Destroy()
	Debris:AddItem(ov, 0.7)
end)

----------------------------------------------------------------
-- 進入 / 離開戰鬥時切換介面
----------------------------------------------------------------
local function updateMode()
	local inMatch = UI.inMatch()
	hud.Visible = not inMatch
	if inMatch then UI.close() end
end
player:GetAttributeChangedSignal("MatchId"):Connect(updateMode)
updateMode()
