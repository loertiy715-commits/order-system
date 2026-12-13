-- TDConfig (ModuleScript)  放在 ReplicatedStorage
-- 所有遊戲數值都在這裡，想調平衡只要改這個檔案

local TDConfig = {}

TDConfig.GameTitle = "櫻花守衛戰"           -- 遊戲名稱（開場動畫會顯示）
TDConfig.GameSubtitle = "Sakura Guardians"

----------------------------------------------------------------
-- 基本設定
----------------------------------------------------------------
TDConfig.StartingGems = 500        -- 新玩家初始寶石
-- 第一次進遊戲可以三選一的初始角色
TDConfig.StarterChoices = { "WoodBlade", "Archer", "Brawler" }
TDConfig.StarterInfo = {
	WoodBlade = "⚔️ 近戰劍士：攻速穩定，單體傷害高",
	Archer = "🏹 遠程射手：射程最遠，適合放在後排",
	Brawler = "👊 範圍格鬥：一拳打一群，擅長清小怪",
}
TDConfig.MaxEquipped = 4           -- 隊伍最多幾個角色
TDConfig.SummonCost1 = 50
TDConfig.SummonCost10 = 450

TDConfig.StartYen = 600            -- 每場開始的金錢
TDConfig.BaseMaxHealth = 100
TDConfig.IntermissionTime = 20
TDConfig.TimeBetweenWaves = 5
TDConfig.TotalWaves = 15
TDConfig.GemsPerWave = 10          -- 每清一波給的寶石
TDConfig.WinGems = 150             -- 通關額外寶石
TDConfig.SellRatio = 0.5

-- 角色永久等級（經驗值，會存檔）
TDConfig.MaxUnitLevel = 50
TDConfig.XPPerWave = 20        -- 每清一波，場上的角色各得多少 XP
TDConfig.WinXP = 150           -- 通關時，隊伍裡的角色各得多少 XP
TDConfig.BonusPerLevel = 0.02  -- 每升一級，傷害 / 收入 +2%

-- 星級（用重複角色升星，會存檔）
TDConfig.MaxStars = 5
TDConfig.StarDamageBonus = 0.15 -- 每多 1 星，傷害 / 收入 +15%
TDConfig.StarRangeBonus = 0.03  -- 每多 1 星，射程 +3%

TDConfig.MapSize = 200
TDConfig.PathWidth = 8
TDConfig.MinUnitSpacing = 4

-- 敵人行走路線（X, Z）
TDConfig.Waypoints = {
	Vector3.new(-85, 0, -60),
	Vector3.new(-25, 0, -60),
	Vector3.new(-25, 0, 0),
	Vector3.new(-70, 0, 0),
	Vector3.new(-70, 0, 60),
	Vector3.new(40, 0, 60),
	Vector3.new(40, 0, -30),
	Vector3.new(85, 0, -30),
}

----------------------------------------------------------------
-- 稀有度
----------------------------------------------------------------
-- 由低到高；Chance 加起來要等於 100
TDConfig.RarityOrder = { "Common", "Rare", "Legendary", "Mythic", "Secret" }
TDConfig.Rarities = {
	Common    = { DisplayName = "普通", Chance = 50,  Color = Color3.fromRGB(170, 170, 180) },
	Rare      = { DisplayName = "稀有", Chance = 38,  Color = Color3.fromRGB(80, 160, 255) },
	Legendary = { DisplayName = "傳奇", Chance = 10,  Color = Color3.fromRGB(255, 200, 40) },
	Mythic    = { DisplayName = "神話", Chance = 1.8, Color = Color3.fromRGB(255, 60, 110) },
	Secret    = { DisplayName = "神秘", Chance = 0.2, Color = Color3.fromRGB(20, 255, 200) },
}

-- 高稀有度（抽到會全服公告、模型有光效）
TDConfig.HighRarity = { Legendary = true, Mythic = true, Secret = true }

