-- TDModels (ModuleScript)  放在 ReplicatedStorage
-- 用 Part 拼出原創 Q 版動漫角色（有骨架，可播放動作），以及城鎮建築。
-- 伺服器（放置角色、蓋城鎮）和玩家端（預覽、召喚畫面、初始選角）都會用到。

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage:WaitForChild("TDConfig"))

local TDModels = {}

local SKIN = Color3.fromRGB(255, 224, 196)
local SHOE = Color3.fromRGB(50, 40, 40)
local GOLD = Color3.fromRGB(255, 210, 60)

----------------------------------------------------------------
-- 小工具
----------------------------------------------------------------
local function newPart(parent, size, cf, color, props)
	local p = Instance.new("Part")
	p.Size = size
	p.CFrame = cf
	p.Color = color
	p.Material = Enum.Material.SmoothPlastic
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.CanCollide = false
	p.CanTouch = false
	p.Anchored = false
	p.Massless = true
	p.CastShadow = false
	if props then
		for k, v in pairs(props) do
			p[k] = v
		end
	end
	p.Parent = parent
	return p
end

local function weld(a, b)
	local w = Instance.new("WeldConstraint")
	w.Part0 = a
	w.Part1 = b
	w.Parent = b
end

-- 建立關節：jointWorld 是關節在世界中的位置（目前姿勢就是預設姿勢）
local function motor(root, name, p0, p1, jointWorld)
	local m = Instance.new("Motor6D")
	m.Name = name
	m.Part0 = p0
	m.Part1 = p1
	m.C0 = p0.CFrame:ToObjectSpace(jointWorld)
	m.C1 = p1.CFrame:ToObjectSpace(jointWorld)
	m.Parent = root
	return m
end

local VERTICAL = CFrame.Angles(0, 0, math.rad(90)) -- 圓柱轉成直立

