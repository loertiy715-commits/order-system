-- TDData (ModuleScript)  ServerScriptService
-- 玩家存檔：寶石、潛能方塊、等級、角色背包（等級 / 星級 / 潛能）、隊伍、卡池保底、通關紀錄
-- 注意：要在 Studio 的「遊戲設定 > 安全性」開啟「允許 Studio 存取 API 服務」才能在 Studio 存檔

local DataStoreService = game:GetService("DataStoreService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage:WaitForChild("TDConfig"))

local TDData = {}
local profiles = {}
local remotes
local rng = Random.new()

local store, oldStore
do
	local ok, result = pcall(function()
		return DataStoreService:GetDataStore("AnimeTD_Profiles_v2")
	end)
	if ok then
		store = result
		pcall(function() oldStore = DataStoreService:GetDataStore("AnimeTD_Profiles_v1") end)
	else
		warn("[TD] DataStore 無法使用，進度不會保存：", result)
	end
end

----------------------------------------------------------------
-- 存檔格式
----------------------------------------------------------------
local function rollGrade()
	local total = 0
	for _, g in ipairs(Config.PotentialGrades) do total += g.Weight end
	local r = rng:NextNumber() * total
	for _, g in ipairs(Config.PotentialGrades) do
		r -= g.Weight
		if r <= 0 then return g.Grade end
	end
	return "B"
end

local function rollPotential()
	local pot = {}
	for _, s in ipairs(Config.PotentialStats) do pot[s.Key] = rollGrade() end
	return pot
end

local function defaultProfile()
	return {
		Version = 2,
		Gems = Config.StartingGems,
		Cubes = Config.StartingCubes,
		Level = 1, XP = 0,
		Units = {}, UnitLevel = {}, UnitXP = {}, UnitStars = {}, UnitPotential = {},
		Equipped = {},
		StarterChosen = false,
		Pity = {},
		Cleared = {},
		DailyClaimed = -1,
		Stats = { Summons = 0, Wins = 0, Kills = 0 },
	}
end

local function num(v, default) return tonumber(v) or default end
local function tbl(v) return type(v) == "table" and v or {} end

local function sanitize(data)
	if type(data) ~= "table" then return defaultProfile() end
	local d = defaultProfile()
	d.Gems = math.max(0, math.floor(num(data.Gems, Config.StartingGems)))
	d.Cubes = math.max(0, math.floor(num(data.Cubes, Config.StartingCubes)))
	d.Level = math.max(1, math.floor(num(data.Level, 1)))
	d.XP = math.max(0, math.floor(num(data.XP, 0)))
	local oldLevel, oldXP, oldStars, oldPot = tbl(data.UnitLevel), tbl(data.UnitXP), tbl(data.UnitStars), tbl(data.UnitPotential)
	for name, count in pairs(tbl(data.Units)) do
		if Config.Units[name] then
			d.Units[name] = math.max(1, math.floor(num(count, 1)))
			d.UnitLevel[name] = math.clamp(math.floor(num(oldLevel[name], 1)), 1, Config.MaxUnitLevel)
			d.UnitXP[name] = math.max(0, math.floor(num(oldXP[name], 0)))
			d.UnitStars[name] = math.clamp(math.floor(num(oldStars[name], 1)), 1, Config.MaxStars)
			local pot = {}
			local src = tbl(oldPot[name])
			for _, s in ipairs(Config.PotentialStats) do
				local g = src[s.Key]
				pot[s.Key] = (type(g) == "string" and Config.GradeInfo(g).Grade == g) and g or rollGrade()
			end
			d.UnitPotential[name] = pot
		end
	end
	for _, name in ipairs(tbl(data.Equipped)) do
		if d.Units[name] and not table.find(d.Equipped, name) and #d.Equipped < Config.MaxEquipped then
			table.insert(d.Equipped, name)
		end
	end
	for id in pairs(Config.Banners) do
		local p = tbl(tbl(data.Pity)[id])
		d.Pity[id] = { Mythic = math.max(0, math.floor(num(p.Mythic, 0))), Secret = math.max(0, math.floor(num(p.Secret, 0))) }
	end
	for key, v in pairs(tbl(data.Cleared)) do
		if v == true and type(key) == "string" then d.Cleared[key] = true end
	end
	d.DailyClaimed = math.floor(num(data.DailyClaimed, -1))
	local st = tbl(data.Stats)
	d.Stats.Summons = math.floor(num(st.Summons, 0))
	d.Stats.Wins = math.floor(num(st.Wins, 0))
	d.Stats.Kills = math.floor(num(st.Kills, 0))
	-- 舊存檔已經有角色的，就當作選過初始角色了
	d.StarterChosen = data.StarterChosen == true or next(d.Units) ~= nil
	return d
end

----------------------------------------------------------------
-- 讀寫
----------------------------------------------------------------
function TDData.Get(player)
	return profiles[player]
end

function TDData.Push(player)
	local data = profiles[player]
	if not data then return end
	remotes.ProfileUpdated:FireClient(player, data)
	local ls = player:FindFirstChild("leaderstats")
	if ls then
		ls.Gems.Value = data.Gems
		ls.Level.Value = data.Level
	end
end

function TDData.Notify(player, text, kind)
	remotes.Notify:FireClient(player, text, kind or "Info")
end

local function load(player)
	local data
	if store then
		local ok, result = pcall(function() return store:GetAsync("p_" .. player.UserId) end)
		if ok then
			data = result
		else
			warn("[TD] 讀取存檔失敗：", result)
		end
		if data == nil and oldStore then
			-- 從第一版的存檔搬過來
			local ok2, old = pcall(function() return oldStore:GetAsync("p_" .. player.UserId) end)
			if ok2 and type(old) == "table" then data = old end
		end
	end
	if not player.Parent then return end
	profiles[player] = sanitize(data)
	TDData.Push(player)
end

local function save(player)
	local data = profiles[player]
	if not (store and data) then return end
	local ok, err = pcall(function() store:SetAsync("p_" .. player.UserId, data) end)
	if not ok then warn("[TD] 存檔失敗：", err) end
end

----------------------------------------------------------------
-- 進度
----------------------------------------------------------------
TDData.ClearKey = Config.ClearKey

function TDData.IsUnlocked(data, worldId, act, difficulty)
	return Config.IsUnlocked(data.Cleared, worldId, act, difficulty)
end

-- 回傳是否第一次通關
function TDData.MarkCleared(player, worldId, act, difficulty)
	local data = profiles[player]
	if not data then return false end
	local key = TDData.ClearKey(worldId, act, difficulty)
	local first = not data.Cleared[key]
	data.Cleared[key] = true
	return first
end

function TDData.AddGems(player, amount)
	local data = profiles[player]
	if data then data.Gems += amount end
end

function TDData.AddCubes(player, amount)
	local data = profiles[player]
	if data then data.Cubes += amount end
end

-- 玩家經驗值；回傳升了幾級（每升一級送 25 寶石）
function TDData.AddPlayerXP(player, amount)
	local data = profiles[player]
	if not data then return 0 end
	data.XP += amount
	local ups = 0
	while data.XP >= Config.PlayerXPToNext(data.Level) do
		data.XP -= Config.PlayerXPToNext(data.Level)
		data.Level += 1
		data.Gems += 25
		ups += 1
	end
	return ups
end

-- 角色經驗值；回傳是否升級
function TDData.AddUnitXP(player, name, amount)
	local data = profiles[player]
	if not data or not data.Units[name] then return false end
	local level = data.UnitLevel[name]
	if level >= Config.MaxUnitLevel then return false end
	local xp = data.UnitXP[name] + amount
	local up = false
	while level < Config.MaxUnitLevel and xp >= Config.XPToNext(level) do
		xp -= Config.XPToNext(level)
		level += 1
		up = true
	end
	if level >= Config.MaxUnitLevel then xp = 0 end
	data.UnitLevel[name] = level
	data.UnitXP[name] = xp
	return up
end

function TDData.GetProgress(player, name)
	local data = profiles[player]
	if not data or not data.Units[name] then return { Level = 1, Stars = 1, Potential = {} } end
	return { Level = data.UnitLevel[name], Stars = data.UnitStars[name], Potential = data.UnitPotential[name] }
end

----------------------------------------------------------------
-- 召喚
----------------------------------------------------------------
local function giveUnit(data, name)
	local isNew = data.Units[name] == nil
	if isNew then
		data.Units[name] = 1
		data.UnitLevel[name] = 1
		data.UnitXP[name] = 0
		data.UnitStars[name] = 1
		data.UnitPotential[name] = rollPotential()
		if #data.Equipped < Config.MaxEquipped then table.insert(data.Equipped, name) end
	else
		data.Units[name] += 1
	end
	return isNew
end

local function pickRarity(banner, pity)
	if pity.Secret >= banner.Pity.Secret then return "Secret" end
	if pity.Mythic >= banner.Pity.Mythic then return "Mythic" end
	local r = rng:NextNumber() * 100
	for i = #Config.RarityOrder, 1, -1 do
		local rarity = Config.RarityOrder[i]
		r -= banner.Rates[rarity] or 0
		if r <= 0 then return rarity end
	end
	return "Common"
end

local function pickUnit(banner, rarity)
	for name, chance in pairs(banner.Featured) do
		if Config.Units[name].Rarity == rarity and rng:NextNumber() < chance then
			return name
		end
	end
	local list = Config.UnitsByRarity[rarity] or Config.UnitsByRarity.Common
	return list[rng:NextInteger(1, #list)]
end

local function summon(player, bannerId, count)
	local data = profiles[player]
	local banner = Config.Banners[bannerId]
	if not data or not banner or (count ~= 1 and count ~= 10) then return { Ok = false, Error = "無效的召喚" } end
	if not data.StarterChosen then return { Ok = false, Error = "請先選擇初始角色" } end
	local cost = count == 10 and Config.SummonCost10 or Config.SummonCost1
	if data.Gems < cost then return { Ok = false, Error = "寶石不足" } end
	data.Gems -= cost
	local pity = data.Pity[bannerId]
	local results = {}
	for _ = 1, count do
		pity.Mythic += 1
		pity.Secret += 1
		local rarity = pickRarity(banner, pity)
		if rarity == "Secret" then
			pity.Secret = 0
			pity.Mythic = 0
		elseif rarity == "Mythic" then
			pity.Mythic = 0
		end
		local name = pickUnit(banner, rarity)
		local isNew = giveUnit(data, name)
		table.insert(results, { Name = name, New = isNew })
	end
	data.Stats.Summons += count
	TDData.Push(player)
	return { Ok = true, Results = results }
end

----------------------------------------------------------------
-- 其他操作
----------------------------------------------------------------
local function equip(player, name)
	local data = profiles[player]
	if not data or type(name) ~= "string" or not data.Units[name] then return false end
	local idx = table.find(data.Equipped, name)
	if idx then
		if #data.Equipped <= 1 then
			TDData.Notify(player, "隊伍至少要有一個角色", "Error")
			return false
		end
		table.remove(data.Equipped, idx)
	else
		if #data.Equipped >= Config.MaxEquipped then
			TDData.Notify(player, "隊伍已滿（最多 " .. Config.MaxEquipped .. " 個）", "Error")
			return false
		end
		table.insert(data.Equipped, name)
	end
	TDData.Push(player)
	return true
end

local function starUp(player, name)
	local data = profiles[player]
	if not data or type(name) ~= "string" or not data.Units[name] then return false end
	local stars = data.UnitStars[name]
	if stars >= Config.MaxStars then return false end
	local cost = Config.StarCost(stars)
	if data.Units[name] - 1 < cost then
		TDData.Notify(player, "重複角色不足（需要 " .. cost .. " 個）", "Error")
		return false
	end
	data.Units[name] -= cost
	data.UnitStars[name] = stars + 1
	TDData.Notify(player, Config.Units[name].DisplayName .. " 升到 " .. Config.StarText(stars + 1), "Good")
	TDData.Push(player)
	return true
end

local function reroll(player, name, stat)
	local data = profiles[player]
	if not data or type(name) ~= "string" or not data.Units[name] then return { Ok = false } end
	local all = stat == "All"
	local valid = all
	for _, s in ipairs(Config.PotentialStats) do
		if s.Key == stat then valid = true end
	end
	if not valid then return { Ok = false } end
	local cost = all and Config.RerollAllCost or Config.RerollCost
	if data.Cubes < cost then return { Ok = false, Error = "潛能方塊不足" } end
	data.Cubes -= cost
	local pot = data.UnitPotential[name]
	for _, s in ipairs(Config.PotentialStats) do
		if all or s.Key == stat then pot[s.Key] = rollGrade() end
	end
	TDData.Push(player)
	return { Ok = true, Potential = pot }
end

local function chooseStarter(player, name)
	local data = profiles[player]
	if not data or data.StarterChosen or not table.find(Config.StarterChoices, name) then return false end
	giveUnit(data, name)
	data.StarterChosen = true
	TDData.Notify(player, "🎉 獲得 " .. Config.Units[name].DisplayName .. "！到召喚神殿抽更多角色吧", "Good")
	TDData.Push(player)
	return true
end

----------------------------------------------------------------
-- 初始化
----------------------------------------------------------------
function TDData.Init(r)
	remotes = r
	remotes.GetProfile.OnServerInvoke = function(player)
		local t = os.clock()
		while not profiles[player] and os.clock() - t < 15 and player.Parent do task.wait(0.2) end
		return profiles[player]
	end
	remotes.Summon.OnServerInvoke = function(player, bannerId, count) return summon(player, bannerId, count) end
	remotes.Equip.OnServerInvoke = function(player, name) return equip(player, name) end
	remotes.StarUp.OnServerInvoke = function(player, name) return starUp(player, name) end
	remotes.ChooseStarter.OnServerInvoke = function(player, name) return chooseStarter(player, name) end
	remotes.RerollPotential.OnServerInvoke = function(player, name, stat) return reroll(player, name, stat) end

	local function onJoin(player)
		local ls = Instance.new("Folder")
		ls.Name = "leaderstats"
		local gems = Instance.new("IntValue")
		gems.Name = "Gems"
		gems.Parent = ls
		local level = Instance.new("IntValue")
		level.Name = "Level"
		level.Parent = ls
		ls.Parent = player
		load(player)
	end
	Players.PlayerAdded:Connect(onJoin)
	for _, p in ipairs(Players:GetPlayers()) do task.spawn(onJoin, p) end
	Players.PlayerRemoving:Connect(function(player)
		save(player)
		profiles[player] = nil
	end)
	game:BindToClose(function()
		for _, p in ipairs(Players:GetPlayers()) do task.spawn(save, p) end
		task.wait(3)
	end)
	task.spawn(function()
		while true do
			task.wait(120)
			for _, p in ipairs(Players:GetPlayers()) do task.spawn(save, p) end
		end
	end)
end

TDData.Save = save
return TDData
