-- TDConfig (ModuleScript)  ReplicatedStorage
-- 遊戲所有數值與資料。想調平衡、加角色、加世界，都改這個檔案。

local TDConfig = {}

TDConfig.GameTitle = "櫻花守衛戰"
TDConfig.GameSubtitle = "Sakura Guardians"

-- 戰場上的角色要不要畫布料花紋。覺得卡的話改成 false（每隻角色少約 30% 零件）
TDConfig.BattleDetail = true
TDConfig.Announcement = "🌸 歡迎來到櫻花守衛戰！限定卡池「九尾妖狐・紅葉」機率提升中！"

----------------------------------------------------------------
-- 玩家
----------------------------------------------------------------
TDConfig.StartingGems = 600
TDConfig.StartingCubes = 3
TDConfig.MaxEquipped = 6
TDConfig.StarterChoices = { "WoodBlade", "Archer", "Brawler" }
TDConfig.StarterInfo = {
	WoodBlade = "⚔️ 近戰劍士：攻速穩定，單體傷害高",
	Archer = "🏹 遠程射手：射程最遠，適合放在後排",
	Brawler = "👊 範圍格鬥：一拳打一群，擅長清小怪",
}

function TDConfig.PlayerXPToNext(level)
	return 100 + 30 * (level - 1)
end

----------------------------------------------------------------
-- 角色永久等級 / 星級
----------------------------------------------------------------
TDConfig.MaxUnitLevel = 50
TDConfig.BonusPerLevel = 0.02
TDConfig.XPPerWave = 15
TDConfig.WinUnitXP = 120
TDConfig.MaxStars = 5
TDConfig.StarDamageBonus = 0.15
TDConfig.StarRangeBonus = 0.03

function TDConfig.XPToNext(unitLevel)
	return 100 + 40 * (unitLevel - 1)
end

function TDConfig.StarCost(stars)
	return stars
end

----------------------------------------------------------------
-- 潛能（每個角色有 傷害 / 攻速 / 射程 三項，用潛能方塊重骰）
----------------------------------------------------------------
TDConfig.PotentialStats = {
	{ Key = "Dmg", Name = "傷害", Icon = "⚔️" },
	{ Key = "Spd", Name = "攻速", Icon = "⏱️" },
	{ Key = "Rng", Name = "射程", Icon = "🎯" },
}
TDConfig.PotentialGrades = {
	-- 由低到高；Weight = 骰到的權重；Bonus = 加成
	{ Grade = "C",  Weight = 30, Bonus = -0.05, Color = Color3.fromRGB(150, 150, 160) },
	{ Grade = "B",  Weight = 34, Bonus = 0,     Color = Color3.fromRGB(110, 200, 120) },
	{ Grade = "A",  Weight = 22, Bonus = 0.06,  Color = Color3.fromRGB(80, 160, 255) },
	{ Grade = "S",  Weight = 11, Bonus = 0.12,  Color = Color3.fromRGB(255, 200, 40) },
	{ Grade = "SS", Weight = 3,  Bonus = 0.2,   Color = Color3.fromRGB(255, 70, 140) },
}
TDConfig.RerollCost = 1      -- 重骰一項
TDConfig.RerollAllCost = 2   -- 三項一起重骰

function TDConfig.GradeInfo(grade)
	for _, g in ipairs(TDConfig.PotentialGrades) do
		if g.Grade == grade then return g end
	end
	return TDConfig.PotentialGrades[2]
end

----------------------------------------------------------------
-- 稀有度
----------------------------------------------------------------
TDConfig.RarityOrder = { "Common", "Rare", "Legendary", "Mythic", "Secret" }
TDConfig.Rarities = {
	Common    = { DisplayName = "普通", Color = Color3.fromRGB(170, 170, 180) },
	Rare      = { DisplayName = "稀有", Color = Color3.fromRGB(80, 160, 255) },
	Legendary = { DisplayName = "傳奇", Color = Color3.fromRGB(255, 200, 40) },
	Mythic    = { DisplayName = "神話", Color = Color3.fromRGB(255, 60, 110) },
	Secret    = { DisplayName = "神秘", Color = Color3.fromRGB(20, 255, 200) },
}
TDConfig.HighRarity = { Legendary = true, Mythic = true, Secret = true }