----------------------------------------------------------------
-- 角色模型
-- 骨架：Root(固定) ─Body→ Torso ─Neck→ Head
--                              ├RShoulder→ RightArm
--                              └LShoulder→ LeftArm
-- opts.Static = true：全部固定（預覽 / ViewportFrame 用）
-- opts.Ghost  = true：半透明、不能被點到（放置預覽用）
----------------------------------------------------------------
function TDModels.BuildUnit(name, rootCF, opts)
	opts = opts or {}
	local def = Config.Units[name]
	local look = def.Look or {}
	local rar = Config.Rarities[def.Rarity]
	local hairC = def.Colors.Hair
	local bottom = def.Colors.Outfit
	local top = look.Top or def.Colors.Outfit
	local accent = look.Accent or rar.Color

	local model = Instance.new("Model")
	model.Name = name

	local root = newPart(model, Vector3.new(0.4, 0.4, 0.4), rootCF, Color3.new(), {
		Name = "Root", Anchored = true, Transparency = 1, CanQuery = false,
	})
	model.PrimaryPart = root

	local function at(x, y, z)
		return rootCF * CFrame.new(x, y, z)
	end

	-- 稀有度光圈（不跟骨架動）
	local platform = newPart(model, Vector3.new(0.3, 4.5, 4.5), at(0, 0.15, 0) * VERTICAL, rar.Color, {
		Name = "Platform", Anchored = true, Shape = Enum.PartType.Cylinder,
		Material = Enum.Material.Neon, Transparency = 0.35,
	})

	-- 腿和鞋
	for _, x in ipairs({ -0.38, 0.38 }) do
		weld(root, newPart(model, Vector3.new(0.58, 1.1, 0.58), at(x, 1.0, 0), look.Bottom == "Skirt" and SKIN or bottom))
		weld(root, newPart(model, Vector3.new(0.66, 0.35, 0.8), at(x, 0.5, -0.08), SHOE))
	end

	-- 身體
	local torso = newPart(model, Vector3.new(1.6, 1.4, 0.9), at(0, 2.2, 0), top, { Name = "Torso" })
	motor(root, "Body", root, torso, at(0, 2.2, 0))
	weld(torso, newPart(model, Vector3.new(1.65, 0.22, 0.95), at(0, 1.62, 0), accent)) -- 腰帶
	weld(torso, newPart(model, Vector3.new(0.5, 0.5, 0.1), at(0, 2.6, -0.47), accent)) -- 領結
	if look.Bottom == "Skirt" then
		weld(torso, newPart(model, Vector3.new(1.95, 0.75, 1.2), at(0, 1.3, 0), bottom))
	else
		weld(torso, newPart(model, Vector3.new(1.62, 0.45, 0.92), at(0, 1.35, 0), bottom))
	end

	-- 手臂（+X 是角色的右手，角色面向 -Z）
	local arms = {}
	for _, side in ipairs({ -1, 1 }) do
		local arm = newPart(model, Vector3.new(0.5, 1.3, 0.5), at(side * 1.05, 2.2, 0), top, {
			Name = side == 1 and "RightArm" or "LeftArm",
		})
		weld(arm, newPart(model, Vector3.new(0.52, 0.4, 0.52), at(side * 1.05, 1.45, 0), SKIN))
		motor(root, side == 1 and "RShoulder" or "LShoulder", torso, arm, at(side * 1.05, 2.75, 0))
		arms[side] = arm
	end

	-- 頭
	local headCF = at(0, 3.8, 0)
	local head = newPart(model, Vector3.new(1.9, 1.8, 1.8), headCF, SKIN, { Name = "Head" })
	motor(root, "Neck", torso, head, at(0, 2.9, 0))

	local function onHead(size, x, y, z, color, props, rot)
		local p = newPart(model, size, headCF * CFrame.new(x, y, z) * (rot or CFrame.new()), color, props)
		weld(head, p)
		return p
	end

	-- 大眼睛
	local eyeC = look.Eye or Color3.fromRGB(60, 60, 80)
	for _, x in ipairs({ -0.42, 0.42 }) do
		onHead(Vector3.new(0.44, 0.64, 0.08), x, -0.05, -0.91, Color3.fromRGB(25, 25, 35))
		onHead(Vector3.new(0.32, 0.42, 0.06), x, -0.12, -0.94, eyeC)
		onHead(Vector3.new(0.14, 0.14, 0.04), x + 0.08, 0.08, -0.97, Color3.new(1, 1, 1), { Material = Enum.Material.Neon })
		if look.Blush then
			onHead(Vector3.new(0.36, 0.12, 0.04), x * 1.4, -0.45, -0.92, Color3.fromRGB(255, 150, 165))
		end
	end
	onHead(Vector3.new(0.3, 0.07, 0.04), 0, -0.52, -0.91, Color3.fromRGB(130, 50, 50)) -- 嘴

	-- 頭髮（基本）
	onHead(Vector3.new(2.1, 0.65, 2.0), 0, 0.92, 0.05, hairC)
	onHead(Vector3.new(2.1, 1.5, 0.45), 0, 0.15, 0.85, hairC)
	for _, x in ipairs({ -0.65, 0, 0.65 }) do
		onHead(Vector3.new(0.65, 0.55, 0.25), x, 0.55, -0.92, hairC, nil, CFrame.Angles(0, 0, math.rad(-x * 20)))
	end
	for _, x in ipairs({ -1, 1 }) do
		onHead(Vector3.new(0.25, 1.1, 1.0), x * 1.02, 0.2, -0.1, hairC)
	end

	-- 髮型
	local style = look.Hair or "Short"
	if style == "Spiky" then
		for _, a in ipairs({ -50, -25, 0, 25, 50 }) do
			onHead(Vector3.new(0.5, 1.1, 0.5), math.sin(math.rad(a)) * 0.9, 1.35, 0.2, hairC, nil,
				CFrame.Angles(math.rad(-15), 0, math.rad(-a)))
		end
	elseif style == "Long" then
		onHead(Vector3.new(2.1, 3.0, 0.45), 0, -0.6, 0.85, hairC)
		for _, x in ipairs({ -1, 1 }) do
			onHead(Vector3.new(0.3, 2.2, 0.9), x * 1.05, -0.4, 0.1, hairC)
		end
	elseif style == "Twintail" then
		for _, x in ipairs({ -1, 1 }) do
			onHead(Vector3.new(0.5, 0.5, 0.5), x * 1.1, 0.7, 0.4, accent, { Shape = Enum.PartType.Ball })
			onHead(Vector3.new(0.8, 2.6, 0.8), x * 1.55, -0.6, 0.5, hairC, nil, CFrame.Angles(0, 0, math.rad(x * 15)))
		end
	elseif style == "Ponytail" then
		onHead(Vector3.new(0.45, 0.45, 0.45), 0, 0.6, 1.05, accent, { Shape = Enum.PartType.Ball })
		onHead(Vector3.new(0.7, 2.3, 0.7), 0, -0.4, 1.35, hairC, nil, CFrame.Angles(math.rad(20), 0, 0))
	elseif style == "Bun" then
		onHead(Vector3.new(1.0, 1.0, 1.0), 0, 1.35, 0.55, hairC, { Shape = Enum.PartType.Ball })
	end
	onHead(Vector3.new(0.3, 0.8, 0.3), 0.3, 1.5, -0.2, hairC, nil, CFrame.Angles(0, 0, math.rad(-30))) -- 呆毛

	-- 配件
	for _, acc in ipairs(look.Accessories or {}) do
		if acc == "Headband" then
			onHead(Vector3.new(2.15, 0.3, 2.05), 0, 0.5, 0, accent)
			onHead(Vector3.new(0.25, 0.9, 0.1), 0.25, 0.1, 1.1, accent, nil, CFrame.Angles(0, 0, math.rad(15)))
			onHead(Vector3.new(0.25, 0.9, 0.1), -0.25, 0.1, 1.1, accent, nil, CFrame.Angles(0, 0, math.rad(-15)))
		elseif acc == "WitchHat" then
			onHead(Vector3.new(0.15, 3.4, 3.4), 0, 1.25, 0, accent, { Shape = Enum.PartType.Cylinder }, VERTICAL)
			onHead(Vector3.new(1.9, 0.9, 1.9), 0, 1.75, 0, accent)
			onHead(Vector3.new(1.3, 0.9, 1.3), 0, 2.55, 0.1, accent, nil, CFrame.Angles(math.rad(-8), 0, 0))
			onHead(Vector3.new(0.7, 0.9, 0.7), 0, 3.3, 0.35, accent, nil, CFrame.Angles(math.rad(-20), 0, 0))
			onHead(Vector3.new(0.35, 0.35, 0.35), 0, 3.8, 0.6, GOLD, { Shape = Enum.PartType.Ball, Material = Enum.Material.Neon })
		elseif acc == "Horns" then
			for _, x in ipairs({ -1, 1 }) do
				onHead(Vector3.new(0.3, 1.0, 0.3), x * 0.65, 1.4, -0.1, accent, { Material = Enum.Material.Neon },
					CFrame.Angles(math.rad(-20), 0, math.rad(-x * 25)))
			end
		elseif acc == "Crown" then
			onHead(Vector3.new(1.4, 0.3, 1.4), 0, 1.35, 0, GOLD, { Material = Enum.Material.Neon })
			for i = 0, 4 do
				local a = i * math.pi * 2 / 5
				onHead(Vector3.new(0.25, 0.5, 0.25), math.cos(a) * 0.6, 1.65, math.sin(a) * 0.6, GOLD, { Material = Enum.Material.Neon })
			end
		elseif acc == "Halo" then
			onHead(Vector3.new(0.12, 1.8, 1.8), 0, 2.0, 0, accent,
				{ Shape = Enum.PartType.Cylinder, Material = Enum.Material.Neon, Transparency = 0.2 }, VERTICAL)
		elseif acc == "Mask" then
			onHead(Vector3.new(1.95, 0.75, 0.1), 0, -0.45, -0.92, Color3.fromRGB(30, 30, 40))
		elseif acc == "FoxEars" then
			for _, x in ipairs({ -1, 1 }) do
				onHead(Vector3.new(0.5, 0.8, 0.25), x * 0.65, 1.35, 0, hairC, nil, CFrame.Angles(0, 0, math.rad(-x * 15)))
				onHead(Vector3.new(0.3, 0.5, 0.1), x * 0.65, 1.3, -0.15, Color3.fromRGB(255, 170, 180), nil, CFrame.Angles(0, 0, math.rad(-x * 15)))
			end
		elseif acc == "MerchantHat" then
			onHead(Vector3.new(0.2, 2.8, 2.8), 0, 1.3, 0, accent, { Shape = Enum.PartType.Cylinder }, VERTICAL)
			onHead(Vector3.new(1.4, 0.6, 1.4), 0, 1.6, 0, accent)
		elseif acc == "Cape" then
			weld(torso, newPart(model, Vector3.new(1.9, 2.4, 0.15), at(0, 1.9, 0.6), accent))
			weld(torso, newPart(model, Vector3.new(1.9, 0.3, 0.6), at(0, 2.95, 0.35), accent))
		elseif acc == "Scarf" then
			weld(torso, newPart(model, Vector3.new(1.75, 0.4, 1.05), at(0, 2.85, 0), accent))
			weld(torso, newPart(model, Vector3.new(0.4, 1.2, 0.12), at(0.4, 2.3, 0.6), accent))
		end
	end

	-- 武器
	local function onArm(arm, size, x, y, z, color, props, rot)
		local p = newPart(model, size, at(x, y, z) * (rot or CFrame.new()), color, props)
		weld(arm, p)
		return p
	end
	local w = def.Weapon
	if w == "Sword" then
		onArm(arms[1], Vector3.new(0.18, 0.3, 3.4), 1.05, 1.45, -1.9, Color3.fromRGB(225, 235, 245), { Material = Enum.Material.Metal })
		onArm(arms[1], Vector3.new(0.7, 0.15, 0.2), 1.05, 1.45, -0.25, GOLD)
		onArm(arms[1], Vector3.new(0.22, 0.22, 0.6), 1.05, 1.45, 0.1, Color3.fromRGB(60, 40, 30))
	elseif w == "Spear" then
		onArm(arms[1], Vector3.new(0.18, 5, 0.18), 1.05, 2.4, -0.3, Color3.fromRGB(150, 190, 90))
		onArm(arms[1], Vector3.new(0.3, 0.8, 0.3), 1.05, 5.2, -0.3, Color3.fromRGB(220, 230, 240), { Material = Enum.Material.Metal })
	elseif w == "Bow" then
		onArm(arms[-1], Vector3.new(0.15, 3.4, 0.2), -1.05, 1.9, -0.55, Color3.fromRGB(130, 85, 45))
		onArm(arms[-1], Vector3.new(0.05, 3.3, 0.05), -1.05, 1.9, -0.3, Color3.new(1, 1, 1))
	elseif w == "Staff" then
		onArm(arms[1], Vector3.new(0.22, 4.2, 0.22), 1.05, 2.5, -0.35, Color3.fromRGB(110, 70, 40))
		onArm(arms[1], Vector3.new(0.85, 0.85, 0.85), 1.05, 4.75, -0.35, def.EffectColor or accent,
			{ Shape = Enum.PartType.Ball, Material = Enum.Material.Neon })
	elseif w == "Fists" then
		for side, arm in pairs(arms) do
			onArm(arm, Vector3.new(0.75, 0.65, 0.75), side * 1.05, 1.4, 0, accent)
		end
	end

	-- 高稀有度光效
	if Config.HighRarity[def.Rarity] and not opts.Ghost then
		local light = Instance.new("PointLight")
		light.Color = rar.Color
		light.Range = 12
		light.Brightness = 2
		light.Parent = platform
	end
	if (def.Rarity == "Mythic" or def.Rarity == "Secret") and not opts.Ghost then
		local pe = Instance.new("ParticleEmitter")
		pe.Color = ColorSequence.new(rar.Color)
		pe.LightEmission = 1
		pe.Rate = 15
		pe.Lifetime = NumberRange.new(1, 1.5)
		pe.Speed = NumberRange.new(2, 4)
		pe.Size = NumberSequence.new(0.4, 0)
		pe.Parent = platform
	end

	model:SetAttribute("Weapon", w)

	if opts.Static or opts.Ghost then
		for _, p in ipairs(model:GetDescendants()) do
			if p:IsA("BasePart") then
				p.Anchored = true
				if opts.Ghost then
					p.CanQuery = false
					if p.Name ~= "Root" then p.Transparency = math.max(p.Transparency, 0.45) end
				end
			end
		end
	end
	return model
