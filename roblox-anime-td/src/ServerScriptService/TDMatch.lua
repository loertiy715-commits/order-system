-- TDMatch (ModuleScript)  ServerScriptService
-- 戰鬥：每一場戰鬥有自己的戰場（同一個伺服器可以同時開好幾場）
-- 玩家端讀 ReplicatedStorage.Matches.<id> 的屬性來顯示介面，戰場模型在 workspace.Arenas.<id>

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local ServerScriptService = game:GetService("ServerScriptService")

local Config = require(ReplicatedStorage:WaitForChild("TDConfig"))
local TDModels = require(ReplicatedStorage:WaitForChild("TDModels"))
local TDBuilder = require(ServerScriptService:WaitForChild("TDBuilder"))
local TDData = require(ServerScriptService:WaitForChild("TDData"))

local TDMatch = {}
local remotes
local lobbySpawn = CFrame.new(0, 4, 50)
local matches = {}        -- id -> match
local playerMatch = {}    -- player -> match
local usedSlots = {}
local nextMatchId = 0

local matchesFolder = Instance.new("Folder")
matchesFolder.Name = "Matches"
matchesFolder.Parent = ReplicatedStorage
local arenasFolder = Instance.new("Folder")
arenasFolder.Name = "Arenas"
arenasFolder.Parent = workspace

local YEN_COLOR = Color3.fromRGB(255, 230, 80)

local Match = {}
Match.__index = Match

----------------------------------------------------------------
-- 小工具
----------------------------------------------------------------
local function dayNumber()
	return math.floor(os.time() / 86400)
end

function Match:Fx(...)
	for _, p in ipairs(self.players) do
		remotes.Fx:FireClient(p, ...)
	end
end

function Match:Event(...)
	for _, p in ipairs(self.players) do
		remotes.MatchEvent:FireClient(p, ...)
	end
end

function Match:Set(key, value)
	self.folder:SetAttribute(key, value)
end

local function yen(player)
	return player:GetAttribute("Yen") or 0
end

local function addYen(player, amount)
	player:SetAttribute("Yen", yen(player) + amount)
end

function Match:Alive()
	return not self.ended and self.baseHealth > 0
end

----------------------------------------------------------------
-- 建立 / 清除
----------------------------------------------------------------
function TDMatch.Start(settings)
	local slot = 1
	while usedSlots[slot] do slot += 1 end
	usedSlots[slot] = true
	nextMatchId += 1

	local world = Config.Worlds[settings.World]
	local self = setmetatable({}, Match)
	self.id = tostring(nextMatchId)
	self.slot = slot
	self.origin = Vector3.new(700 * slot, 0, 0)
	self.world = world
	self.act = settings.Act
	self.difficulty = settings.Difficulty
	self.modifier = settings.Modifier
	self.challenge = settings.Challenge == true
	self.players = {}
	self.units = {}
	self.enemies = {}
	self.nextUnitId = 0
	self.token = 0
	self.wp = {}
	for i, p in ipairs(world.Waypoints) do self.wp[i] = self.origin + p end

	self.folder = Instance.new("Folder")
	self.folder.Name = self.id
	self.arena = Instance.new("Folder")
	self.arena.Name = self.id
	self.arena.Parent = arenasFolder
	self.map = TDBuilder.BuildArena(self.arena, world, self.origin)
	self.unitsFolder = Instance.new("Folder")
	self.unitsFolder.Name = "Units"
	self.unitsFolder.Parent = self.arena
	self.enemiesFolder = Instance.new("Folder")
	self.enemiesFolder.Name = "Enemies"
	self.enemiesFolder.Parent = self.arena

	self:Set("MapName", world.Name)
	self:Set("WorldId", world.Id)
	self:Set("Act", self.act)
	self:Set("Difficulty", self.difficulty)
	self:Set("Modifier", self.modifier or "")
	self:Set("Challenge", self.challenge)
	self:Set("Origin", self.origin)
	self:Set("TotalWaves", Config.TotalWaves(self.act))
	self:Set("BaseMax", Config.BaseMaxHealth)
	self.folder.Parent = matchesFolder
	matches[self.id] = self

	for _, p in ipairs(settings.Players) do
		if p.Parent and not playerMatch[p] then
			table.insert(self.players, p)
			playerMatch[p] = self
		end
	end
	if #self.players == 0 then
		self:Destroy()
		return nil
	end
	self:Begin()
	return self
