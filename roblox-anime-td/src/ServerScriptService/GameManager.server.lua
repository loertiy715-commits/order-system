-- GameManager (Script)  放在 ServerScriptService
-- 負責：地圖生成、存檔、抽卡、放置/升級角色、敵人移動、戰鬥、波次流程

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Debris = game:GetService("Debris")
local DataStoreService = game:GetService("DataStoreService")

local Config = require(ReplicatedStorage:WaitForChild("TDConfig"))
local WP = Config.Waypoints

----------------------------------------------------------------
-- Remotes
----------------------------------------------------------------
local remotes = Instance.new("Folder")
remotes.Name = "TDRemotes"
remotes.Parent = ReplicatedStorage

local function makeRemote(className, name)
	local r = Instance.new(className)
	r.Name = name
	r.Parent = remotes
	return r
end

local UnitAction = makeRemote("RemoteEvent", "UnitAction")         -- 放置 / 升級 / 賣出
local Notify = makeRemote("RemoteEvent", "Notify")                 -- 伺服器 -> 玩家 提示訊息
local ProfileUpdated = makeRemote("RemoteEvent", "ProfileUpdated") -- 存檔資料更新
local SummonFn = makeRemote("RemoteFunction", "Summon")
local EquipFn = makeRemote("RemoteFunction", "Equip")
local GetProfileFn = makeRemote("RemoteFunction", "GetProfile")
local StarUpFn = makeRemote("RemoteFunction", "StarUp")

----------------------------------------------------------------
-- 遊戲狀態
----------------------------------------------------------------
local state = {
	baseHealth = Config.BaseMaxHealth,
	enemies = {},
	units = {},      -- [id] = unit
	nextUnitId = 0,
	inMatch = false,
}

local function setStatus(text)
	ReplicatedStorage:SetAttribute("Status", text)
end

local function setBaseHealth(h)
	state.baseHealth = math.max(0, h)
	ReplicatedStorage:SetAttribute("BaseHealth", state.baseHealth)
end

ReplicatedStorage:SetAttribute("BaseMaxHealth", Config.BaseMaxHealth)
ReplicatedStorage:SetAttribute("Wave", 0)
ReplicatedStorage:SetAttribute("TotalWaves", Config.TotalWaves)
setBaseHealth(Config.BaseMaxHealth)
setStatus("載入中…")

----------------------------------------------------------------
-- 存檔（寶石、角色背包、隊伍）
-- 注意：要在 Studio 的 Game Settings > Security 開啟
-- 「Enable Studio Access to API Services」才能在 Studio 中存檔
----------------------------------------------------------------
local store
do
	local ok, result = pcall(function()
		return DataStoreService:GetDataStore("AnimeTD_Profiles_v1")
	end)
	if ok then
		store = result
	else
		warn("[TD] DataStore 無法使用，進度不會保存：", result)
	end
end

local profiles = {}

local function defaultProfile()
	return {
		Gems = Config.StartingGems,
		Units = { [Config.StarterUnit] = 1 },
		Equipped = { Config.StarterUnit },
		UnitLevel = { [Config.StarterUnit] = 1 },
		UnitXP = { [Config.StarterUnit] = 0 },
		UnitStars = { [Config.StarterUnit] = 1 },
	}
end

local function sanitize(data)
	if type(data) ~= "table" then
		return defaultProfile()
	end
	data.Gems = tonumber(data.Gems) or 0
	data.Units = type(data.Units) == "table" and data.Units or {}
	for name in pairs(data.Units) do
		if not Config.Units[name] then
			data.Units[name] = nil
		end
	end
	-- 永久等級 / 經驗值（舊存檔沒有這兩個欄位，這裡補上）
	data.UnitLevel = type(data.UnitLevel) == "table" and data.UnitLevel or {}
	data.UnitXP = type(data.UnitXP) == "table" and data.UnitXP or {}
	for name in pairs(data.UnitLevel) do
		if not data.Units[name] then data.UnitLevel[name] = nil end
	end
	for name in pairs(data.UnitXP) do
		if not data.Units[name] then data.UnitXP[name] = nil end
	end
	data.UnitStars = type(data.UnitStars) == "table" and data.UnitStars or {}
	for name in pairs(data.UnitStars) do
		if not data.Units[name] then data.UnitStars[name] = nil end
	end
	for name, count in pairs(data.Units) do
		data.Units[name] = math.max(1, math.floor(tonumber(count) or 1))
		data.UnitStars[name] = math.clamp(math.floor(tonumber(data.UnitStars[name]) or 1), 1, Config.MaxStars)
	end
	for name in pairs(data.Units) do
		data.UnitLevel[name] = math.clamp(math.floor(tonumber(data.UnitLevel[name]) or 1), 1, Config.MaxUnitLevel)
		data.UnitXP[name] = math.max(0, math.floor(tonumber(data.UnitXP[name]) or 0))
	end
	local equipped = {}
	for _, name in ipairs(type(data.Equipped) == "table" and data.Equipped or {}) do
		if data.Units[name] and not table.find(equipped, name) and #equipped < Config.MaxEquipped then
			table.insert(equipped, name)
		end
	end
	data.Equipped = equipped
	return data