end

----------------------------------------------------------------
-- 城鎮建築
----------------------------------------------------------------
local PALETTES = {
	{ Roof = Color3.fromRGB(70, 80, 110), Accent = Color3.fromRGB(40, 70, 150) },   -- 藍瓦
	{ Roof = Color3.fromRGB(150, 70, 50), Accent = Color3.fromRGB(200, 60, 60) },   -- 紅瓦
	{ Roof = Color3.fromRGB(60, 95, 70), Accent = Color3.fromRGB(230, 170, 50) },   -- 綠瓦
}
local WALL = Color3.fromRGB(245, 235, 215)
local WOOD = Color3.fromRGB(90, 60, 40)
local STONE = Color3.fromRGB(150, 150, 145)

local function solid(parent, size, cf, color, material, props)
	local p = Instance.new("Part")
	p.Anchored = true
	p.Size = size
	p.CFrame = cf
	p.Color = color
	p.Material = material or Enum.Material.SmoothPlastic
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.CanTouch = false
	if props then
		for k, v in pairs(props) do p[k] = v end
	end
	p.Parent = parent
	return p
end

local function wedge(parent, size, cf, color)
	local w = Instance.new("WedgePart")
	w.Anchored = true
	w.Size = size
	w.CFrame = cf
	w.Color = color
	w.Material = Enum.Material.Slate
	w.CanTouch = false
	w.Parent = parent
	return w