----------------------------------------------------------------
-- 角色（全部原創）
-- Attack: "Single" 單體 / "Splash" 範圍 / "Farm" 每波產錢
-- Effect: "Slash" 斬擊 / "Beam" 射擊 / "Burst" 爆炸 / "Lightning" 落雷
-- Upgrades: 每次升級的價格（長度 = 可升級次數）
----------------------------------------------------------------
TDConfig.Units = {
	BambooSpear = {
		DisplayName = "竹槍兵・阿竹", Rarity = "Common",
		Attack = "Single", Effect = "Slash", EffectColor = Color3.fromRGB(200, 255, 170),
		Cost = 220, Limit = 5, Damage = 5, Range = 11, Cooldown = 1.1,
		Upgrades = { 150, 250, 400 },
		Weapon = "Spear",
		Colors = { Hair = Color3.fromRGB(110, 70, 40), Outfit = Color3.fromRGB(120, 150, 90) },
	},
	PaperTalisman = {
		DisplayName = "符紙學徒・小符", Rarity = "Common",
		Attack = "Single", Effect = "Beam", EffectColor = Color3.fromRGB(255, 120, 200),
		Cost = 250, Limit = 5, Damage = 3, Range = 15, Cooldown = 0.9,
		Upgrades = { 150, 250, 400 },
		Weapon = "Staff",
		Colors = { Hair = Color3.fromRGB(240, 150, 190), Outfit = Color3.fromRGB(250, 250, 240) },
	},
	WoodBlade = {
		DisplayName = "木刀少年・小翔", Rarity = "Rare",
		Attack = "Single", Effect = "Slash", EffectColor = Color3.fromRGB(255, 255, 255),
		Cost = 300, Limit = 4, Damage = 8, Range = 12, Cooldown = 1.0,
		Upgrades = { 200, 350, 600 },
		Weapon = "Sword",
		Colors = { Hair = Color3.fromRGB(40, 40, 50), Outfit = Color3.fromRGB(60, 90, 160) },
	},
	Archer = {
		DisplayName = "弓道少女・小葵", Rarity = "Rare",
		Attack = "Single", Effect = "Beam", EffectColor = Color3.fromRGB(180, 255, 140),
		Cost = 350, Limit = 4, Damage = 6, Range = 22, Cooldown = 0.8,
		Upgrades = { 250, 400, 650 },
		Weapon = "Bow",
		Colors = { Hair = Color3.fromRGB(90, 200, 120), Outfit = Color3.fromRGB(240, 240, 240) },
	},
	Brawler = {
		DisplayName = "鐵拳番長・剛", Rarity = "Rare",
		Attack = "Splash", Splash = 5, Effect = "Burst", EffectColor = Color3.fromRGB(255, 170, 80),
		Cost = 400, Limit = 3, Damage = 7, Range = 10, Cooldown = 1.3,
		Upgrades = { 250, 450, 700 },
		Weapon = "Fists",
		Colors = { Hair = Color3.fromRGB(230, 120, 40), Outfit = Color3.fromRGB(30, 30, 30) },
	},
	FireMage = {
		DisplayName = "炎之術士・焰", Rarity = "Legendary",
		Attack = "Splash", Splash = 7, Effect = "Burst", EffectColor = Color3.fromRGB(255, 90, 30),
		Cost = 650, Limit = 3, Damage = 16, Range = 16, Cooldown = 2.0,
		Upgrades = { 450, 750, 1200 },
		Weapon = "Staff",
		Colors = { Hair = Color3.fromRGB(220, 40, 40), Outfit = Color3.fromRGB(120, 20, 20) },
	},
	IceMiko = {
		DisplayName = "冰結巫女・雪乃", Rarity = "Rare",
		Attack = "Single", Effect = "Beam", EffectColor = Color3.fromRGB(140, 220, 255),
		Slow = 0.5, SlowTime = 2,
		Cost = 500, Limit = 3, Damage = 6, Range = 17, Cooldown = 1.0,
		Upgrades = { 400, 650, 1000 },
		Weapon = "Staff",
		Colors = { Hair = Color3.fromRGB(230, 245, 255), Outfit = Color3.fromRGB(200, 40, 60) },
	},
	Merchant = {
		DisplayName = "招財商人・金太", Rarity = "Rare",
		Attack = "Farm", Income = 150,
		Cost = 500, Limit = 3, Damage = 0, Range = 0, Cooldown = 1,
		Upgrades = { 600, 1000, 1600 },
		Weapon = "None",
		Colors = { Hair = Color3.fromRGB(250, 210, 60), Outfit = Color3.fromRGB(40, 140, 70) },
	},
	ThunderSamurai = {
		DisplayName = "雷霆武士・迅", Rarity = "Legendary",
		Attack = "Splash", Splash = 8, Effect = "Lightning", EffectColor = Color3.fromRGB(255, 240, 90),
		Cost = 1200, Limit = 3, Damage = 40, Range = 18, Cooldown = 2.4,
		Upgrades = { 900, 1500, 2400, 3500 },
		Weapon = "Sword",
		Colors = { Hair = Color3.fromRGB(255, 230, 80), Outfit = Color3.fromRGB(50, 40, 90) },
	},
	ShadowSniper = {
		DisplayName = "暗影狙擊手・夜", Rarity = "Legendary",
		Attack = "Single", Effect = "Beam", EffectColor = Color3.fromRGB(170, 60, 255),
		Cost = 1000, Limit = 3, Damage = 85, Range = 45, Cooldown = 3.0,
		Upgrades = { 800, 1400, 2200, 3200 },
		Weapon = "Bow",
		Colors = { Hair = Color3.fromRGB(30, 30, 40), Outfit = Color3.fromRGB(70, 20, 110) },
	},
	SkyDragon = {
		DisplayName = "天空龍姬・蒼", Rarity = "Mythic",
		Attack = "Splash", Splash = 11, Effect = "Lightning", EffectColor = Color3.fromRGB(80, 220, 255),
		Cost = 3000, Limit = 1, Damage = 130, Range = 26, Cooldown = 2.8,
		Upgrades = { 2000, 3500, 5000, 7000, 9000 },
		Weapon = "Staff",
		Colors = { Hair = Color3.fromRGB(60, 140, 255), Outfit = Color3.fromRGB(240, 240, 255) },
	},
	VoidEmpress = {
		DisplayName = "虛空女帝・零", Rarity = "Secret",
		Attack = "Splash", Splash = 12, Effect = "Lightning", EffectColor = Color3.fromRGB(20, 255, 200),
		Cost = 4500, Limit = 1, Damage = 220, Range = 30, Cooldown = 2.5,
		Upgrades = { 3000, 5000, 7000, 9000, 12000 },
		Weapon = "Staff",
		Colors = { Hair = Color3.fromRGB(15, 15, 25), Outfit = Color3.fromRGB(40, 0, 60) },
	},
}