function TDConfig.RarityRank(rarity)
	return table.find(TDConfig.RarityOrder, rarity) or 1
end

----------------------------------------------------------------
-- 角色（全部原創）
-- Attack: Single 單體 / Splash 範圍 / Farm 每波產錢
-- Effect: Slash / Beam / Burst / Lightning
-- Look.Outfit: Uniform / Kimono / Robe / Armor / Ninja / Coat / Dress
----------------------------------------------------------------
local C = Color3.fromRGB
TDConfig.Units = {
	-- 普通
	BambooSpear = {
		DisplayName = "竹槍兵・阿竹", Rarity = "Common", Attack = "Single", Effect = "Slash", EffectColor = C(200, 255, 170),
		Cost = 220, Limit = 4, Damage = 5, Range = 11, Cooldown = 1.1, Upgrades = { 150, 250, 400 }, Weapon = "Spear",
		Look = { Pattern = "Stripes", PatternColor = C(70, 110, 50), Hair = "Short", Outfit = "Ninja", Accessories = { "Headband" }, HairColor = C(110, 70, 40), Main = C(120, 150, 90), Accent = C(90, 160, 70), Eye = C(120, 80, 40) },
	},
	PaperTalisman = {
		DisplayName = "符紙學徒・小符", Rarity = "Common", Attack = "Single", Effect = "Beam", EffectColor = C(255, 120, 200),
		Cost = 250, Limit = 4, Damage = 3, Range = 15, Cooldown = 0.9, Upgrades = { 150, 250, 400 }, Weapon = "Fan",
		Look = { Pattern = "Sakura", PatternColor = C(255, 150, 190), PatternColor2 = C(255, 230, 120), Hair = "Bun", Outfit = "Kimono", Accessories = {}, HairColor = C(240, 150, 190), Main = C(250, 250, 240), Accent = C(230, 60, 90), Eye = C(230, 90, 160), Blush = true },
	},
	ShadowPup = {
		DisplayName = "見習忍者・小影", Rarity = "Common", Attack = "Single", Effect = "Slash", EffectColor = C(170, 170, 255),
		Cost = 260, Limit = 4, Damage = 4, Range = 10, Cooldown = 0.6, Upgrades = { 160, 260, 420 }, Weapon = "Dagger",
		Look = { Pattern = "Chevron", PatternColor = C(160, 40, 50), Hair = "Spiky", Outfit = "Ninja", Accessories = { "Mask", "Scarf" }, HairColor = C(40, 40, 60), Main = C(50, 50, 70), Accent = C(200, 60, 60), Eye = C(120, 120, 255) },
	},
	-- 稀有
	WoodBlade = {
		DisplayName = "木刀少年・小翔", Rarity = "Rare", Attack = "Single", Effect = "Slash", EffectColor = C(255, 255, 255),
		Cost = 300, Limit = 4, Damage = 8, Range = 12, Cooldown = 1.0, Upgrades = { 200, 350, 600 }, Weapon = "Katana",
		Look = { Pattern = "Stripes", PatternColor = C(40, 60, 120), Hair = "Spiky", Outfit = "Uniform", Accessories = { "Headband" }, HairColor = C(40, 40, 50), Main = C(60, 90, 160), Accent = C(220, 50, 50), Eye = C(60, 120, 230) },
	},
	Archer = {
		DisplayName = "弓道少女・小葵", Rarity = "Rare", Attack = "Single", Effect = "Beam", EffectColor = C(180, 255, 140),
		Cost = 350, Limit = 4, Damage = 6, Range = 22, Cooldown = 0.8, Upgrades = { 250, 400, 650 }, Weapon = "Bow",
		Look = { Pattern = "Waves", PatternColor = C(110, 200, 140), PatternColor2 = C(200, 200, 210), Hair = "Ponytail", Outfit = "Kimono", Accessories = {}, HairColor = C(90, 200, 120), Main = C(240, 240, 240), Accent = C(60, 60, 80), Eye = C(60, 170, 90), Blush = true },
	},
	Brawler = {
		DisplayName = "鐵拳番長・剛", Rarity = "Rare", Attack = "Splash", Splash = 5, Effect = "Burst", EffectColor = C(255, 170, 80),
		Cost = 400, Limit = 3, Damage = 7, Range = 10, Cooldown = 1.3, Upgrades = { 250, 450, 700 }, Weapon = "Fists",
		Look = { Pattern = "Flames", PatternColor = C(255, 130, 40), Hair = "Spiky", Outfit = "Coat", Accessories = { "Scarf" }, HairColor = C(230, 120, 40), Main = C(30, 30, 30), Accent = C(240, 240, 240), Eye = C(230, 120, 30) },
	},
	IceMiko = {
		DisplayName = "冰結巫女・雪乃", Rarity = "Rare", Attack = "Single", Effect = "Beam", EffectColor = C(140, 220, 255), Slow = 0.5, SlowTime = 2,
		Cost = 500, Limit = 3, Damage = 6, Range = 17, Cooldown = 1.0, Upgrades = { 400, 650, 1000 }, Weapon = "Staff",
		Look = { Pattern = "Stars", PatternColor = C(140, 210, 255), Hair = "Long", Outfit = "Kimono", Accessories = { "FoxEars" }, HairColor = C(230, 245, 255), Main = C(250, 250, 250), Accent = C(200, 40, 60), Eye = C(90, 190, 255), Blush = true },
	},
	Merchant = {
		DisplayName = "招財商人・金太", Rarity = "Rare", Attack = "Farm", Income = 150,
		Cost = 500, Limit = 3, Damage = 0, Range = 0, Cooldown = 1, Upgrades = { 600, 1000, 1600 }, Weapon = "None",
		Look = { Pattern = "Dots", PatternColor = C(255, 205, 70), Hair = "Short", Outfit = "Robe", Accessories = { "MerchantHat" }, HairColor = C(250, 210, 60), Main = C(40, 140, 70), Accent = C(150, 100, 40), Eye = C(220, 170, 30) },
	},
	Gearheart = {
		DisplayName = "機械少女・齒輪", Rarity = "Rare", Attack = "Splash", Splash = 6, Effect = "Burst", EffectColor = C(255, 220, 120),
		Cost = 550, Limit = 3, Damage = 10, Range = 18, Cooldown = 1.8, Upgrades = { 400, 700, 1100 }, Weapon = "Cannon",
		Look = { Pattern = "Diamonds", PatternColor = C(220, 180, 90), Hair = "Twintail", Outfit = "Dress", Accessories = { "Goggles" }, HairColor = C(255, 140, 60), Main = C(90, 70, 60), Accent = C(220, 180, 90), Eye = C(255, 150, 50), Blush = true },
	},
	-- 傳奇
	FireMage = {
		DisplayName = "炎之術士・焰", Rarity = "Legendary", Attack = "Splash", Splash = 7, Effect = "Burst", EffectColor = C(255, 90, 30),
		Cost = 650, Limit = 3, Damage = 16, Range = 16, Cooldown = 2.0, Upgrades = { 450, 750, 1200 }, Weapon = "Staff",
		Look = { Pattern = "Flames", PatternColor = C(255, 120, 30), Hair = "Long", Outfit = "Robe", Accessories = { "WitchHat", "Cape" }, HairColor = C(220, 40, 40), Main = C(120, 20, 20), Accent = C(150, 25, 25), Eye = C(255, 80, 40), Blush = true },
	},
	ThunderSamurai = {
		DisplayName = "雷霆武士・迅", Rarity = "Legendary", Attack = "Splash", Splash = 8, Effect = "Lightning", EffectColor = C(255, 240, 90),
		Cost = 1200, Limit = 3, Damage = 40, Range = 18, Cooldown = 2.4, Upgrades = { 900, 1500, 2400, 3500 }, Weapon = "Katana",
		Look = { Pattern = "Lightning", PatternColor = C(255, 230, 80), Hair = "Bun", Outfit = "Armor", Accessories = { "Headband", "Cape" }, HairColor = C(255, 230, 80), Main = C(50, 40, 90), Accent = C(255, 220, 60), Eye = C(255, 220, 60) },
	},
	ShadowSniper = {
		DisplayName = "暗影狙擊手・夜", Rarity = "Legendary", Attack = "Single", Effect = "Beam", EffectColor = C(170, 60, 255),
		Cost = 1000, Limit = 3, Damage = 85, Range = 45, Cooldown = 3.0, Upgrades = { 800, 1400, 2200, 3200 }, Weapon = "Bow",
		Look = { Pattern = "Diamonds", PatternColor = C(150, 60, 220), Hair = "Short", Outfit = "Coat", Accessories = { "Mask", "Scarf" }, HairColor = C(30, 30, 40), Main = C(70, 20, 110), Accent = C(90, 30, 140), Eye = C(170, 70, 255) },
	},
	TideCaptain = {
		DisplayName = "怒濤船長・浪", Rarity = "Legendary", Attack = "Splash", Splash = 9, Effect = "Burst", EffectColor = C(60, 170, 255),
		Cost = 1100, Limit = 3, Damage = 30, Range = 16, Cooldown = 2.2, Upgrades = { 850, 1450, 2300, 3300 }, Weapon = "Greatsword",
		Look = { Pattern = "Waves", PatternColor = C(240, 200, 80), PatternColor2 = C(90, 170, 255), Hair = "Long", Outfit = "Coat", Accessories = { "CaptainHat" }, HairColor = C(20, 60, 110), Main = C(30, 50, 100), Accent = C(240, 200, 80), Eye = C(60, 170, 255) },
	},
	-- 神話
	SkyDragon = {
		DisplayName = "天空龍姬・蒼", Rarity = "Mythic", Attack = "Splash", Splash = 11, Effect = "Lightning", EffectColor = C(80, 220, 255),
		Cost = 3000, Limit = 1, Damage = 130, Range = 26, Cooldown = 2.8, Upgrades = { 2000, 3500, 5000, 7000, 9000 }, Weapon = "Staff",
		Look = { Pattern = "Scales", PatternColor = C(150, 210, 255), PatternColor2 = C(90, 150, 240), Hair = "Long", Outfit = "Dress", Accessories = { "Horns", "Halo", "Cape" }, HairColor = C(60, 140, 255), Main = C(240, 240, 255), Accent = C(80, 220, 255), Eye = C(60, 200, 255), Blush = true },
	},
	NineTailFox = {
		DisplayName = "九尾妖狐・紅葉", Rarity = "Mythic", Attack = "Splash", Splash = 10, Effect = "Burst", EffectColor = C(255, 120, 40),
		Cost = 2800, Limit = 1, Damage = 110, Range = 24, Cooldown = 2.4, Upgrades = { 1900, 3300, 4800, 6800, 8800 }, Weapon = "Fan",
		Look = { Pattern = "Sakura", PatternColor = C(255, 200, 80), PatternColor2 = C(255, 90, 60), Hair = "Long", Outfit = "Kimono", Accessories = { "FoxEars", "FoxTails" }, HairColor = C(255, 140, 60), Main = C(160, 30, 40), Accent = C(255, 210, 80), Bottom = C(70, 20, 35), Eye = C(255, 180, 40), Blush = true },
	},
	-- 神秘
	VoidEmpress = {
		DisplayName = "虛空女帝・零", Rarity = "Secret", Attack = "Splash", Splash = 12, Effect = "Lightning", EffectColor = C(20, 255, 200),
		Cost = 4500, Limit = 1, Damage = 220, Range = 30, Cooldown = 2.5, Upgrades = { 3000, 5000, 7000, 9000, 12000 }, Weapon = "Scythe",
		Look = { Pattern = "Stars", PatternColor = C(20, 255, 200), Hair = "Twintail", Outfit = "Dress", Accessories = { "Crown", "Cape" }, HairColor = C(15, 15, 25), Main = C(40, 0, 60), Accent = C(20, 255, 200), Eye = C(255, 40, 200) },
	},
}