end

local function buildHouse(parent, d)
	local pal = PALETTES[d.Palette or 1]
	local model = Instance.new("Model")
	model.Name = "House"
	local base = CFrame.new(d.X, 0, d.Z) * CFrame.Angles(0, math.rad(d.Rot or 0), 0)
	local function at(x, y, z) return base * CFrame.new(x, y, z) end
	local small = { CastShadow = false, CanCollide = false }

	solid(model, Vector3.new(14.6, 1, 12.6), at(0, 0.5, 0), STONE, Enum.Material.Slate)
	solid(model, Vector3.new(14, 7, 12), at(0, 4.5, 0), WALL)
	for _, x in ipairs({ -6.8, 6.8 }) do
		for _, z in ipairs({ -5.8, 5.8 }) do
			solid(model, Vector3.new(0.8, 7, 0.8), at(x, 4.5, z), WOOD, Enum.Material.Wood, small)
		end
	end
	solid(model, Vector3.new(14.2, 0.6, 0.4), at(0, 5.2, -6.05), WOOD, Enum.Material.Wood, small)
	-- 門、門簾、窗
	solid(model, Vector3.new(3, 4.2, 0.3), at(0, 3.1, -6.05), Color3.fromRGB(60, 40, 30), Enum.Material.Wood, small)
	solid(model, Vector3.new(3.6, 1.3, 0.2), at(0, 4.6, -6.3), pal.Accent, Enum.Material.Fabric, small)
	for _, x in ipairs({ -4.5, 4.5 }) do
		solid(model, Vector3.new(2.6, 2, 0.2), at(x, 4.4, -6.1), Color3.fromRGB(255, 240, 200), Enum.Material.SmoothPlastic, small)
	end
	-- 斜屋頂
	wedge(model, Vector3.new(15.6, 4, 7.4), at(0, 10, -3.7), pal.Roof)
	wedge(model, Vector3.new(15.6, 4, 7.4), at(0, 10, 3.7) * CFrame.Angles(0, math.pi, 0), pal.Roof)
	solid(model, Vector3.new(15.9, 0.6, 0.9), at(0, 12.1, 0), Color3.fromRGB(40, 40, 50), Enum.Material.Slate, small)
	-- 紅燈籠
	local lantern = solid(model, Vector3.new(1.2, 1.5, 1.2), at(5.5, 6.6, -6.9), Color3.fromRGB(230, 50, 50), Enum.Material.Neon,
		{ Shape = Enum.PartType.Ball, CastShadow = false, CanCollide = false })
	local light = Instance.new("PointLight")
	light.Color = Color3.fromRGB(255, 150, 100)
	light.Range = 10
	light.Parent = lantern
	model.Parent = parent
	return model