----------------------------------------------------------------
-- 角色外觀（TDModels 會依這裡生成模型）
-- Hair: Short / Spiky / Long / Twintail / Ponytail / Bun
-- Accessories: Headband / WitchHat / Horns / Crown / Halo / Mask / FoxEars / MerchantHat / Cape / Scarf
-- Bottom: Pants / Skirt
----------------------------------------------------------------
TDConfig.Looks = {
	BambooSpear    = { Hair = "Short",    Accessories = { "Headband" },            Bottom = "Pants", Eye = Color3.fromRGB(120, 80, 40),  Accent = Color3.fromRGB(90, 160, 70) },
	PaperTalisman  = { Hair = "Bun",      Accessories = {},                        Bottom = "Skirt", Eye = Color3.fromRGB(230, 90, 160), Accent = Color3.fromRGB(230, 60, 90), Blush = true },
	WoodBlade      = { Hair = "Spiky",    Accessories = { "Headband" },            Bottom = "Pants", Eye = Color3.fromRGB(60, 120, 230), Accent = Color3.fromRGB(220, 50, 50) },
	Archer         = { Hair = "Ponytail", Accessories = {},                        Bottom = "Skirt", Eye = Color3.fromRGB(60, 170, 90),  Accent = Color3.fromRGB(60, 60, 80), Blush = true },
	Brawler        = { Hair = "Spiky",    Accessories = { "Scarf" },               Bottom = "Pants", Eye = Color3.fromRGB(230, 120, 30), Accent = Color3.fromRGB(240, 240, 240) },
	IceMiko        = { Hair = "Long",     Accessories = { "FoxEars" },             Bottom = "Skirt", Eye = Color3.fromRGB(90, 190, 255), Accent = Color3.fromRGB(255, 255, 255), Blush = true, Top = Color3.fromRGB(250, 250, 250) },
	Merchant       = { Hair = "Short",    Accessories = { "MerchantHat" },         Bottom = "Pants", Eye = Color3.fromRGB(220, 170, 30), Accent = Color3.fromRGB(150, 100, 40) },
	FireMage       = { Hair = "Long",     Accessories = { "WitchHat", "Cape" },    Bottom = "Skirt", Eye = Color3.fromRGB(255, 80, 40),  Accent = Color3.fromRGB(150, 25, 25), Blush = true },
	ThunderSamurai = { Hair = "Bun",      Accessories = { "Headband", "Cape" },    Bottom = "Pants", Eye = Color3.fromRGB(255, 220, 60), Accent = Color3.fromRGB(255, 220, 60) },
	ShadowSniper   = { Hair = "Short",    Accessories = { "Mask", "Scarf" },       Bottom = "Pants", Eye = Color3.fromRGB(170, 70, 255), Accent = Color3.fromRGB(90, 30, 140) },
	SkyDragon      = { Hair = "Long",     Accessories = { "Horns", "Halo", "Cape" }, Bottom = "Skirt", Eye = Color3.fromRGB(60, 200, 255), Accent = Color3.fromRGB(80, 220, 255), Blush = true },
	VoidEmpress    = { Hair = "Twintail", Accessories = { "Crown", "Cape" },       Bottom = "Skirt", Eye = Color3.fromRGB(255, 40, 200), Accent = Color3.fromRGB(20, 255, 200) },
}
for name, look in pairs(TDConfig.Looks) do
	if TDConfig.Units[name] then TDConfig.Units[name].Look = look end