TDConfig.UnitsByRarity = {}
for name, def in pairs(TDConfig.Units) do
	TDConfig.UnitsByRarity[def.Rarity] = TDConfig.UnitsByRarity[def.Rarity] or {}
	table.insert(TDConfig.UnitsByRarity[def.Rarity], name)
end
for _, list in pairs(TDConfig.UnitsByRarity) do
	table.sort(list)
end

----------------------------------------------------------------
-- 卡池（保底：抽 N 次沒出就必出）
----------------------------------------------------------------
TDConfig.SummonCost1 = 50
TDConfig.SummonCost10 = 450
TDConfig.BannerOrder = { "Standard", "Featured" }
TDConfig.Banners = {
	Standard = {
		DisplayName = "常駐卡池", Description = "所有角色都有機會出現",
		Rates = { Common = 50, Rare = 38, Legendary = 10, Mythic = 1.8, Secret = 0.2 },
		Featured = {},
		Pity = { Mythic = 150, Secret = 1000 },
		Color = C(90, 140, 255),
	},
	Featured = {
		DisplayName = "限定卡池", Description = "「九尾妖狐・紅葉」機率提升！",
		Rates = { Common = 45, Rare = 40, Legendary = 11.5, Mythic = 3.2, Secret = 0.3 },
		Featured = { NineTailFox = 0.6 }, -- 抽到該稀有度時，有 60% 是限定角色
		Pity = { Mythic = 100, Secret = 800 },
		Color = C(255, 110, 60),
	},
}