end

local function buildSakura(parent, d)
	local model = Instance.new("Model")
	model.Name = "Sakura"
	local base = CFrame.new(d.X, 0, d.Z)
	solid(model, Vector3.new(1.3, 6, 1.3), base * CFrame.new(0, 3, 0), Color3.fromRGB(100, 65, 50), Enum.Material.Wood)
	solid(model, Vector3.new(0.7, 3, 0.7), base * CFrame.new(1, 5.5, 0) * CFrame.Angles(0, 0, math.rad(-40)), Color3.fromRGB(100, 65, 50), Enum.Material.Wood, { CastShadow = false })
	local pink = Color3.fromRGB(255, 185, 210)
	local leafProps = { Shape = Enum.PartType.Ball, CanCollide = false }
	local main = solid(model, Vector3.new(8, 7, 8), base * CFrame.new(0, 8, 0), pink, Enum.Material.SmoothPlastic, leafProps)
	solid(model, Vector3.new(5.5, 5, 5.5), base * CFrame.new(3, 7, 1.5), Color3.fromRGB(255, 165, 195), Enum.Material.SmoothPlastic, leafProps)
	solid(model, Vector3.new(5.5, 5, 5.5), base * CFrame.new(-2.5, 7.3, -1.8), Color3.fromRGB(255, 200, 220), Enum.Material.SmoothPlastic, leafProps)
	-- 飄落的花瓣
	local pe = Instance.new("ParticleEmitter")
	pe.Color = ColorSequence.new(pink)
	pe.Rate = 3
	pe.Lifetime = NumberRange.new(5, 7)
	pe.Speed = NumberRange.new(0.5, 1.5)
	pe.SpreadAngle = Vector2.new(180, 180)
	pe.Acceleration = Vector3.new(0.6, -1.2, 0)
	pe.Size = NumberSequence.new(0.25)
	pe.Rotation = NumberRange.new(0, 360)
	pe.RotSpeed = NumberRange.new(-90, 90)
	pe.Parent = main
	model.Parent = parent
	return model