end

-- 依稀有度分組（抽卡用）
TDConfig.UnitsByRarity = {}
for name, def in pairs(TDConfig.Units) do
	TDConfig.UnitsByRarity[def.Rarity] = TDConfig.UnitsByRarity[def.Rarity] or {}
	table.insert(TDConfig.UnitsByRarity[def.Rarity], name)
end
for _, list in pairs(TDConfig.UnitsByRarity) do
	table.sort(list)
end

----------------------------------------------------------------
-- 敵人
----------------------------------------------------------------
TDConfig.Enemies = {
	Slime   = { DisplayName = "史萊姆",   Health = 15,   Speed = 7,   Reward = 15,   Damage = 3,   Size = 2.5, Color = Color3.fromRGB(90, 220, 90) },
	Runner  = { DisplayName = "疾風鼠",   Health = 10,   Speed = 13,  Reward = 15,   Damage = 3,   Size = 2,   Color = Color3.fromRGB(240, 230, 90) },
	Brute   = { DisplayName = "巨岩怪",   Health = 90,   Speed = 4.5, Reward = 50,   Damage = 10,  Size = 4,   Color = Color3.fromRGB(130, 110, 100) },
	Armored = { DisplayName = "鐵甲兵",   Health = 220,  Speed = 5,   Reward = 90,   Damage = 15,  Size = 3.5, Color = Color3.fromRGB(150, 160, 180) },
	MiniBoss = { DisplayName = "妖狐將軍", Health = 900,  Speed = 4,   Reward = 400,  Damage = 40,  Size = 6,   Color = Color3.fromRGB(255, 140, 60),  Boss = true },
	Boss     = { DisplayName = "黑焰魔王", Health = 2500, Speed = 3.5, Reward = 1000, Damage = 70,  Size = 7.5, Color = Color3.fromRGB(60, 20, 70),   Boss = true },
	FinalBoss = { DisplayName = "虛空巨神", Health = 6000, Speed = 3,  Reward = 0,    Damage = 100, Size = 9,   Color = Color3.fromRGB(20, 20, 30),   Boss = true },
}