----------------------------------------------------------------
-- 敵人
----------------------------------------------------------------
TDConfig.Enemies = {
	Slime     = { DisplayName = "史萊姆",   Health = 15,   Speed = 7,   Reward = 15,  Damage = 3,   Size = 2.5, Color = C(90, 220, 90),   Shape = "Slime" },
	Runner    = { DisplayName = "疾風鼠",   Health = 10,   Speed = 13,  Reward = 15,  Damage = 3,   Size = 2,   Color = C(240, 230, 90),  Shape = "Beast" },
	Brute     = { DisplayName = "岩石鬼",   Health = 90,   Speed = 4.5, Reward = 50,  Damage = 10,  Size = 4,   Color = C(130, 110, 100), Shape = "Oni" },
	Armored   = { DisplayName = "鐵甲兵",   Health = 220,  Speed = 5,   Reward = 90,  Damage = 15,  Size = 3.5, Color = C(150, 160, 180), Shape = "Knight" },
	MiniBoss  = { DisplayName = "妖狐將軍", Health = 900,  Speed = 4,   Reward = 400, Damage = 40,  Size = 6,   Color = C(255, 140, 60),  Shape = "Oni",    Boss = true },
	Boss      = { DisplayName = "黑焰魔王", Health = 2500, Speed = 3.5, Reward = 800, Damage = 70,  Size = 7.5, Color = C(60, 20, 70),    Shape = "Knight", Boss = true },
	FrostBoss = { DisplayName = "冰霜巨人", Health = 3200, Speed = 3.2, Reward = 900, Damage = 80,  Size = 8,   Color = C(150, 210, 255), Shape = "Oni",    Boss = true },
	FinalBoss = { DisplayName = "虛空巨神", Health = 6000, Speed = 3,   Reward = 0,   Damage = 100, Size = 9,   Color = C(20, 20, 30),    Shape = "Knight", Boss = true },
}