end

-- 開始（或重玩）
function Match:Begin()
	self.token += 1
	self.ended = false
	self.baseHealth = Config.BaseMaxHealth
	self.wave = 0
	self.toSpawn = 0
	self.kills = 0
	self.ready = {}
	self.replayVotes = {}
	for id in pairs(self.units) do self:RemoveUnit(id) end
	for _, e in ipairs(self.enemies) do e.part:Destroy() end
	self.enemies = {}
	self:Set("BaseHealth", self.baseHealth)
	self:Set("Wave", 0)
	self:Set("EnemiesLeft", 0)
	self:Set("State", "Prep")
	self:Set("Result", "")
	for _, p in ipairs(self.players) do
		p:SetAttribute("MatchId", self.id)
		p:SetAttribute("Yen", self.world.StartYen)
		p:SetAttribute("Placed", 0)
		p:SetAttribute("Ready", false)
		self:Teleport(p)
	end
	local token = self.token
	task.spawn(function() self:Run(token) end)
end

function Match:Teleport(player)
	local char = player.Character
	if char then
		local offset = Vector3.new((table.find(self.players, player) or 1) * 4 - 10, 0, 0)
		char:PivotTo(self.map.Spawn + offset)
	end
end

function Match:Destroy()
	self.token += 1
	self.ended = true
	matches[self.id] = nil
	usedSlots[self.slot] = nil
	self.folder:Destroy()
	self.arena:Destroy()
end

-- 玩家離開這場戰鬥（回大廳或斷線）
function Match:RemovePlayer(player, toLobby)
	local idx = table.find(self.players, player)
	if not idx then return end
	table.remove(self.players, idx)
	playerMatch[player] = nil
	for id, u in pairs(self.units) do
		if u.owner == player then self:RemoveUnit(id) end
	end
	if player.Parent then
		player:SetAttribute("MatchId", nil)
		player:SetAttribute("Yen", nil)
		player:SetAttribute("Placed", nil)
		player:SetAttribute("Ready", nil)
		if toLobby and player.Character then
			player.Character:PivotTo(lobbySpawn + Vector3.new(math.random(-6, 6), 0, math.random(-4, 4)))
		end
		TDData.Push(player)
	end
	if #self.players == 0 then self:Destroy() end
end