-- 每一波的敵人組成：回傳 { {敵人, 數量, 間隔秒}, ... }, 血量倍率
function TDConfig.GetWave(w)
	local groups = {}
	table.insert(groups, { "Slime", 4 + w, math.max(0.4, 1.2 - w * 0.05) })
	if w >= 3 then table.insert(groups, { "Runner", 2 + w, 0.5 }) end
	if w >= 5 then table.insert(groups, { "Brute", math.floor(w / 2), 1.5 }) end
	if w >= 9 then table.insert(groups, { "Armored", math.floor(w / 3), 1.6 }) end
	if w == 5 then table.insert(groups, { "MiniBoss", 1, 1 }) end
	if w == 10 then table.insert(groups, { "Boss", 1, 1 }) end
	if w == 15 then table.insert(groups, { "FinalBoss", 1, 1 }) end
	local hpMult = 1 + (w - 1) * 0.15
	return groups, hpMult
end

----------------------------------------------------------------
-- 城鎮裝飾（房屋 / 櫻花樹 / 石燈籠），伺服器依這個清單蓋出來
-- Rot：房屋正面朝向（0 = 朝 -Z）
----------------------------------------------------------------
TDConfig.Decor = {
	-- 北側商店街（面向南）
	{ Type = "House", X = -75, Z = -87, Rot = 180, Palette = 1 },
	{ Type = "House", X = -50, Z = -87, Rot = 180, Palette = 2 },
	{ Type = "House", X = -25, Z = -87, Rot = 180, Palette = 3 },
	{ Type = "House", X = 0,   Z = -87, Rot = 180, Palette = 1 },
	{ Type = "House", X = 25,  Z = -87, Rot = 180, Palette = 2 },
	{ Type = "House", X = 50,  Z = -87, Rot = 180, Palette = 3 },
	{ Type = "House", X = 75,  Z = -87, Rot = 180, Palette = 1 },
	-- 東側（面向西）
	{ Type = "House", X = 84, Z = 5,  Rot = 90, Palette = 2 },
	{ Type = "House", X = 84, Z = 30, Rot = 90, Palette = 3 },
	{ Type = "House", X = 84, Z = 55, Rot = 90, Palette = 1 },
	{ Type = "House", X = 84, Z = 80, Rot = 90, Palette = 2 },
	-- 南側（面向北）
	{ Type = "House", X = -80, Z = 88, Rot = 0, Palette = 3 },
	{ Type = "House", X = -55, Z = 88, Rot = 0, Palette = 1 },
	{ Type = "House", X = -30, Z = 88, Rot = 0, Palette = 2 },
	{ Type = "House", X = 30,  Z = 88, Rot = 0, Palette = 3 },
	{ Type = "House", X = 55,  Z = 88, Rot = 0, Palette = 1 },
	-- 櫻花樹
	{ Type = "Sakura", X = -89, Z = 25 },
	{ Type = "Sakura", X = -89, Z = 50 },
	{ Type = "Sakura", X = -90, Z = 72 },
	{ Type = "Sakura", X = -48, Z = 30 },
	{ Type = "Sakura", X = 12,  Z = -45 },
	{ Type = "Sakura", X = 25,  Z = 40 },
	{ Type = "Sakura", X = 62,  Z = 20 },
	{ Type = "Sakura", X = 65,  Z = -55 },
}

-- 每個路線轉角外側自動放一座石燈籠
do
	local wp = TDConfig.Waypoints
	for i = 2, #wp - 1 do
		for _, d in ipairs({ Vector3.new(7, 0, 7), Vector3.new(-7, 0, 7), Vector3.new(7, 0, -7), Vector3.new(-7, 0, -7) }) do
			local p = wp[i] + d
			local clear = true
			for j = 1, #wp - 1 do
				local a, b = wp[j], wp[j + 1]
				local ab = b - a
				local t = math.clamp((p - a):Dot(ab) / ab:Dot(ab), 0, 1)
				if (p - (a + ab * t)).Magnitude < TDConfig.PathWidth / 2 + 2 then
					clear = false
					break
				end
			end
			if clear then
				table.insert(TDConfig.Decor, { Type = "Lantern", X = p.X, Z = p.Z })
				break
			end
		end
	end