----------------------------------------------------------------
-- 世界 / Act
-- Waypoints 是相對於戰場中心的座標（地圖 200 x 200）
----------------------------------------------------------------
TDConfig.MapSize = 200
TDConfig.BaseMaxHealth = 100
TDConfig.SellRatio = 0.6
TDConfig.MaxPlacedUnits = 12      -- 每位玩家場上最多幾個角色
TDConfig.PrepTime = 20            -- 開局準備秒數（可按「開始」跳過）
TDConfig.TimeBetweenWaves = 6     -- 波與波之間（開自動跳過時是 2 秒）
TDConfig.WaveBaseYen = 100        -- 每波結束的基本收入
TDConfig.WaveYenPerWave = 25
TDConfig.MaxPartySize = 4
TDConfig.PartyCountdown = 15
TDConfig.TargetModes = { "First", "Last", "Strongest", "Weakest", "Closest" }
TDConfig.TargetModeNames = { First = "最前", Last = "最後", Strongest = "最強", Weakest = "最弱", Closest = "最近" }
TDConfig.PathWidth = 8
TDConfig.MinUnitSpacing = 4
TDConfig.ActsPerWorld = 6
TDConfig.Difficulties = {
	Normal = { DisplayName = "普通", HP = 1, Reward = 1, Color = C(110, 200, 120) },
	Hard   = { DisplayName = "困難", HP = 1.8, Reward = 1.6, Color = C(230, 70, 70) },
}
TDConfig.DifficultyOrder = { "Normal", "Hard" }