end

local function pushProfile(player)
	local data = profiles[player]
	if not data then return end
	ProfileUpdated:FireClient(player, data)
	local ls = player:FindFirstChild("leaderstats")
	if ls and ls:FindFirstChild("Gems") then
		ls.Gems.Value = data.Gems
	end
end

local function loadProfile(player)
	local data
	if store then
		local ok, result = pcall(function()
			return store:GetAsync("p_" .. player.UserId)
		end)
		if ok then
			data = result
		else
			warn("[TD] 讀取存檔失敗：", result)
		end
	end
	profiles[player] = sanitize(data or defaultProfile())
	pushProfile(player)
end

local function saveProfile(player)
	local data = profiles[player]
	if not (store and data) then return end
	local ok, err = pcall(function()
		store:SetAsync("p_" .. player.UserId, data)
	end)
	if not ok then
		warn("[TD] 存檔失敗：", err)
	end
end

local function giveGems(player, amount)
	local data = profiles[player]
	if data then
		data.Gems += amount
		pushProfile(player)
	end
end

local function getUnitLevel(player, name)
	local data = profiles[player]
	return data and data.UnitLevel[name] or 1
end

local function getUnitStars(player, name)
	local data = profiles[player]
	return data and data.UnitStars[name] or 1
end

-- 給角色經驗值，會自動升級。回傳是否有升級（不會自己 push，呼叫的人負責）
local function addUnitXP(player, name, amount)
	local data = profiles[player]
	if not data or not data.Units[name] then return false end
	local level = data.UnitLevel[name] or 1
	if level >= Config.MaxUnitLevel then return false end
	local xp = (data.UnitXP[name] or 0) + amount
	local leveled = false
	while level < Config.MaxUnitLevel and xp >= Config.XPToNext(level) do
		xp -= Config.XPToNext(level)
		level += 1
		leveled = true
	end
	if level >= Config.MaxUnitLevel then xp = 0 end
	data.UnitLevel[name] = level
	data.UnitXP[name] = xp
	if leveled then
		Notify:FireClient(player, ("⬆️ %s 升到 Lv.%d！"):format(Config.Units[name].DisplayName, level))
	end
	return leveled
end

----------------------------------------------------------------
-- 玩家
----------------------------------------------------------------
local function getYen(player)
	local ls = player:FindFirstChild("leaderstats")
	return ls and ls:FindFirstChild("Yen")
end

local function addYenAll(amount)
	for _, p in ipairs(Players:GetPlayers()) do
		local yen = getYen(p)
		if yen then yen.Value += amount end
	end
end

local function notify(player, msg)
	Notify:FireClient(player, msg)
end

local function notifyAll(msg)
	Notify:FireAllClients(msg)
end

Players.PlayerAdded:Connect(function(player)
	local ls = Instance.new("Folder")
	ls.Name = "leaderstats"
	local yen = Instance.new("IntValue")
	yen.Name = "Yen"
	yen.Value = Config.StartYen
	yen.Parent = ls
	local gems = Instance.new("IntValue")
	gems.Name = "Gems"
	gems.Parent = ls
	ls.Parent = player
	loadProfile(player)
end)

Players.PlayerRemoving:Connect(function(player)
	saveProfile(player)
	profiles[player] = nil
end)

game:BindToClose(function()
	for _, p in ipairs(Players:GetPlayers()) do
		saveProfile(p)
	end
end)

-- 每 2 分鐘自動存檔
task.spawn(function()
	while true do
		task.wait(120)
		for _, p in ipairs(Players:GetPlayers()) do
			saveProfile(p)
		end
	end
end)