end

-- 裝飾佔用的範圍（不能放角色）
local BLOCK_RADIUS = { House = 9.5, Sakura = 3, Lantern = 1.6 }
TDConfig.DecorBlockers = {}
for _, d in ipairs(TDConfig.Decor) do
	table.insert(TDConfig.DecorBlockers, { X = d.X, Z = d.Z, R = BLOCK_RADIUS[d.Type] or 2 })
end

----------------------------------------------------------------
-- 共用函式
----------------------------------------------------------------
function TDConfig.MaxLevel(name)
	return #TDConfig.Units[name].Upgrades + 1
end

-- 升到下一級需要的經驗值
function TDConfig.XPToNext(unitLevel)
	return 100 + 40 * (unitLevel - 1)
end

-- 永久等級帶來的倍率（Lv.1 = 1.0）
function TDConfig.LevelMultiplier(unitLevel)
	return 1 + TDConfig.BonusPerLevel * ((unitLevel or 1) - 1)
end

-- 星級倍率（1★ = 1.0）
function TDConfig.StarMultiplier(stars)
	return 1 + TDConfig.StarDamageBonus * ((stars or 1) - 1)
end

-- 從 stars 升到 stars+1 需要幾個重複角色
function TDConfig.StarCost(stars)
	return stars
end

-- 顯示用：★★★☆☆
function TDConfig.StarText(stars)
	stars = stars or 1
	return string.rep("★", stars) .. string.rep("☆", TDConfig.MaxStars - stars)
end

-- level = 單場強化等級；unitLevel = 永久等級（經驗值）；stars = 星級
function TDConfig.GetStats(name, level, unitLevel, stars)
	local d = TDConfig.Units[name]
	local m = level - 1
	local mult = TDConfig.LevelMultiplier(unitLevel) * TDConfig.StarMultiplier(stars)
	local starRange = 1 + TDConfig.StarRangeBonus * ((stars or 1) - 1)
	return {
		Damage = math.floor(d.Damage * (1.4 ^ m) * mult + 0.5),
		Range = d.Range * (1 + 0.08 * m) * starRange,
		Cooldown = d.Cooldown * (0.92 ^ m),
		Splash = d.Splash,
		Slow = d.Slow,
		SlowTime = d.SlowTime and (d.SlowTime + 0.4 * m),
		Income = d.Income and math.floor(d.Income * (1.5 ^ m) * mult),
	}
end

function TDConfig.GetUpgradeCost(name, level)
	return TDConfig.Units[name].Upgrades[level] -- nil = 已滿級
end

-- 點到路線的水平距離
function TDConfig.DistanceToPath(pos)
	local p = Vector3.new(pos.X, 0, pos.Z)
	local best = math.huge
	local wp = TDConfig.Waypoints
	for i = 1, #wp - 1 do
		local a, b = wp[i], wp[i + 1]
		local ab = b - a
		local t = math.clamp((p - a):Dot(ab) / ab:Dot(ab), 0, 1)
		best = math.min(best, (p - (a + ab * t)).Magnitude)
	end
	return best
end

-- 檢查能否放置；otherPositions = 其他角色的位置清單
function TDConfig.CheckPlacement(pos, otherPositions)
	local half = TDConfig.MapSize / 2 - 3
	if math.abs(pos.X) > half or math.abs(pos.Z) > half then
		return false, "超出地圖範圍"
	end
	if TDConfig.DistanceToPath(pos) < TDConfig.PathWidth / 2 + 2 then
		return false, "不能放在道路上"
	end
	for _, b in ipairs(TDConfig.DecorBlockers) do
		if Vector3.new(b.X - pos.X, 0, b.Z - pos.Z).Magnitude < b.R + 1.5 then
			return false, "這裡有建築物"
		end
	end
	for _, other in ipairs(otherPositions) do
		local d = Vector3.new(other.X - pos.X, 0, other.Z - pos.Z).Magnitude
		if d < TDConfig.MinUnitSpacing then
			return false, "離其他角色太近"
		end
	end
	return true
end

return TDConfig