end

local function buildLantern(parent, d)
	local model = Instance.new("Model")
	model.Name = "StoneLantern"
	local base = CFrame.new(d.X, 0, d.Z)
	local small = { CastShadow = false }
	solid(model, Vector3.new(1.8, 0.6, 1.8), base * CFrame.new(0, 0.3, 0), STONE, Enum.Material.Slate)
	solid(model, Vector3.new(0.7, 2.2, 0.7), base * CFrame.new(0, 1.7, 0), STONE, Enum.Material.Slate, small)
	solid(model, Vector3.new(1.4, 0.3, 1.4), base * CFrame.new(0, 2.95, 0), STONE, Enum.Material.Slate, small)
	local glow = solid(model, Vector3.new(0.9, 0.9, 0.9), base * CFrame.new(0, 3.55, 0), Color3.fromRGB(255, 220, 130), Enum.Material.Neon, small)
	solid(model, Vector3.new(2, 0.4, 2), base * CFrame.new(0, 4.2, 0), STONE, Enum.Material.Slate, small)
	solid(model, Vector3.new(0.6, 0.5, 0.6), base * CFrame.new(0, 4.6, 0), STONE, Enum.Material.Slate, small)
	local light = Instance.new("PointLight")
	light.Color = Color3.fromRGB(255, 200, 120)
	light.Range = 9
	light.Brightness = 1.5
	light.Parent = glow
	model.Parent = parent
	return model
end

function TDModels.BuildDecor(d, parent)
	if d.Type == "House" then
		return buildHouse(parent, d)
	elseif d.Type == "Sakura" then
		return buildSakura(parent, d)
	elseif d.Type == "Lantern" then
		return buildLantern(parent, d)
	end
end

return TDModels