TDConfig.Worlds = {
	{
		Id = 1, Name = "櫻花小鎮", Theme = "Sakura", HPMult = 1, StartYen = 600,
		Color = C(255, 160, 200), Boss = "Boss", MidBoss = "MiniBoss",
		Unlock = nil,
		Waypoints = {
			Vector3.new(-85, 0, -60), Vector3.new(-25, 0, -60), Vector3.new(-25, 0, 0), Vector3.new(-70, 0, 0),
			Vector3.new(-70, 0, 60), Vector3.new(40, 0, 60), Vector3.new(40, 0, -30), Vector3.new(85, 0, -30),
		},
	},
	{
		Id = 2, Name = "雪月神社", Theme = "Snow", HPMult = 2.3, StartYen = 800,
		Color = C(170, 220, 255), Boss = "FrostBoss", MidBoss = "MiniBoss",
		Unlock = { World = 1, Act = 3 },
		Waypoints = {
			Vector3.new(-85, 0, -70), Vector3.new(60, 0, -70), Vector3.new(60, 0, -30), Vector3.new(-60, 0, -30),
			Vector3.new(-60, 0, 10), Vector3.new(60, 0, 10), Vector3.new(60, 0, 50), Vector3.new(-20, 0, 50),
			Vector3.new(-20, 0, 82),
		},
	},
	{
		Id = 3, Name = "熔岩遺跡", Theme = "Lava", HPMult = 5, StartYen = 1000,
		Color = C(255, 120, 60), Boss = "FinalBoss", MidBoss = "Boss",
		Unlock = { World = 2, Act = 3 },
		Waypoints = {
			Vector3.new(-85, 0, 0), Vector3.new(-40, 0, 0), Vector3.new(-40, 0, -60), Vector3.new(50, 0, -60),
			Vector3.new(50, 0, 40), Vector3.new(-10, 0, 40), Vector3.new(-10, 0, -20), Vector3.new(20, 0, -20),
		},
	},
}

-- 通關紀錄的 key，例如 "1-3-Normal"
function TDConfig.ClearKey(world, act, difficulty)
	return string.format("%d-%d-%s", world, act, difficulty or "Normal")
end

-- 能不能玩這一關（cleared = 存檔裡的 Cleared 表）
function TDConfig.IsUnlocked(cleared, worldId, act, difficulty)
	local world = TDConfig.Worlds[worldId]
	if not world or type(act) ~= "number" or act < 1 or act > TDConfig.ActsPerWorld or not TDConfig.Difficulties[difficulty] then
		return false
	end
	if world.Unlock and not cleared[TDConfig.ClearKey(world.Unlock.World, world.Unlock.Act, "Normal")] then return false end
	if act > 1 and not cleared[TDConfig.ClearKey(worldId, act - 1, "Normal")] then return false end
	if difficulty == "Hard" and not cleared[TDConfig.ClearKey(worldId, act, "Normal")] then return false end
	return true
end

function TDConfig.TotalWaves(act)
	return 10 + (act - 1) * 2
end

-- 每日挑戰的特殊規則
TDConfig.Modifiers = {
	Regen   = { DisplayName = "敵人回血", Description = "敵人每秒回復 2% 生命" },
	Fast    = { DisplayName = "疾行",     Description = "敵人速度 +30%" },
	Armored = { DisplayName = "鋼鐵之軀", Description = "敵人受到的傷害 -30%" },
	Swarm   = { DisplayName = "大軍壓境", Description = "敵人數量 +50%" },
}
TDConfig.ModifierOrder = { "Regen", "Fast", "Armored", "Swarm" }
TDConfig.ChallengeReward = { Gems = 150, Cubes = 2 }