----------------------------------------------------------------
-- 抽卡 / 隊伍
----------------------------------------------------------------
local function rollUnit()
	local r = math.random() * 100
	local acc = 0
	local rarity = Config.RarityOrder[1]
	for _, rar in ipairs(Config.RarityOrder) do
		acc += Config.Rarities[rar].Chance
		if r <= acc then
			rarity = rar
			break
		end
	end
	local pool = Config.UnitsByRarity[rarity] or Config.UnitsByRarity[Config.RarityOrder[1]]
	return pool[math.random(1, #pool)]
end

SummonFn.OnServerInvoke = function(player, count)
	local data = profiles[player]
	if not data then return false, "資料載入中，請稍候" end
	count = (count == 10) and 10 or 1
	local cost = (count == 10) and Config.SummonCost10 or Config.SummonCost1
	if data.Gems < cost then
		return false, "寶石不足！"
	end
	data.Gems -= cost
	local results = {}
	for _ = 1, count do
		local name = rollUnit()
		data.Units[name] = (data.Units[name] or 0) + 1
		data.UnitLevel[name] = data.UnitLevel[name] or 1
		data.UnitXP[name] = data.UnitXP[name] or 0
		data.UnitStars[name] = data.UnitStars[name] or 1
		table.insert(results, name)
		local rar = Config.Units[name].Rarity
		if Config.HighRarity[rar] then
			notifyAll(("✨ %s 抽到了【%s】%s！"):format(
				player.DisplayName, Config.Rarities[rar].DisplayName, Config.Units[name].DisplayName))
		end
	end
	pushProfile(player)
	return true, results
end

EquipFn.OnServerInvoke = function(player, name)
	local data = profiles[player]
	if not data or typeof(name) ~= "string" or not data.Units[name] then
		return false, "你沒有這個角色"
	end
	local idx = table.find(data.Equipped, name)
	if idx then
		table.remove(data.Equipped, idx)
	else
		if #data.Equipped >= Config.MaxEquipped then
			return false, ("隊伍最多 %d 個角色"):format(Config.MaxEquipped)
		end
		table.insert(data.Equipped, name)
	end
	pushProfile(player)
	return true
end

-- 升星：消耗重複角色
StarUpFn.OnServerInvoke = function(player, name)
	local data = profiles[player]
	if not data or typeof(name) ~= "string" or not data.Units[name] then
		return false, "你沒有這個角色"
	end
	local stars = data.UnitStars[name] or 1
	if stars >= Config.MaxStars then
		return false, "已經是最高星級"
	end
	local cost = Config.StarCost(stars)
	local dupes = data.Units[name] - 1
	if dupes < cost then
		return false, ("需要 %d 個重複角色（目前 %d 個）"):format(cost, dupes)
	end
	data.Units[name] -= cost
	data.UnitStars[name] = stars + 1
	-- 已經放在場上的同名角色也立刻變強
	for _, u in pairs(state.units) do
		if u.owner == player and u.name == name then
			u.stars = stars + 1
			u.stats = Config.GetStats(u.name, u.level, u.unitLevel, u.stars)
			u.model:SetAttribute("Stars", u.stars)
		end
	end
	pushProfile(player)
	return true, stars + 1
end

GetProfileFn.OnServerInvoke = function(player)
	local t = 0
	while not profiles[player] and t < 15 do
		t += task.wait(0.2)
	end
	return profiles[player]
end

----------------------------------------------------------------
-- 地圖
----------------------------------------------------------------
local mapFolder, enemyFolder, unitFolder, effectFolder

local function makePart(props)
	local p = Instance.new("Part")
	p.Anchored = true
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	for k, v in pairs(props) do
		p[k] = v
	end
	return p
end

local function buildMap()
	local old = workspace:FindFirstChild("Baseplate")
	if old then old:Destroy() end

	mapFolder = Instance.new("Folder")
	mapFolder.Name = "TDMap"
	mapFolder.Parent = workspace

	makePart({
		Name = "Ground",
		Size = Vector3.new(Config.MapSize, 1, Config.MapSize),
		Position = Vector3.new(0, -0.5, 0),
		Color = Color3.fromRGB(110, 190, 90),
		Material = Enum.Material.Grass,
		Parent = mapFolder,
	})

	-- 道路
	for i = 1, #WP - 1 do
		local a, b = WP[i], WP[i + 1]
		local len = (b - a).Magnitude + Config.PathWidth
		local mid = (a + b) / 2
		makePart({
			Name = "Path",
			Size = Vector3.new(Config.PathWidth, 0.2, len),
			CFrame = CFrame.lookAt(mid, b) + Vector3.new(0, 0.1, 0),
			Color = Color3.fromRGB(205, 175, 120),
			Material = Enum.Material.Sand,
			CanCollide = false,
			Parent = mapFolder,
		})
	end

	-- 起點傳送門
	makePart({
		Name = "Portal",
		Shape = Enum.PartType.Cylinder,
		Size = Vector3.new(1, 12, 12),
		CFrame = CFrame.new(WP[1] + Vector3.new(-3, 6, 0)) * CFrame.Angles(0, 0, 0),
		Color = Color3.fromRGB(150, 50, 220),
		Material = Enum.Material.Neon,
		Transparency = 0.3,
		CanCollide = false,
		Parent = mapFolder,
	})

	-- 終點基地（神社風）
	local last = WP[#WP]
	local baseFolder = Instance.new("Model")
	baseFolder.Name = "Base"
	baseFolder.Parent = mapFolder
	local red = Color3.fromRGB(200, 40, 40)
	for _, dz in ipairs({ -5, 5 }) do
		makePart({ Size = Vector3.new(1.5, 14, 1.5), Position = last + Vector3.new(4, 7, dz), Color = red, Parent = baseFolder })
	end
	makePart({ Size = Vector3.new(2.5, 1.5, 16), Position = last + Vector3.new(4, 14, 0), Color = red, Parent = baseFolder })
	makePart({ Size = Vector3.new(1.5, 1, 13), Position = last + Vector3.new(4, 11.5, 0), Color = red, Parent = baseFolder })
	makePart({
		Name = "Crystal",
		Size = Vector3.new(5, 5, 5),
		CFrame = CFrame.new(last + Vector3.new(10, 4, 0)) * CFrame.Angles(math.rad(45), 0, math.rad(45)),
		Color = Color3.fromRGB(100, 230, 255),
		Material = Enum.Material.Neon,
		Parent = baseFolder,
	})

	-- 出生點
	local spawn = Instance.new("SpawnLocation")
	spawn.Anchored = true
	spawn.Size = Vector3.new(10, 1, 10)
	spawn.Position = Vector3.new(0, 0.5, 85)
	spawn.Neutral = true
	spawn.Duration = 0
	spawn.Color = Color3.fromRGB(255, 255, 255)
	spawn.Parent = mapFolder

	enemyFolder = Instance.new("Folder")
	enemyFolder.Name = "TDEnemies"
	enemyFolder.Parent = workspace

	unitFolder = Instance.new("Folder")
	unitFolder.Name = "TDUnits"
	unitFolder.Parent = workspace

	effectFolder = Instance.new("Folder")
	effectFolder.Name = "TDEffects"
	effectFolder.Parent = workspace
end

buildMap()

----------------------------------------------------------------
-- 特效
----------------------------------------------------------------
local function effectPart(props, life)
	local p = makePart(props)
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.Material = props.Material or Enum.Material.Neon
	p.Parent = effectFolder
	Debris:AddItem(p, life or 0.15)
	return p
end

local function beamEffect(from, to, color, width)
	local dist = (to - from).Magnitude
	effectPart({
		Size = Vector3.new(width, width, dist),
		CFrame = CFrame.lookAt(from, to) * CFrame.new(0, 0, -dist / 2),
		Color = color,
	}, 0.12)
end

local function burstEffect(pos, radius, color)
	effectPart({
		Shape = Enum.PartType.Ball,
		Size = Vector3.new(radius * 2, radius * 2, radius * 2),
		Position = pos,
		Color = color,
		Transparency = 0.55,
	}, 0.2)
end

local function slashEffect(pos, color)
	local cf = CFrame.new(pos) * CFrame.Angles(0, math.random() * math.pi, math.rad(math.random(-40, 40)))
	effectPart({ Size = Vector3.new(0.3, 0.3, 6), CFrame = cf, Color = color }, 0.12)
	effectPart({ Size = Vector3.new(0.3, 0.3, 6), CFrame = cf * CFrame.Angles(0, math.rad(90), 0), Color = color }, 0.12)
end

local function lightningEffect(pos, radius, color)
	local top = pos + Vector3.new(math.random(-3, 3), 40, math.random(-3, 3))
	beamEffect(top, pos, color, 1.2)
	burstEffect(pos, radius, color)
end

local function floatingText(pos, text, color)
	local anchor = effectPart({ Size = Vector3.new(0.1, 0.1, 0.1), Position = pos, Transparency = 1 }, 1)
	local bb = Instance.new("BillboardGui")
	bb.Size = UDim2.fromOffset(120, 40)
	bb.AlwaysOnTop = true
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
end

----------------------------------------------------------------
-- 敵人
----------------------------------------------------------------
local function spawnEnemy(name, hpMult)
	local def = Config.Enemies[name]
	local s = def.Size
	local hp = math.floor(def.Health * hpMult)

	local body = makePart({
		Name = name,
		Size = Vector3.new(s, s, s),
		Color = def.Color,
		Material = Enum.Material.SmoothPlastic,
		CanCollide = false,
	})

	-- 眼睛（跟身體焊接）
	for _, side in ipairs({ -1, 1 }) do
		local eye = Instance.new("Part")
		eye.Size = Vector3.new(s * 0.18, s * 0.28, 0.1)
		eye.Color = def.Boss and Color3.fromRGB(255, 40, 40) or Color3.new(0, 0, 0)
		eye.Material = Enum.Material.Neon
		eye.CanCollide = false
		eye.CanQuery = false
		eye.Massless = true
		eye.Anchored = false
		eye.CFrame = body.CFrame * CFrame.new(side * s * 0.22, s * 0.12, -s / 2 - 0.05)
		local weld = Instance.new("WeldConstraint")
		weld.Part0 = body
		weld.Part1 = eye
		weld.Parent = eye
		eye.Parent = body
	end

	-- 血條
	local bb = Instance.new("BillboardGui")
	bb.Size = UDim2.fromOffset(def.Boss and 160 or 60, def.Boss and 30 or 8)
	bb.StudsOffset = Vector3.new(0, s / 2 + 1.5, 0)
	bb.AlwaysOnTop = true
	bb.Parent = body
	local bg = Instance.new("Frame")
	bg.Size = UDim2.new(1, 0, 0, def.Boss and 12 or 8)
	bg.Position = UDim2.new(0, 0, 1, def.Boss and -12 or -8)
	bg.BackgroundColor3 = Color3.fromRGB(40, 0, 0)
	bg.BorderSizePixel = 0
	bg.Parent = bb
	local fill = Instance.new("Frame")
	fill.Size = UDim2.fromScale(1, 1)
	fill.BackgroundColor3 = def.Boss and Color3.fromRGB(255, 60, 200) or Color3.fromRGB(60, 230, 60)
	fill.BorderSizePixel = 0
	fill.Parent = bg
	if def.Boss then
		local title = Instance.new("TextLabel")
		title.Size = UDim2.new(1, 0, 0, 16)
		title.BackgroundTransparency = 1
		title.Text = "BOSS・" .. def.DisplayName
		title.TextColor3 = Color3.fromRGB(255, 220, 255)
		title.TextStrokeTransparency = 0
		title.Font = Enum.Font.GothamBlack
		title.TextScaled = true
		title.Parent = bb
		notifyAll("⚠️ BOSS 出現：" .. def.DisplayName)
	end

	local start = WP[1] + Vector3.new(0, s / 2, 0)
	body.CFrame = CFrame.lookAt(start, WP[2] + Vector3.new(0, s / 2, 0))
	body.Parent = enemyFolder

	table.insert(state.enemies, {
		def = def,
		part = body,
		bar = fill,
		hp = hp,
		maxHp = hp,
		pos = start,
		target = 2,
		yOff = s / 2,
		progress = 0,
		slowUntil = 0,
		slowFactor = 1,
		dead = false,
	})
end

local function damageEnemy(e, dmg)
	if e.dead then return end
	e.hp -= dmg
	if e.hp <= 0 then
		e.dead = true
		if e.def.Reward > 0 then
			addYenAll(e.def.Reward)
			floatingText(e.pos + Vector3.new(0, e.yOff + 1, 0), "+¥" .. e.def.Reward, Color3.fromRGB(255, 230, 80))
		end
		e.part:Destroy()
	else
		e.bar.Size = UDim2.fromScale(e.hp / e.maxHp, 1)
	end
end

local function updateEnemies(dt)
	local now = os.clock()
	for i = #state.enemies, 1, -1 do
		local e = state.enemies[i]
		if e.dead then
			table.remove(state.enemies, i)
			continue
		end
		local speed = e.def.Speed * (now < e.slowUntil and e.slowFactor or 1)
		local move = speed * dt
		e.progress += move
		while move > 0 and e.target <= #WP do
			local goal = WP[e.target] + Vector3.new(0, e.yOff, 0)
			local d = (goal - e.pos).Magnitude
			if d <= move then
				e.pos = goal
				move -= d
				e.target += 1
			else
				e.pos += (goal - e.pos).Unit * move
				move = 0
			end
		end
		if e.target > #WP then
			-- 到達基地
			setBaseHealth(state.baseHealth - e.def.Damage)
			e.dead = true
			e.part:Destroy()
			table.remove(state.enemies, i)
		else
			local goal = WP[e.target] + Vector3.new(0, e.yOff, 0)
			e.part.CFrame = CFrame.lookAt(e.pos, goal)
		end
	end
end

----------------------------------------------------------------
-- 角色模型（原創 Q 版造型）
----------------------------------------------------------------
local SKIN = Color3.fromRGB(255, 220, 190)

local function updateTag(model)
	local name = model:GetAttribute("UnitName")
	local level = model:GetAttribute("Level")
	local max = Config.MaxLevel(name)
	local head = model:FindFirstChild("Head")
	local label = head and head:FindFirstChild("Tag") and head.Tag:FindFirstChild("Label")
	if label then
		label.Text = ("%s Lv.%d\n%s  強化 %s"):format(
			Config.Units[name].DisplayName,
			model:GetAttribute("UnitLevel") or 1,
			string.rep("★", model:GetAttribute("Stars") or 1),
			level >= max and "MAX" or (level .. "/" .. max))
	end
end

local function buildUnitModel(name, pos, owner)
	local def = Config.Units[name]
	local rar = Config.Rarities[def.Rarity]
	local model = Instance.new("Model")
	model.Name = name
	local root = CFrame.new(pos)

	local function part(size, offset, color, extra)
		local p = makePart({
			Size = size,
			CFrame = root * offset,
			Color = color,
			Material = Enum.Material.SmoothPlastic,
			CanCollide = false,
		})
		if extra then
			for k, v in pairs(extra) do p[k] = v end
		end
		p.Parent = model
		return p
	end

	-- 稀有度光圈底座
	part(Vector3.new(0.3, 4.5, 4.5), CFrame.new(0, 0.15, 0) * CFrame.Angles(0, 0, math.rad(90)), rar.Color,
		{ Shape = Enum.PartType.Cylinder, Material = Enum.Material.Neon, Transparency = 0.35, Name = "Platform" })

	local outfit, hair = def.Colors.Outfit, def.Colors.Hair
	-- 腿
	part(Vector3.new(0.6, 1.2, 0.6), CFrame.new(-0.35, 0.9, 0), outfit)
	part(Vector3.new(0.6, 1.2, 0.6), CFrame.new(0.35, 0.9, 0), outfit)
	-- 身體
	part(Vector3.new(1.6, 1.4, 0.9), CFrame.new(0, 2.2, 0), outfit, { Name = "Torso" })
	-- 手
	part(Vector3.new(0.5, 1.3, 0.5), CFrame.new(-1.05, 2.2, 0), SKIN)
	part(Vector3.new(0.5, 1.3, 0.5), CFrame.new(1.05, 2.2, 0), SKIN)
	-- 大頭（Q 版）
	part(Vector3.new(1.9, 1.8, 1.8), CFrame.new(0, 3.85, 0), SKIN, { Name = "Head" })
	-- 頭髮
	part(Vector3.new(2.1, 0.7, 2.0), CFrame.new(0, 4.85, 0.05), hair)
	part(Vector3.new(2.1, 1.6, 0.5), CFrame.new(0, 4.1, 0.85), hair)
	part(Vector3.new(0.4, 0.9, 0.5), CFrame.new(0.7, 5.3, -0.2) * CFrame.Angles(0, 0, math.rad(-25)), hair) -- 呆毛
	-- 大眼睛
	for _, x in ipairs({ -0.45, 0.45 }) do
		part(Vector3.new(0.38, 0.55, 0.1), CFrame.new(x, 3.85, -0.92), Color3.fromRGB(30, 30, 40))
		part(Vector3.new(0.14, 0.14, 0.05), CFrame.new(x + 0.08, 3.98, -0.98), Color3.new(1, 1, 1),
			{ Material = Enum.Material.Neon })
	end

	-- 武器
	if def.Weapon == "Sword" then
		part(Vector3.new(0.2, 0.25, 3.6), CFrame.new(1.05, 1.6, -1.6), Color3.fromRGB(220, 230, 240),
			{ Material = Enum.Material.Metal })
	elseif def.Weapon == "Bow" then
		part(Vector3.new(0.2, 3.2, 0.25), CFrame.new(-1.05, 2.2, -0.6), Color3.fromRGB(120, 80, 40))
	elseif def.Weapon == "Staff" then
		part(Vector3.new(0.25, 4, 0.25), CFrame.new(1.3, 2.4, -0.3), Color3.fromRGB(110, 70, 40))
		part(Vector3.new(0.8, 0.8, 0.8), CFrame.new(1.3, 4.6, -0.3), def.EffectColor or rar.Color,
			{ Shape = Enum.PartType.Ball, Material = Enum.Material.Neon })
	end

	-- 高稀有度光效
	local platform = model:FindFirstChild("Platform")
	if Config.HighRarity[def.Rarity] then
		local light = Instance.new("PointLight")
		light.Color = rar.Color
		light.Range = 12
		light.Brightness = 2
		light.Parent = platform
	end
	if def.Rarity == "Mythic" or def.Rarity == "Secret" then
		local pe = Instance.new("ParticleEmitter")
		pe.Color = ColorSequence.new(rar.Color)
		pe.LightEmission = 1
		pe.Rate = 15
		pe.Lifetime = NumberRange.new(1, 1.5)
		pe.Speed = NumberRange.new(2, 4)
		pe.Size = NumberSequence.new(0.4, 0)
		pe.Parent = platform
	end

	-- 名牌
	local head = model:FindFirstChild("Head")
	local bb = Instance.new("BillboardGui")
	bb.Name = "Tag"
	bb.Size = UDim2.fromOffset(140, 34)
	bb.StudsOffset = Vector3.new(0, 2.6, 0)
	bb.MaxDistance = 120
	bb.Parent = head
	local label = Instance.new("TextLabel")
	label.Name = "Label"
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.TextColor3 = rar.Color
	label.TextStrokeTransparency = 0
	label.Font = Enum.Font.GothamBold
	label.TextScaled = true
	label.Parent = bb

	model.WorldPivot = root
	model:SetAttribute("UnitName", name)
	model:SetAttribute("Owner", owner.UserId)
	model:SetAttribute("Level", 1)
	model:SetAttribute("Spent", def.Cost)
	model.Parent = unitFolder
	return model
end

----------------------------------------------------------------
-- 放置 / 升級 / 賣出
----------------------------------------------------------------
local function unitPositions()
	local list = {}
	for _, u in pairs(state.units) do
		table.insert(list, u.position)
	end
	return list
end

local function countPlaced(player, name)
	local n = 0
	for _, u in pairs(state.units) do
		if u.owner == player and u.name == name then n += 1 end
	end
	return n
end

local function placeUnit(player, name, pos)
	if typeof(name) ~= "string" or typeof(pos) ~= "Vector3" then return end
	local def = Config.Units[name]
	local data = profiles[player]
	if not def or not data then return end
	if not table.find(data.Equipped, name) then
		return notify(player, "這個角色不在你的隊伍裡")
	end
	if countPlaced(player, name) >= def.Limit then
		return notify(player, ("%s 最多只能放 %d 個"):format(def.DisplayName, def.Limit))
	end
	pos = Vector3.new(pos.X, 0, pos.Z)
	local ok, reason = Config.CheckPlacement(pos, unitPositions())
	if not ok then
		return notify(player, reason)
	end
	local yen = getYen(player)
	if not yen or yen.Value < def.Cost then
		return notify(player, "金錢不足！")
	end
	yen.Value -= def.Cost

	state.nextUnitId += 1
	local id = state.nextUnitId
	local unitLevel = getUnitLevel(player, name)
	local stars = getUnitStars(player, name)
	local model = buildUnitModel(name, pos, player)
	model:SetAttribute("UnitId", id)
	model:SetAttribute("UnitLevel", unitLevel)
	model:SetAttribute("Stars", stars)
	model:GetAttributeChangedSignal("Stars"):Connect(function() updateTag(model) end)
	updateTag(model)
	state.units[id] = {
		id = id,
		name = name,
		def = def,
		owner = player,
		model = model,
		position = pos,
		level = 1,
		spent = def.Cost,
		unitLevel = unitLevel,
		stars = stars,
		stats = Config.GetStats(name, 1, unitLevel, stars),
		lastAttack = 0,
	}
end

local function upgradeUnit(player, id)
	local u = state.units[id]
	if not u or u.owner ~= player then return end
	local cost = Config.GetUpgradeCost(u.name, u.level)
	if not cost then
		return notify(player, "已經是最高等級")
	end
	local yen = getYen(player)
	if not yen or yen.Value < cost then
		return notify(player, "金錢不足！")
	end
	yen.Value -= cost
	u.level += 1
	u.spent += cost
	u.stats = Config.GetStats(u.name, u.level, u.unitLevel, u.stars)
	u.model:SetAttribute("Level", u.level)
	u.model:SetAttribute("Spent", u.spent)
	updateTag(u.model)
	burstEffect(u.position + Vector3.new(0, 2.5, 0), 3, Config.Rarities[u.def.Rarity].Color)
end

local function removeUnit(id)
	local u = state.units[id]
	if u then
		u.model:Destroy()
		state.units[id] = nil
	end
end

local function sellUnit(player, id)
	local u = state.units[id]
	if not u or u.owner ~= player then return end
	local yen = getYen(player)
	if yen then
		yen.Value += math.floor(u.spent * Config.SellRatio)
	end
	removeUnit(id)
end

UnitAction.OnServerEvent:Connect(function(player, action, a, b)
	if action == "Place" then
		placeUnit(player, a, b)
	elseif action == "Upgrade" then
		upgradeUnit(player, a)
	elseif action == "Sell" then
		sellUnit(player, a)
	end
end)

Players.PlayerRemoving:Connect(function(player)
	for id, u in pairs(state.units) do
		if u.owner == player then removeUnit(id) end
	end
end)

----------------------------------------------------------------
-- 戰鬥
----------------------------------------------------------------
local function findTarget(pos, range)
	local best
	for _, e in ipairs(state.enemies) do
		if not e.dead then
			local d = Vector3.new(e.pos.X - pos.X, 0, e.pos.Z - pos.Z).Magnitude
			if d <= range and (not best or e.progress > best.progress) then
				best = e
			end
		end
	end
	return best
end

local function attack(u, target)
	local s = u.stats
	local def = u.def
	local from = u.position + Vector3.new(0, 3, 0)
	local hitPos = target.pos

	-- 轉身面向敵人
	u.model:PivotTo(CFrame.lookAt(u.position, Vector3.new(hitPos.X, 0, hitPos.Z)))

	if def.Effect == "Slash" then
		slashEffect(hitPos, def.EffectColor)
	elseif def.Effect == "Beam" then
		beamEffect(from, hitPos, def.EffectColor, 0.35)
	elseif def.Effect == "Burst" then
		beamEffect(from, hitPos, def.EffectColor, 0.5)
		burstEffect(hitPos, s.Splash or 3, def.EffectColor)
	elseif def.Effect == "Lightning" then
		lightningEffect(hitPos, s.Splash or 3, def.EffectColor)
	end

	if def.Attack == "Splash" then
		local targets = {}
		for _, e in ipairs(state.enemies) do
			if not e.dead and (e.pos - hitPos).Magnitude <= s.Splash then
				table.insert(targets, e)
			end
		end
		for _, e in ipairs(targets) do
			damageEnemy(e, s.Damage)
		end
	else
		if s.Slow then
			target.slowUntil = os.clock() + s.SlowTime
			target.slowFactor = s.Slow
		end
		damageEnemy(target, s.Damage)
	end
end

local function updateUnits()
	local now = os.clock()
	for _, u in pairs(state.units) do
		if u.def.Attack ~= "Farm" and now - u.lastAttack >= u.stats.Cooldown then
			local target = findTarget(u.position, u.stats.Range)
			if target then
				u.lastAttack = now
				attack(u, target)
			end
		end
	end
end

RunService.Heartbeat:Connect(function(dt)
	updateEnemies(dt)
	updateUnits()
end)

----------------------------------------------------------------
-- 波次流程
----------------------------------------------------------------
local function resetMatch()
	for _, e in ipairs(state.enemies) do
		if e.part then e.part:Destroy() end
	end
	state.enemies = {}
	for id in pairs(state.units) do
		removeUnit(id)
	end
	setBaseHealth(Config.BaseMaxHealth)
	ReplicatedStorage:SetAttribute("Wave", 0)
	for _, p in ipairs(Players:GetPlayers()) do
		local yen = getYen(p)
		if yen then yen.Value = Config.StartYen end
	end
end

local function waveEndRewards(wave)
	-- 每波基本收入
	addYenAll(100 + 25 * wave)
	-- 招財角色收入
	for _, u in pairs(state.units) do
		if u.def.Attack == "Farm" and u.owner.Parent then
			local yen = getYen(u.owner)
			if yen then
				yen.Value += u.stats.Income
				floatingText(u.position + Vector3.new(0, 6, 0), "+¥" .. u.stats.Income, Color3.fromRGB(255, 230, 80))
			end
		end
	end
	-- 場上角色得到經驗值（同一種角色放幾隻都只算一次）
	local onField = {}
	for _, u in pairs(state.units) do
		onField[u.owner] = onField[u.owner] or {}
		onField[u.owner][u.name] = true
	end
	for owner, names in pairs(onField) do
		for name in pairs(names) do
			addUnitXP(owner, name, Config.XPPerWave)
		end
	end
	-- 寶石（giveGems 會順便把新的等級 / 經驗推給玩家）
	for _, p in ipairs(Players:GetPlayers()) do
		giveGems(p, Config.GemsPerWave)
	end
end

local function lost()
	return state.baseHealth <= 0
end

local function runWave(w)
	local groups, hpMult = Config.GetWave(w)
	for _, g in ipairs(groups) do
		local name, count, interval = g[1], g[2], g[3]
		for _ = 1, count do
			if lost() then return end
			spawnEnemy(name, hpMult)
			task.wait(interval)
		end
	end
	while #state.enemies > 0 and not lost() do
		task.wait(0.25)
	end
end

while true do
	resetMatch()
	while #Players:GetPlayers() == 0 do
		setStatus("等待玩家加入…")
		task.wait(1)
	end
	for t = Config.IntermissionTime, 1, -1 do
		setStatus(("準備時間：%d 秒（先召喚角色、設定隊伍並放置角色！）"):format(t))
		task.wait(1)
	end

	local won = true
	for w = 1, Config.TotalWaves do
		ReplicatedStorage:SetAttribute("Wave", w)
		setStatus(("第 %d / %d 波"):format(w, Config.TotalWaves))
		runWave(w)
		if lost() then
			won = false
			break
		end
		waveEndRewards(w)
		if w < Config.TotalWaves then
			for t = Config.TimeBetweenWaves, 1, -1 do
				setStatus(("第 %d 波完成！下一波 %d 秒後開始"):format(w, t))
				task.wait(1)
			end
		end
	end

	if won then
		setStatus(("🎉 勝利！所有玩家獲得 %d 寶石"):format(Config.WinGems))
		for _, p in ipairs(Players:GetPlayers()) do
			local data = profiles[p]
			if data then
				for _, name in ipairs(data.Equipped) do
					addUnitXP(p, name, Config.WinXP)
				end
			end
			giveGems(p, Config.WinGems)
			saveProfile(p)
		end
	else
		setStatus("💀 基地被攻破了…遊戲即將重新開始")
		for _, p in ipairs(Players:GetPlayers()) do
			saveProfile(p)
		end
	end
	task.wait(10)
end