----------------------------------------------------------------
-- 敵人
----------------------------------------------------------------
function Match:SpawnEnemy(name, hpMult)
	local def = Config.Enemies[name]
	local hp = math.floor(def.Health * hpMult)
	local body, extras = TDBuilder.BuildEnemy(def, nil)
	body.Name = name

	local bb = Instance.new("BillboardGui")
	bb.Size = UDim2.fromOffset(def.Boss and 170 or 60, def.Boss and 32 or 8)
	bb.StudsOffset = Vector3.new(0, def.Size / 2 + 1.5, 0)
	bb.AlwaysOnTop = true
	bb.MaxDistance = def.Boss and 400 or 120
	bb.Parent = body
	local bg = Instance.new("Frame")
	bg.Size = UDim2.new(1, 0, 0, def.Boss and 12 or 8)
	bg.Position = UDim2.new(0, 0, 1, def.Boss and -12 or -8)
	bg.BackgroundColor3 = Color3.fromRGB(40, 0, 0)
	bg.BorderSizePixel = 0
	bg.Parent = bb
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 4)
	corner.Parent = bg
	local fill = Instance.new("Frame")
	fill.Size = UDim2.fromScale(1, 1)
	fill.BackgroundColor3 = def.Boss and Color3.fromRGB(255, 60, 200) or Color3.fromRGB(60, 230, 60)
	fill.BorderSizePixel = 0
	fill.Parent = bg
	corner:Clone().Parent = fill
	if def.Boss then
		local title = Instance.new("TextLabel")
		title.Size = UDim2.new(1, 0, 0, 18)
		title.BackgroundTransparency = 1
		title.Text = "BOSS・" .. def.DisplayName
		title.TextColor3 = Color3.fromRGB(255, 220, 255)
		title.TextStrokeTransparency = 0
		title.Font = Enum.Font.FredokaOne
		title.TextScaled = true
		title.Parent = bb
		self:Fx("Banner", "⚠️ BOSS 出現：" .. def.DisplayName, "Boss")
	end

	local yOff = def.Size / 2
	local start = self.wp[1] + Vector3.new(0, yOff, 0)
	body.CFrame = CFrame.lookAt(start, self.wp[2] + Vector3.new(0, yOff, 0))
	for _, x in ipairs(extras) do x.part.CFrame = body.CFrame * x.offset end
	body.Parent = self.enemiesFolder

	table.insert(self.enemies, {
		def = def, part = body, bar = fill, extras = extras,
		hp = hp, maxHp = hp, pos = start, target = 2, yOff = yOff,
		progress = 0, slowUntil = 0, slowFactor = 1, dead = false,
	})
end

function Match:DamageEnemy(e, dmg, unit)
	if e.dead then return end
	if self.modifier == "Armored" then dmg = math.max(1, math.floor(dmg * 0.7)) end
	dmg = math.min(dmg, e.hp)
	e.hp -= dmg
	if unit then
		unit.damage += dmg
		unit.model:SetAttribute("Damage", unit.damage)
	end
	if e.hp <= 0 then
		e.dead = true
		self.kills += 1
		if e.def.Reward > 0 then
			for _, p in ipairs(self.players) do addYen(p, e.def.Reward) end
			self:Fx("Text", e.pos + Vector3.new(0, e.yOff + 1, 0), "+¥" .. e.def.Reward, YEN_COLOR)
		end
		e.part:Destroy()
	else
		e.bar.Size = UDim2.fromScale(e.hp / e.maxHp, 1)
	end
end