-- 依日期決定今天的挑戰（所有伺服器一樣）
function TDConfig.GetDailyChallenge(dayNumber)
	local world = (dayNumber % #TDConfig.Worlds) + 1
	local act = (dayNumber % 3) + 2
	local mod = TDConfig.ModifierOrder[(dayNumber % #TDConfig.ModifierOrder) + 1]
	return { World = world, Act = act, Difficulty = "Normal", Modifier = mod }
end

-- 第 w 波的敵人組成：{ {敵人, 數量, 間隔}, ... }, 血量倍率
function TDConfig.GetWave(worldId, act, difficulty, w, modifier)
	local world = TDConfig.Worlds[worldId]
	local total = TDConfig.TotalWaves(act)
	local groups = {}
	local swarm = modifier == "Swarm" and 1.5 or 1
	local function add(name, count, interval)
		table.insert(groups, { name, math.max(1, math.floor(count * swarm)), interval })
	end
	add("Slime", 4 + w, math.max(0.35, 1.2 - w * 0.05))
	if w >= 3 then add("Runner", 2 + w, 0.5) end
	if w >= 5 then add("Brute", math.floor(w / 2), 1.4) end
	if w >= 9 then add("Armored", math.floor(w / 3), 1.5) end
	if w == total then
		if act >= 6 then
			add(world.Boss, 1, 1)
		elseif act >= 3 then
			add(world.MidBoss, 1, 1)
		end
	elseif w == math.floor(total / 2) and act >= 4 then
		add("MiniBoss", 1, 1)
	end
	local hpMult = (1 + (w - 1) * 0.15) * (1 + (act - 1) * 0.4) * world.HPMult * TDConfig.Difficulties[difficulty].HP
	return groups, hpMult
end

-- 過關獎勵
function TDConfig.GetRewards(act, difficulty, won, wavesCleared, firstClear)
	local mult = TDConfig.Difficulties[difficulty].Reward
	if won then
		return {
			Gems = math.floor((40 + 20 * act) * mult) + (firstClear and 100 or 0),
			XP = math.floor((40 + 15 * act) * mult),
			Cubes = (act >= 3 and 1 or 0) + (difficulty == "Hard" and 1 or 0),
		}
	end
	return { Gems = 3 * wavesCleared, XP = 5 * wavesCleared, Cubes = 0 }
end

----------------------------------------------------------------
-- 數值計算
----------------------------------------------------------------
function TDConfig.MaxLevel(name)
	return #TDConfig.Units[name].Upgrades + 1
end

function TDConfig.GetUpgradeCost(name, level)
	return TDConfig.Units[name].Upgrades[level]
end

function TDConfig.LevelMultiplier(unitLevel)
	return 1 + TDConfig.BonusPerLevel * ((unitLevel or 1) - 1)
end

function TDConfig.StarMultiplier(stars)
	return 1 + TDConfig.StarDamageBonus * ((stars or 1) - 1)
end

function TDConfig.StarText(stars)
	stars = stars or 1
	return string.rep("★", stars) .. string.rep("☆", TDConfig.MaxStars - stars)
end

-- prog = { Level = 永久等級, Stars = 星級, Potential = { Dmg = "A", Spd = "B", Rng = "S" } }
function TDConfig.GetStats(name, level, prog)
	prog = prog or {}
	local d = TDConfig.Units[name]
	local pot = prog.Potential or {}
	local m = level - 1
	local mult = TDConfig.LevelMultiplier(prog.Level) * TDConfig.StarMultiplier(prog.Stars)
	local dmgP = 1 + TDConfig.GradeInfo(pot.Dmg or "B").Bonus
	local spdP = 1 + TDConfig.GradeInfo(pot.Spd or "B").Bonus
	local rngP = 1 + TDConfig.GradeInfo(pot.Rng or "B").Bonus
	local starRange = 1 + TDConfig.StarRangeBonus * ((prog.Stars or 1) - 1)
	return {
		Damage = math.floor(d.Damage * (1.4 ^ m) * mult * dmgP + 0.5),
		Range = d.Range * (1 + 0.08 * m) * starRange * rngP,
		Cooldown = d.Cooldown * (0.92 ^ m) / spdP,
		Splash = d.Splash,
		Slow = d.Slow,
		SlowTime = d.SlowTime and (d.SlowTime + 0.4 * m),
		Income = d.Income and math.floor(d.Income * (1.5 ^ m) * mult),
	}
end

-- 點到路線的水平距離（座標是相對於戰場中心）
function TDConfig.DistanceToPath(waypoints, pos)
	local p = Vector3.new(pos.X, 0, pos.Z)
	local best = math.huge
	for i = 1, #waypoints - 1 do
		local a, b = waypoints[i], waypoints[i + 1]
		local ab = b - a
		local t = math.clamp((p - a):Dot(ab) / ab:Dot(ab), 0, 1)
		best = math.min(best, (p - (a + ab * t)).Magnitude)
	end
	return best
end

----------------------------------------------------------------
-- 各世界的裝飾（依路線自動生成，固定亂數種子，所以伺服器和玩家端一樣）
----------------------------------------------------------------
local THEME_DECOR = {
	Sakura = { Edge = "House", Inner = { "Sakura", "Sakura", "Lantern", "Bush" } },
	Snow = { Edge = "SnowHouse", Inner = { "Pine", "Pine", "Lantern", "Snowman" } },
	Lava = { Edge = "Pillar", Inner = { "Rock", "Rock", "Crystal", "LavaPool" } },
}
local BLOCK_RADIUS = {
	House = 9.5, SnowHouse = 9.5, Pillar = 4, Sakura = 3, Pine = 3, Lantern = 1.6,
	Bush = 2, Snowman = 2, Rock = 3.5, Crystal = 2, LavaPool = 4.5,
}

local function lcg(seed)
	local state = seed
	return function()
		state = (state * 1103515245 + 12345) % 2147483648
		return state / 2147483648
	end
end

for _, world in ipairs(TDConfig.Worlds) do
	local wp = world.Waypoints
	local theme = THEME_DECOR[world.Theme]
	local rand = lcg(world.Id * 7919)
	local decor = {}
	local first, last = wp[1], wp[#wp]
	for gx = -88, 88, 22 do
		for gz = -88, 88, 22 do
			local x = gx + (rand() - 0.5) * 6
			local z = gz + (rand() - 0.5) * 6
			local pos = Vector3.new(x, 0, z)
			local edge = math.abs(x) > 72 or math.abs(z) > 72
			local kind = edge and theme.Edge or theme.Inner[math.floor(rand() * #theme.Inner) + 1]
			local r = BLOCK_RADIUS[kind]
			local clearPath = TDConfig.DistanceToPath(wp, pos) > r + TDConfig.PathWidth / 2 + 5
			local clearEnds = (pos - first).Magnitude > 18 and (pos - last).Magnitude > 18
			local keep = rand() < (edge and 0.8 or 0.45)
			local clearOthers = true
			for _, other in ipairs(decor) do
				if math.sqrt((other.X - x) ^ 2 + (other.Z - z) ^ 2) < r + other.R then
					clearOthers = false
					break
				end
			end
			if clearPath and clearEnds and clearOthers and keep then
				-- 房屋正面朝向地圖中心
				local yaw = math.deg(math.atan2(x, z))
				yaw = math.floor((yaw + 45) / 90) * 90
				table.insert(decor, { Type = kind, X = x, Z = z, Rot = yaw, R = r, Seed = math.floor(rand() * 1000) })
			end
		end
	end
	world.Decor = decor
end

-- 檢查能否放置（座標相對於戰場中心）
function TDConfig.CheckPlacement(worldId, pos, otherPositions)
	local world = TDConfig.Worlds[worldId]
	local half = TDConfig.MapSize / 2 - 3
	if math.abs(pos.X) > half or math.abs(pos.Z) > half then
		return false, "超出地圖範圍"
	end
	if TDConfig.DistanceToPath(world.Waypoints, pos) < TDConfig.PathWidth / 2 + 2 then
		return false, "不能放在道路上"
	end
	for _, d in ipairs(world.Decor) do
		if Vector3.new(d.X - pos.X, 0, d.Z - pos.Z).Magnitude < d.R + 1.5 then
			return false, "這裡有障礙物"
		end
	end
	for _, other in ipairs(otherPositions) do
		if Vector3.new(other.X - pos.X, 0, other.Z - pos.Z).Magnitude < TDConfig.MinUnitSpacing then
			return false, "離其他角色太近"
		end
	end
	return true
end

return TDConfig