function Match:UpdateEnemies(dt, parts, cfs)
	local now = os.clock()
	local speedMult = self.modifier == "Fast" and 1.3 or 1
	local wp = self.wp
	for i = #self.enemies, 1, -1 do
		local e = self.enemies[i]
		if e.dead then
			table.remove(self.enemies, i)
			continue
		end
		if self.modifier == "Regen" and e.hp < e.maxHp then
			e.hp = math.min(e.maxHp, e.hp + e.maxHp * 0.02 * dt)
			e.bar.Size = UDim2.fromScale(e.hp / e.maxHp, 1)
		end
		local move = e.def.Speed * speedMult * (now < e.slowUntil and e.slowFactor or 1) * dt
		e.progress += move
		while move > 0 and e.target <= #wp do
			local goal = wp[e.target] + Vector3.new(0, e.yOff, 0)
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
		if e.target > #wp then
			self.baseHealth = math.max(0, self.baseHealth - e.def.Damage)
			self:Set("BaseHealth", self.baseHealth)
			self:Fx("BaseHit", wp[#wp], e.def.Damage)
			e.dead = true
			e.part:Destroy()
			table.remove(self.enemies, i)
		else
			-- 小小的上下彈跳，看起來比較活潑
			local bob = math.abs(math.sin(e.progress * 0.9)) * 0.35
			local cf = CFrame.lookAt(e.pos + Vector3.new(0, bob, 0), wp[e.target] + Vector3.new(0, e.yOff + bob, 0))
			table.insert(parts, e.part)
			table.insert(cfs, cf)
			for _, x in ipairs(e.extras) do
				table.insert(parts, x.part)
				table.insert(cfs, cf * x.offset)
			end
		end
	end
	self:Set("EnemiesLeft", #self.enemies + self.toSpawn)
end

----------------------------------------------------------------
-- 角色
----------------------------------------------------------------
local function updateTag(u)
	local def = u.def
	local max = Config.MaxLevel(u.name)
	u.label.Text = ("%s\n%s  %s"):format(
		def.DisplayName,
		string.rep("★", u.stars),
		u.level >= max and "強化 MAX" or ("強化 " .. u.level .. "/" .. max))
end

function Match:LocalPositions()
	local list = {}
	for _, u in pairs(self.units) do table.insert(list, u.position - self.origin) end
	return list
end

function Match:Place(player, name, pos, yaw)
	if typeof(name) ~= "string" or typeof(pos) ~= "Vector3" then return end
	if self.ended then return end
	local def = Config.Units[name]
	local data = TDData.Get(player)
	if not def or not data then return end
	if not table.find(data.Equipped, name) then
		return TDData.Notify(player, "這個角色不在你的隊伍裡", "Error")
	end
	local count, total = 0, 0
	for _, u in pairs(self.units) do
		if u.owner == player then
			total += 1
			if u.name == name then count += 1 end
		end
	end
	if count >= def.Limit then
		return TDData.Notify(player, ("%s 最多只能放 %d 個"):format(def.DisplayName, def.Limit), "Error")
	end
	if total >= Config.MaxPlacedUnits then
		return TDData.Notify(player, "場上角色已達上限", "Error")
	end
	local localPos = Vector3.new(pos.X - self.origin.X, 0, pos.Z - self.origin.Z)
	local ok, reason = Config.CheckPlacement(self.world.Id, localPos, self:LocalPositions())
	if not ok then return TDData.Notify(player, reason, "Error") end
	if yen(player) < def.Cost then
		return TDData.Notify(player, "金錢不足！", "Error")
	end
	addYen(player, -def.Cost)

	yaw = (typeof(yaw) == "number" and yaw == yaw) and yaw or 0
	local world = self.origin + localPos
	local prog = TDData.GetProgress(player, name)
	local model = TDModels.BuildUnit(name, CFrame.new(world) * CFrame.Angles(0, yaw, 0), { Detail = Config.BattleDetail })
	local rar = Config.Rarities[def.Rarity]
	local bb = Instance.new("BillboardGui")
	bb.Name = "Tag"
	bb.Size = UDim2.fromOffset(150, 36)
	bb.StudsOffset = Vector3.new(0, 2.8, 0)
	bb.MaxDistance = 90
	bb.Parent = model:FindFirstChild("Head")
	local label = Instance.new("TextLabel")
	label.Name = "Label"
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.TextColor3 = rar.Color
	label.TextStrokeTransparency = 0
	label.Font = Enum.Font.FredokaOne
	label.TextScaled = true
	label.Parent = bb

	self.nextUnitId += 1
	local id = self.nextUnitId
	model:SetAttribute("UnitId", id)
	model:SetAttribute("UnitName", name)
	model:SetAttribute("Owner", player.UserId)
	model:SetAttribute("Level", 1)
	model:SetAttribute("Spent", def.Cost)
	model:SetAttribute("UnitLevel", prog.Level)
	model:SetAttribute("Stars", prog.Stars)
	model:SetAttribute("Target", "First")
	model:SetAttribute("Damage", 0)
	model.Parent = self.unitsFolder

	local u = {
		id = id, name = name, def = def, owner = player, model = model, label = label,
		position = world, level = 1, spent = def.Cost, prog = prog, stars = prog.Stars,
		stats = Config.GetStats(name, 1, prog), lastAttack = 0, target = "First", damage = 0,
	}
	self.units[id] = u
	updateTag(u)
	player:SetAttribute("Placed", total + 1)
	self:Fx("Burst", world + Vector3.new(0, 1, 0), 3, rar.Color)
end

function Match:Upgrade(player, id)
	local u = self.units[id]
	if not u or u.owner ~= player then return end
	local cost = Config.GetUpgradeCost(u.name, u.level)
	if not cost then return TDData.Notify(player, "已經是最高強化", "Error") end
	if yen(player) < cost then return TDData.Notify(player, "金錢不足！", "Error") end
	addYen(player, -cost)
	u.level += 1
	u.spent += cost
	u.stats = Config.GetStats(u.name, u.level, u.prog)
	u.model:SetAttribute("Level", u.level)
	u.model:SetAttribute("Spent", u.spent)
	updateTag(u)
	self:Fx("Burst", u.position + Vector3.new(0, 2.5, 0), 3, Config.Rarities[u.def.Rarity].Color)
end

function Match:RemoveUnit(id)
	local u = self.units[id]
	if not u then return end
	u.model:Destroy()
	self.units[id] = nil
	if u.owner.Parent then
		local n = 0
		for _, o in pairs(self.units) do
			if o.owner == u.owner then n += 1 end
		end
		u.owner:SetAttribute("Placed", n)
	end
end

function Match:Sell(player, id)
	local u = self.units[id]
	if not u or u.owner ~= player then return end
	local refund = math.floor(u.spent * Config.SellRatio)
	addYen(player, refund)
	self:Fx("Text", u.position + Vector3.new(0, 5, 0), "+¥" .. refund, YEN_COLOR)
	self:RemoveUnit(id)
end

function Match:CycleTarget(player, id)
	local u = self.units[id]
	if not u or u.owner ~= player then return end
	local modes = Config.TargetModes
	local i = table.find(modes, u.target) or 1
	u.target = modes[i % #modes + 1]
	u.model:SetAttribute("Target", u.target)
end

----------------------------------------------------------------
-- 攻擊
----------------------------------------------------------------
function Match:FindTarget(u)
	local pos, range, mode = u.position, u.stats.Range, u.target
	local best, bestScore
	for _, e in ipairs(self.enemies) do
		if not e.dead then
			local d = Vector3.new(e.pos.X - pos.X, 0, e.pos.Z - pos.Z).Magnitude
			if d <= range then
				local score
				if mode == "Last" then score = -e.progress
				elseif mode == "Strongest" then score = e.hp
				elseif mode == "Weakest" then score = -e.hp
				elseif mode == "Closest" then score = -d
				else score = e.progress end
				if not bestScore or score > bestScore then
					best, bestScore = e, score
				end
			end
		end
	end
	return best
end

function Match:Attack(u, target)
	local s, def = u.stats, u.def
	local hitPos = target.pos
	self:Fx("Attack", u.model, def.Effect, hitPos, def.EffectColor, s.Splash or 3)
	if def.Attack == "Splash" then
		local hits = {}
		for _, e in ipairs(self.enemies) do
			if not e.dead and (e.pos - hitPos).Magnitude <= s.Splash then table.insert(hits, e) end
		end
		for _, e in ipairs(hits) do self:DamageEnemy(e, s.Damage, u) end
	else
		if s.Slow then
			target.slowUntil = os.clock() + s.SlowTime
			target.slowFactor = s.Slow
		end
		self:DamageEnemy(target, s.Damage, u)
	end
end

function Match:UpdateUnits()
	if self.ended then return end
	local now = os.clock()
	for _, u in pairs(self.units) do
		if u.def.Attack ~= "Farm" and now - u.lastAttack >= u.stats.Cooldown then
			local target = self:FindTarget(u)
			if target then
				u.lastAttack = now
				self:Attack(u, target)
			end
		end
	end
end

----------------------------------------------------------------
-- 波次流程
----------------------------------------------------------------
function Match:Wait(seconds, token, skipWhen)
	local t = 0
	while t < seconds do
		if self.token ~= token then return false end
		if skipWhen and skipWhen() then break end
		t += task.wait(0.25)
	end
	return self.token == token
end

function Match:AllPlayers(attr)
	if #self.players == 0 then return false end
	for _, p in ipairs(self.players) do
		if not p:GetAttribute(attr) then return false end
	end
	return true
end

function Match:WaveRewards(w)
	local base = Config.WaveBaseYen + Config.WaveYenPerWave * w
	for _, p in ipairs(self.players) do addYen(p, base) end
	local onField = {}
	for _, u in pairs(self.units) do
		if u.def.Attack == "Farm" and u.owner.Parent then
			addYen(u.owner, u.stats.Income)
			self:Fx("Text", u.position + Vector3.new(0, 6, 0), "+¥" .. u.stats.Income, YEN_COLOR)
		end
		onField[u.owner] = onField[u.owner] or {}
		onField[u.owner][u.name] = true
	end
	for owner, names in pairs(onField) do
		for name in pairs(names) do TDData.AddUnitXP(owner, name, Config.XPPerWave) end
	end
	self:Event("WaveDone", { Wave = w, Yen = base })
end

function Match:Run(token)
	local total = Config.TotalWaves(self.act)
	-- 準備時間（全部人按「開始」就提早開始）
	self:Set("State", "Prep")
	for t = Config.PrepTime, 1, -1 do
		self:Set("Countdown", t)
		if not self:Wait(1, token, function() return self:AllPlayers("Ready") end) then return end
		if self:AllPlayers("Ready") then break end
	end
	self:Set("Countdown", 0)

	local won = true
	for w = 1, total do
		if self.token ~= token then return end
		self.wave = w
		self:Set("Wave", w)
		self:Set("State", "Wave")
		self:Fx("Banner", ("第 %d 波"):format(w), w == total and "Boss" or "Wave")
		local groups, hpMult = Config.GetWave(self.world.Id, self.act, self.difficulty, w, self.modifier)
		self.toSpawn = 0
		for _, g in ipairs(groups) do self.toSpawn += g[2] end
		for _, g in ipairs(groups) do
			for _ = 1, g[2] do
				if self.token ~= token then return end
				if not self:Alive() then break end
				self.toSpawn -= 1
				self:SpawnEnemy(g[1], hpMult)
				if not self:Wait(g[3], token) then return end
			end
		end
		self.toSpawn = 0
		while #self.enemies > 0 and self:Alive() do
			if not self:Wait(0.25, token) then return end
		end
		if not self:Alive() then
			won = false
			break
		end
		self:WaveRewards(w)
		if w < total then
			self:Set("State", "Between")
			local auto = self:AllPlayers("AutoSkip")
			if not self:Wait(auto and 2 or Config.TimeBetweenWaves, token, function() return self:AllPlayers("AutoSkip") end) then return end
		end
	end
	if self.token ~= token then return end
	self:Finish(won)
end

function Match:Finish(won)
	self.ended = true
	self:Set("State", "Ended")
	self:Set("Result", won and "Win" or "Lose")
	for _, e in ipairs(self.enemies) do e.part:Destroy() end
	self.enemies = {}
	self:Fx("Banner", won and "🎉 勝利！" or "💀 基地失守", won and "Victory" or "Defeat")

	local wavesCleared = won and self.wave or math.max(0, self.wave - 1)
	for _, p in ipairs(self.players) do
		local data = TDData.Get(p)
		if data then
			local first = won and TDData.MarkCleared(p, self.world.Id, self.act, self.difficulty) or false
			local r = Config.GetRewards(self.act, self.difficulty, won, wavesCleared, first)
			local challengeBonus = false
			if won and self.challenge and data.DailyClaimed ~= dayNumber() then
				data.DailyClaimed = dayNumber()
				r.Gems += Config.ChallengeReward.Gems
				r.Cubes += Config.ChallengeReward.Cubes
				challengeBonus = true
			end
			TDData.AddGems(p, r.Gems)
			TDData.AddCubes(p, r.Cubes)
			local ups = TDData.AddPlayerXP(p, r.XP)
			local unitXP = won and Config.WinUnitXP or 5 * wavesCleared
			local unitResults = {}
			for _, name in ipairs(data.Equipped) do
				local up = TDData.AddUnitXP(p, name, unitXP)
				table.insert(unitResults, { Name = name, XP = unitXP, LevelUp = up, Level = data.UnitLevel[name] })
			end
			local dmg = {}
			for _, u in pairs(self.units) do
				if u.owner == p then dmg[u.name] = (dmg[u.name] or 0) + u.damage end
			end
			if won then data.Stats.Wins += 1 end
			data.Stats.Kills += self.kills
			TDData.Push(p)
			task.spawn(TDData.Save, p)
			remotes.MatchEvent:FireClient(p, "Result", {
				Won = won, Gems = r.Gems, XP = r.XP, Cubes = r.Cubes, FirstClear = first, Challenge = challengeBonus,
				LevelUps = ups, Waves = wavesCleared, TotalWaves = Config.TotalWaves(self.act), Kills = self.kills,
				Units = unitResults, Damage = dmg, MapName = self.world.Name, Act = self.act, Difficulty = self.difficulty,
			})
		end
	end
	-- 30 秒後還沒選擇的人自動回大廳
	local token = self.token
	task.delay(30, function()
		if self.token == token and matches[self.id] then
			for _, p in ipairs(table.clone(self.players)) do self:RemovePlayer(p, true) end
		end
	end)
end

function Match:VoteReplay(player)
	if not self.ended then return end
	self.replayVotes[player] = true
	for _, p in ipairs(self.players) do
		if not self.replayVotes[p] then
			TDData.Notify(player, "等待其他隊友選擇再玩一次…", "Info")
			return
		end
	end
	self:Begin()
end

----------------------------------------------------------------
-- 對外
----------------------------------------------------------------
function TDMatch.ForPlayer(player)
	return playerMatch[player]
end

function TDMatch.Init(r, spawnCF)
	remotes = r
	lobbySpawn = spawnCF or lobbySpawn

	remotes.UnitAction.OnServerEvent:Connect(function(player, action, a, b, c)
		local m = playerMatch[player]
		if not m then return end
		if action == "Place" then
			m:Place(player, a, b, c)
		elseif action == "Upgrade" then
			m:Upgrade(player, a)
		elseif action == "Sell" then
			m:Sell(player, a)
		elseif action == "Target" then
			m:CycleTarget(player, a)
		elseif action == "AutoSkip" then
			player:SetAttribute("AutoSkip", a == true)
		elseif action == "Ready" then
			player:SetAttribute("Ready", true)
		elseif action == "Leave" then
			m:RemovePlayer(player, true)
		elseif action == "Replay" then
			m:VoteReplay(player)
		end
	end)

	Players.PlayerRemoving:Connect(function(player)
		local m = playerMatch[player]
		if m then m:RemovePlayer(player, false) end
	end)

	-- 戰鬥中重生 → 回到自己的戰場
	local function hookCharacter(player)
		player.CharacterAdded:Connect(function()
			local m = playerMatch[player]
			if m then
				task.wait(0.1)
				m:Teleport(player)
			end
		end)
	end
	Players.PlayerAdded:Connect(hookCharacter)
	for _, p in ipairs(Players:GetPlayers()) do hookCharacter(p) end

	local parts, cfs = {}, {}
	RunService.Heartbeat:Connect(function(dt)
		table.clear(parts)
		table.clear(cfs)
		for _, m in pairs(matches) do
			m:UpdateEnemies(dt, parts, cfs)
			m:UpdateUnits()
		end
		if #parts > 0 then
			workspace:BulkMoveTo(parts, cfs, Enum.BulkMoveMode.FireCFrameChanged)
		end
	end)
end

return TDMatch
