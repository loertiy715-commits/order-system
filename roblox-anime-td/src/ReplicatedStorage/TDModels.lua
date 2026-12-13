-- TDModels (ModuleScript)  ReplicatedStorage
-- 用 Part 拼出原創 Q 版動漫角色（有骨架可播動作）。伺服器和玩家端（預覽 / 頭像）共用。

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage:WaitForChild("TDConfig"))

local TDModels = {}

local SKIN = Color3.fromRGB(255, 226, 200)
local SHIRT = Color3.fromRGB(245, 245, 250)
local GOLD = Color3.fromRGB(255, 210, 60)
local METAL = Color3.fromRGB(205, 215, 225)
local DARK = Color3.fromRGB(35, 30, 40)
local VERTICAL = CFrame.Angles(0, 0, math.rad(90))

local function darker(c, k)
	k = k or 0.7
	return Color3.new(c.R * k, c.G * k, c.B * k)
end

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
		for k, v in pairs(props) do p[k] = v end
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

-- 加上球形 Mesh：方塊變成橢圓球，看起來圓潤很多（ViewportFrame 也看得到）
local function round(p)
	local m = Instance.new("SpecialMesh")
	m.MeshType = Enum.MeshType.Sphere
	m.Parent = p
	return p
end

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

-- 動作類型（TDFx 依這個決定攻擊動作）
TDModels.AnimType = {
	Katana = "Swing", Greatsword = "Swing", Dagger = "Swing", Spear = "Swing", Scythe = "Swing",
	Bow = "Aim", Cannon = "Aim", Staff = "Cast", Fan = "Cast", Fists = "Punch", None = "Idle",
}

----------------------------------------------------------------
-- 角色模型
-- 骨架：Root(固定) ─Body→ Torso ─Neck→ Head
--                              ├RShoulder→ RightArm
--                              └LShoulder→ LeftArm
-- opts.Static：全部固定（ViewportFrame 頭像用）
-- opts.Ghost ：半透明、不能被點（放置預覽用）
----------------------------------------------------------------
function TDModels.BuildUnit(name, rootCF, opts)
	opts = opts or {}
	local def = Config.Units[name]
	local look = def.Look
	local rar = Config.Rarities[def.Rarity]
	local hairC = look.HairColor
	local main = look.Main
	local accent = look.Accent or rar.Color
	local outfit = look.Outfit or "Uniform"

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
	local platform = newPart(model, Vector3.new(0.3, 4.6, 4.6), at(0, 0.15, 0) * VERTICAL, rar.Color, {
		Name = "Platform", Anchored = true, Shape = Enum.PartType.Cylinder,
		Material = Enum.Material.Neon, Transparency = 0.4,
	})
	newPart(model, Vector3.new(0.32, 3.6, 3.6), at(0, 0.16, 0) * VERTICAL, darker(rar.Color, 0.5), {
		Anchored = true, Shape = Enum.PartType.Cylinder, Transparency = 0.2,
	})

	------------------------------------------------------------
	-- 腿與靴子（圓潤）
	------------------------------------------------------------
	local legColor = main
	if outfit == "Dress" then legColor = SKIN end
	for _, x in ipairs({ -0.36, 0.36 }) do
		weld(root, round(newPart(model, Vector3.new(0.58, 1.2, 0.58), at(x, 1.05, 0), legColor)))
		weld(root, round(newPart(model, Vector3.new(0.68, 0.5, 0.92), at(x, 0.5, -0.08), darker(main, 0.45))))
		weld(root, round(newPart(model, Vector3.new(0.66, 0.14, 0.7), at(x, 0.74, -0.02), accent)))
	end

	------------------------------------------------------------
	-- 身體
	------------------------------------------------------------
	local torso = newPart(model, Vector3.new(1.6, 1.4, 0.9), at(0, 2.2, 0), main, { Name = "Torso" })
	motor(root, "Body", root, torso, at(0, 2.2, 0))
	local function onTorso(size, x, y, z, color, props, rot, isRound)
		local p = newPart(model, size, at(x, y, z) * (rot or CFrame.new()), color, props)
		if isRound then round(p) end
		weld(torso, p)
		return p
	end
	-- 脖子
	onTorso(Vector3.new(0.6, 0.4, 0.6), 0, 2.95, 0, SKIN, nil, nil, true)

	if outfit == "Uniform" then
		onTorso(Vector3.new(0.5, 1.2, 0.05), 0, 2.25, -0.46, SHIRT)
		onTorso(Vector3.new(0.18, 0.8, 0.05), 0, 2.3, -0.49, accent)       -- 領帶
		onTorso(Vector3.new(1.62, 0.25, 0.92), 0, 1.62, 0, darker(main, 0.6)) -- 皮帶
		onTorso(Vector3.new(1.65, 0.5, 0.95), 0, 1.35, 0, darker(main, 0.8))
	elseif outfit == "Kimono" then
		onTorso(Vector3.new(0.12, 1.2, 0.05), -0.15, 2.3, -0.46, SHIRT, nil, CFrame.Angles(0, 0, math.rad(-25)))
		onTorso(Vector3.new(1.66, 0.4, 0.96), 0, 1.7, 0, accent)              -- 腰帶
		onTorso(Vector3.new(0.6, 0.5, 0.3), 0, 1.75, 0.6, accent)             -- 背後的結
		onTorso(Vector3.new(2.0, 1.0, 1.3), 0, 1.2, 0, darker(main, 0.75), nil, nil, true) -- 褲裙
	elseif outfit == "Robe" then
		onTorso(Vector3.new(1.66, 0.3, 0.96), 0, 1.65, 0, accent)
		onTorso(Vector3.new(2.1, 1.6, 1.45), 0, 1.0, 0, main, nil, nil, true) -- 長袍下擺
		onTorso(Vector3.new(1.7, 0.15, 1.2), 0, 0.35, 0, accent, nil, nil, true)
		onTorso(Vector3.new(0.15, 1.3, 0.05), 0, 2.2, -0.47, accent)
	elseif outfit == "Armor" then
		onTorso(Vector3.new(1.7, 1.0, 1.0), 0, 2.4, 0, accent, { Material = Enum.Material.Metal })
		onTorso(Vector3.new(1.66, 0.3, 0.96), 0, 1.65, 0, darker(main, 0.6))
		onTorso(Vector3.new(1.8, 0.7, 1.1), 0, 1.3, 0, darker(main, 0.8))
		for _, x in ipairs({ -1, 1 }) do                                      -- 肩甲
			onTorso(Vector3.new(0.9, 0.35, 0.9), x * 1.05, 2.95, 0, accent, { Material = Enum.Material.Metal }, CFrame.Angles(0, 0, math.rad(-x * 15)))
		end
	elseif outfit == "Ninja" then
		onTorso(Vector3.new(1.66, 0.25, 0.96), 0, 1.65, 0, accent)
		onTorso(Vector3.new(0.2, 1.4, 0.05), 0.35, 2.2, -0.47, accent, nil, CFrame.Angles(0, 0, math.rad(30)))
		onTorso(Vector3.new(1.65, 0.5, 0.95), 0, 1.35, 0, darker(main, 0.8))
	elseif outfit == "Coat" then
		onTorso(Vector3.new(0.6, 1.3, 0.05), 0, 2.2, -0.46, SHIRT)
		for _, x in ipairs({ -1, 1 }) do
			onTorso(Vector3.new(0.75, 1.9, 0.12), x * 0.45, 1.15, 0.42, main)  -- 大衣下擺
			onTorso(Vector3.new(0.35, 0.5, 0.2), x * 0.5, 3.05, -0.3, main, nil, CFrame.Angles(math.rad(-15), 0, 0)) -- 立領
		end
		onTorso(Vector3.new(1.65, 0.5, 0.95), 0, 1.35, 0, darker(main, 0.6))
		onTorso(Vector3.new(1.62, 0.12, 0.92), 0, 2.85, 0, accent)
	elseif outfit == "Dress" then
		onTorso(Vector3.new(1.62, 0.2, 0.92), 0, 2.85, 0, accent)
		onTorso(Vector3.new(0.35, 0.35, 0.05), 0, 2.55, -0.47, accent)
		onTorso(Vector3.new(2.3, 0.95, 1.6), 0, 1.3, 0, main, nil, nil, true) -- 蓬裙
		onTorso(Vector3.new(2.1, 0.16, 1.45), 0, 1.02, 0, accent, nil, nil, true)
	end

	------------------------------------------------------------
	-- 手臂（圓潤的手臂與手掌）
	------------------------------------------------------------
	local arms = {}
	local wideSleeve = outfit == "Kimono" or outfit == "Robe"
	for _, side in ipairs({ -1, 1 }) do
		onTorso(Vector3.new(0.7, 0.62, 0.7), side * 0.82, 2.72, 0, main, nil, nil, true) -- 圓肩
		local arm = newPart(model, Vector3.new(0.5, 1.3, 0.5), at(side * 1.05, 2.2, 0), main, {
			Name = side == 1 and "RightArm" or "LeftArm",
		})
		round(arm)
		local hand = round(newPart(model, Vector3.new(0.48, 0.48, 0.48), at(side * 1.05, 1.42, 0), SKIN))
		weld(arm, hand)
		if wideSleeve then
			weld(arm, round(newPart(model, Vector3.new(0.85, 0.75, 0.92), at(side * 1.08, 1.85, 0), main)))
			weld(arm, round(newPart(model, Vector3.new(0.82, 0.16, 0.88), at(side * 1.08, 1.56, 0), accent)))
		elseif outfit == "Armor" then
			weld(arm, round(newPart(model, Vector3.new(0.62, 0.55, 0.62), at(side * 1.05, 1.75, 0), accent, { Material = Enum.Material.Metal })))
		else
			weld(arm, round(newPart(model, Vector3.new(0.56, 0.16, 0.56), at(side * 1.05, 1.68, 0), outfit == "Ninja" and accent or SHIRT)))
		end
		motor(root, side == 1 and "RShoulder" or "LShoulder", torso, arm, at(side * 1.05, 2.75, 0))
		arms[side] = arm
	end

	------------------------------------------------------------
	-- 頭（大大的圓頭，動漫比例）
	------------------------------------------------------------
	local HA, HB, HC = 1.15, 1.075, 1.075 -- 頭的半徑（左右 / 上下 / 前後）
	local headCF = at(0, 4.05, 0)
	local head = round(newPart(model, Vector3.new(HA * 2, HB * 2, HC * 2), headCF, SKIN, { Name = "Head" }))
	motor(root, "Neck", torso, head, at(0, 3.0, 0))
	local function onHead(size, x, y, z, color, props, rot, isRound)
		local p = newPart(model, size, headCF * CFrame.new(x, y, z) * (rot or CFrame.new()), color, props)
		if isRound ~= false then round(p) end
		weld(head, p)
		return p
	end
	-- 貼在臉上的薄片（沿著頭的曲面擺放，像畫上去的一樣）
	local function onFace(size, x, y, lift, color, props, roll, brick)
		local k = 1 - (x / HA) ^ 2 - (y / HB) ^ 2
		local z = -HC * math.sqrt(math.max(k, 0.02))
		local n = Vector3.new(x / HA ^ 2, y / HB ^ 2, z / HC ^ 2).Unit
		local pos = Vector3.new(x, y, z) + n * (lift or 0)
		local cf = headCF * CFrame.lookAt(pos, pos - n) * CFrame.Angles(0, 0, math.rad(roll or 0))
		local p = newPart(model, size, cf, color, props)
		if not brick then round(p) end
		weld(head, p)
		return p
	end

	-- 動漫大眼睛：眼眶 / 虹膜（上深下淺）/ 瞳孔 / 兩個高光 / 上睫毛
	local eyeC = look.Eye or Color3.fromRGB(60, 60, 80)
	local white = Color3.new(1, 1, 1)
	for _, side in ipairs({ -1, 1 }) do
		local ex, ey = side * 0.46, -0.15
		onFace(Vector3.new(0.6, 0.76, 0.05), ex, ey, 0, DARK)
		onFace(Vector3.new(0.5, 0.66, 0.05), ex, ey - 0.01, 0.012, eyeC)
		onFace(Vector3.new(0.48, 0.28, 0.05), ex, ey + 0.16, 0.02, darker(eyeC, 0.55))
		onFace(Vector3.new(0.38, 0.26, 0.05), ex, ey - 0.2, 0.02, eyeC:Lerp(white, 0.45))
		onFace(Vector3.new(0.18, 0.3, 0.05), ex, ey - 0.02, 0.028, DARK)
		onFace(Vector3.new(0.17, 0.2, 0.04), ex + 0.1, ey + 0.1, 0.036, white, { Material = Enum.Material.Neon })
		onFace(Vector3.new(0.08, 0.08, 0.04), ex - 0.11, ey - 0.2, 0.036, white, { Material = Enum.Material.Neon })
		-- 上睫毛（外眼角往外翹）
		onFace(Vector3.new(0.68, 0.13, 0.06), ex, ey + 0.31, 0.03, DARK, nil, -side * 5)
		onFace(Vector3.new(0.24, 0.1, 0.06), ex + side * 0.32, ey + 0.25, 0.03, DARK, nil, -side * 32)
		if look.Blush then
			onFace(Vector3.new(0.36, 0.15, 0.04), side * 0.75, -0.48, 0.012, Color3.fromRGB(255, 150, 165), { Transparency = 0.25 })
		end
		onHead(Vector3.new(0.22, 0.44, 0.34), side * 1.12, -0.12, 0.02, SKIN) -- 耳朵
	end
	-- 小小的嘴（微笑）
	onFace(Vector3.new(0.2, 0.09, 0.04), 0, -0.6, 0.01, Color3.fromRGB(170, 70, 80))

	------------------------------------------------------------
	-- 頭髮（髮帽 + 瀏海 + 鬢角 + 髮型）
	------------------------------------------------------------
	local hairDark = darker(hairC, 0.85)
	onHead(Vector3.new(2.5, 2.05, 2.45), 0, 0.45, 0.2, hairC)                    -- 髮帽
	onHead(Vector3.new(2.3, 1.9, 1.2), 0, -0.25, 0.6, hairDark)                   -- 後腦
	for i, x in ipairs({ -0.74, -0.37, 0, 0.37, 0.74 }) do                       -- 瀏海
		local len = (i % 2 == 0) and 0.95 or 0.8
		onFace(Vector3.new(0.52, len, 0.32), x, 0.6 - (len - 0.8) / 2, 0.09, i % 2 == 0 and hairC or hairDark, nil, x * 22)
	end
	for _, side in ipairs({ -1, 1 }) do                                           -- 鬢角
		onHead(Vector3.new(0.36, 1.15, 0.48), side * 1.04, -0.25, -0.4, hairC, nil, CFrame.Angles(0, 0, math.rad(side * 8)))
	end

	local style = look.Hair or "Short"
	if style == "Spiky" then
		for _, a in ipairs({ -70, -42, -14, 14, 42, 70 }) do
			onHead(Vector3.new(0.5, 1.7, 0.5), math.sin(math.rad(a)) * 1.0, 1.2 - math.abs(a) / 200, 0.3, hairC, nil,
				CFrame.Angles(math.rad(-25), 0, math.rad(-a * 1.1)))
		end
		for _, x in ipairs({ -0.5, 0, 0.5 }) do
			onHead(Vector3.new(0.6, 1.3, 0.6), x, 0.2, 1.15, hairDark, nil, CFrame.Angles(math.rad(65), 0, math.rad(x * 50)))
		end
	elseif style == "Long" then
		onHead(Vector3.new(2.3, 3.6, 0.85), 0, -1.3, 0.8, hairC)
		for _, side in ipairs({ -1, 1 }) do
			onHead(Vector3.new(0.48, 2.6, 0.62), side * 1.08, -1.05, -0.15, hairC, nil, CFrame.Angles(0, 0, math.rad(side * 4)))
		end
	elseif style == "Twintail" then
		for _, side in ipairs({ -1, 1 }) do
			onHead(Vector3.new(0.5, 0.5, 0.5), side * 1.15, 0.8, 0.35, accent)
			onHead(Vector3.new(0.95, 1.9, 0.95), side * 1.6, -0.2, 0.45, hairC, nil, CFrame.Angles(0, 0, math.rad(side * 14)))
			onHead(Vector3.new(0.8, 1.7, 0.8), side * 1.8, -1.5, 0.5, hairDark, nil, CFrame.Angles(0, 0, math.rad(side * 4)))
		end
	elseif style == "Ponytail" then
		onHead(Vector3.new(0.5, 0.5, 0.5), 0, 0.55, 1.28, accent)
		onHead(Vector3.new(0.85, 1.6, 0.85), 0, 0, 1.6, hairC, nil, CFrame.Angles(math.rad(25), 0, 0))
		onHead(Vector3.new(0.7, 1.5, 0.7), 0, -1.1, 1.85, hairDark, nil, CFrame.Angles(math.rad(10), 0, 0))
	elseif style == "Bun" then
		onHead(Vector3.new(1.15, 1.15, 1.15), 0, 1.5, 0.6, hairC)
		onHead(Vector3.new(1.25, 0.18, 0.4), 0, 1.5, 0.6, accent, nil, nil, false)
	else -- Short：後面翹兩撮
		for _, side in ipairs({ -1, 1 }) do
			onHead(Vector3.new(0.5, 0.95, 0.45), side * 0.4, -0.75, 0.9, hairDark, nil, CFrame.Angles(math.rad(25), 0, math.rad(side * 20)))
		end
	end
	onHead(Vector3.new(0.18, 0.95, 0.22), 0.25, 1.6, -0.15, hairC, nil, CFrame.Angles(0, 0, math.rad(-30))) -- 呆毛
	onHead(Vector3.new(0.15, 0.5, 0.18), 0.55, 1.95, -0.15, hairC, nil, CFrame.Angles(0, 0, math.rad(-75)))

	------------------------------------------------------------
	-- 配件
	------------------------------------------------------------
	for _, acc in ipairs(look.Accessories or {}) do
		if acc == "Headband" then
			onHead(Vector3.new(2.68, 0.38, 2.64), 0, 0.66, 0.2, accent)
			onHead(Vector3.new(0.72, 0.38, 0.06), 0, 0.66, -1.12, METAL, { Material = Enum.Material.Metal }, nil, false)
			onHead(Vector3.new(0.25, 0.9, 0.1), 0.25, 0.25, 1.48, accent, nil, CFrame.Angles(0, 0, math.rad(15)))
			onHead(Vector3.new(0.25, 0.9, 0.1), -0.25, 0.25, 1.48, accent, nil, CFrame.Angles(0, 0, math.rad(-15)))
		elseif acc == "WitchHat" then
			onHead(Vector3.new(3.8, 0.18, 3.8), 0, 1.3, 0.15, accent)                                          -- 帽簷
			onHead(Vector3.new(2.05, 1.2, 2.05), 0, 1.75, 0.15, accent)
			onHead(Vector3.new(2.1, 0.3, 2.1), 0, 1.5, 0.15, GOLD)
			onHead(Vector3.new(1.4, 1.3, 1.4), 0, 2.45, 0.28, accent, nil, CFrame.Angles(math.rad(-10), 0, 0))
			onHead(Vector3.new(0.85, 1.2, 0.85), 0, 3.15, 0.52, accent, nil, CFrame.Angles(math.rad(-25), 0, 0))
			onHead(Vector3.new(0.45, 0.9, 0.45), 0, 3.65, 0.85, accent, nil, CFrame.Angles(math.rad(-45), 0, 0))
			onHead(Vector3.new(0.38, 0.38, 0.38), 0, 3.95, 1.15, GOLD, { Material = Enum.Material.Neon })
		elseif acc == "Horns" then
			for _, side in ipairs({ -1, 1 }) do
				onHead(Vector3.new(0.34, 0.85, 0.34), side * 0.72, 1.5, -0.05, accent, { Material = Enum.Material.Neon },
					CFrame.Angles(math.rad(-20), 0, math.rad(-side * 25)))
				onHead(Vector3.new(0.24, 0.65, 0.24), side * 0.98, 2.0, 0.1, accent, { Material = Enum.Material.Neon },
					CFrame.Angles(math.rad(-40), 0, math.rad(-side * 45)))
			end
		elseif acc == "Crown" then
			onHead(Vector3.new(1.5, 0.3, 1.5), 0, 1.55, 0.1, GOLD, { Material = Enum.Material.Neon }, nil, false)
			for i = 0, 4 do
				local a = i * math.pi * 2 / 5
				onHead(Vector3.new(0.26, 0.6, 0.26), math.cos(a) * 0.64, 1.85, 0.1 + math.sin(a) * 0.64, GOLD, { Material = Enum.Material.Neon })
			end
			onHead(Vector3.new(0.3, 0.3, 0.3), 0, 1.6, -0.66, accent, { Material = Enum.Material.Neon })
		elseif acc == "Halo" then
			onHead(Vector3.new(0.12, 2.0, 2.0), 0, 2.25, 0.1, accent,
				{ Shape = Enum.PartType.Cylinder, Material = Enum.Material.Neon, Transparency = 0.2 }, VERTICAL, false)
		elseif acc == "Mask" then
			onHead(Vector3.new(2.38, 1.0, 2.24), 0, -0.68, 0, DARK)
		elseif acc == "FoxEars" then
			for _, side in ipairs({ -1, 1 }) do
				onHead(Vector3.new(0.62, 1.0, 0.32), side * 0.74, 1.5, 0.1, hairC, nil, CFrame.Angles(0, 0, math.rad(-side * 15)))
				onHead(Vector3.new(0.34, 0.6, 0.1), side * 0.74, 1.45, -0.06, Color3.fromRGB(255, 170, 180), nil, CFrame.Angles(0, 0, math.rad(-side * 15)))
			end
		elseif acc == "FoxTails" then
			for i = -2, 2 do
				local p = round(newPart(model, Vector3.new(0.75, 2.5, 0.75), at(i * 0.35, 1.9, 0.9) * CFrame.Angles(math.rad(-40), 0, math.rad(i * 22)) * CFrame.new(0, 1, 0), hairC))
				weld(torso, p)
				weld(torso, round(newPart(model, Vector3.new(0.7, 0.7, 0.7), p.CFrame * CFrame.new(0, 1.05, 0), Color3.new(1, 1, 1))))
			end
		elseif acc == "MerchantHat" then
			onHead(Vector3.new(3.1, 0.2, 3.1), 0, 1.4, 0.15, accent)
			onHead(Vector3.new(1.55, 0.7, 1.55), 0, 1.75, 0.15, accent)
			onHead(Vector3.new(1.6, 0.16, 1.6), 0, 1.55, 0.15, GOLD)
		elseif acc == "CaptainHat" then
			onHead(Vector3.new(2.8, 0.3, 2.3), 0, 1.4, 0.15, DARK)
			onHead(Vector3.new(2.1, 0.85, 1.75), 0, 1.85, 0.15, DARK, nil, nil, false)
			onHead(Vector3.new(2.12, 0.12, 1.77), 0, 1.5, 0.15, accent, nil, nil, false)
			onHead(Vector3.new(0.5, 0.5, 0.06), 0, 1.85, -0.74, accent, { Material = Enum.Material.Neon })
		elseif acc == "Goggles" then
			onHead(Vector3.new(2.56, 0.24, 2.52), 0, 0.85, 0.2, DARK)
			for _, x in ipairs({ -0.45, 0.45 }) do
				local lens = CFrame.Angles(math.rad(-30), math.rad(90), 0)
				onHead(Vector3.new(0.14, 0.62, 0.62), x, 1.0, -0.86, accent, { Shape = Enum.PartType.Cylinder }, lens, false)
				onHead(Vector3.new(0.15, 0.46, 0.46), x, 1.0, -0.88, Color3.fromRGB(140, 220, 255), { Shape = Enum.PartType.Cylinder, Material = Enum.Material.Glass, Transparency = 0.3 }, lens, false)
			end
		elseif acc == "Cape" then
			onTorso(Vector3.new(2.0, 2.6, 0.15), 0, 1.85, 0.6, accent)
			onTorso(Vector3.new(2.0, 0.3, 0.6), 0, 2.95, 0.35, accent)
			onTorso(Vector3.new(2.02, 0.12, 0.16), 0, 0.6, 0.6, GOLD)
		elseif acc == "Scarf" then
			onTorso(Vector3.new(1.7, 0.42, 1.05), 0, 2.88, 0, accent, nil, nil, true)
			onTorso(Vector3.new(0.4, 1.3, 0.12), 0.4, 2.3, 0.62, accent, nil, CFrame.Angles(math.rad(10), 0, math.rad(10)))
		end
	end

	------------------------------------------------------------
	-- 武器
	------------------------------------------------------------
	local function onArm(arm, size, x, y, z, color, props, rot)
		local p = newPart(model, size, at(x, y, z) * (rot or CFrame.new()), color, props)
		weld(arm, p)
		return p
	end
	local R, L = arms[1], arms[-1]
	local w = def.Weapon
	local glow = def.EffectColor or accent
	if w == "Katana" then
		onArm(R, Vector3.new(0.14, 0.32, 3.6), 1.05, 1.5, -2.05, METAL, { Material = Enum.Material.Metal }, CFrame.Angles(math.rad(-6), 0, 0))
		onArm(R, Vector3.new(0.05, 0.12, 3.5), 1.05, 1.62, -2.05, glow, { Material = Enum.Material.Neon }, CFrame.Angles(math.rad(-6), 0, 0))
		onArm(R, Vector3.new(0.55, 0.12, 0.55), 1.05, 1.42, -0.25, GOLD, { Shape = Enum.PartType.Cylinder }, CFrame.Angles(0, math.rad(90), 0))
		onArm(R, Vector3.new(0.2, 0.22, 0.7), 1.05, 1.42, 0.15, DARK)
	elseif w == "Greatsword" then
		onArm(R, Vector3.new(0.25, 0.8, 4.2), 1.05, 1.5, -2.4, METAL, { Material = Enum.Material.Metal })
		onArm(R, Vector3.new(0.27, 0.3, 4.0), 1.05, 1.5, -2.4, glow, { Material = Enum.Material.Neon, Transparency = 0.3 })
		onArm(R, Vector3.new(1.2, 0.25, 0.3), 1.05, 1.45, -0.25, GOLD)
		onArm(R, Vector3.new(0.25, 0.25, 0.8), 1.05, 1.42, 0.2, DARK)
	elseif w == "Dagger" then
		for _, arm in ipairs({ R, L }) do
			local x = arm == R and 1.05 or -1.05
			onArm(arm, Vector3.new(0.1, 0.25, 1.3), x, 1.4, -0.85, METAL, { Material = Enum.Material.Metal })
			onArm(arm, Vector3.new(0.3, 0.1, 0.2), x, 1.4, -0.2, glow)
		end
	elseif w == "Spear" then
		onArm(R, Vector3.new(0.18, 5.2, 0.18), 1.05, 2.4, -0.3, Color3.fromRGB(150, 110, 70))
		onArm(R, Vector3.new(0.3, 0.9, 0.12), 1.05, 5.3, -0.3, METAL, { Material = Enum.Material.Metal })
		onArm(R, Vector3.new(0.4, 0.2, 0.4), 1.05, 4.8, -0.3, accent)
	elseif w == "Scythe" then
		onArm(R, Vector3.new(0.2, 5.4, 0.2), 1.05, 2.5, -0.35, DARK)
		onArm(R, Vector3.new(0.15, 0.6, 3.0), 1.05, 5.0, -1.6, glow, { Material = Enum.Material.Neon }, CFrame.Angles(math.rad(-15), 0, 0))
		onArm(R, Vector3.new(0.17, 0.3, 3.0), 1.05, 5.25, -1.55, METAL, { Material = Enum.Material.Metal }, CFrame.Angles(math.rad(-15), 0, 0))
	elseif w == "Bow" then
		onArm(L, Vector3.new(0.16, 1.9, 0.22), -1.05, 2.5, -0.55, Color3.fromRGB(130, 85, 45), nil, CFrame.Angles(math.rad(-15), 0, 0))
		onArm(L, Vector3.new(0.16, 1.9, 0.22), -1.05, 1.3, -0.55, Color3.fromRGB(130, 85, 45), nil, CFrame.Angles(math.rad(15), 0, 0))
		onArm(L, Vector3.new(0.04, 3.4, 0.04), -1.05, 1.9, -0.25, Color3.new(1, 1, 1))
		onArm(L, Vector3.new(0.25, 0.3, 0.3), -1.05, 1.9, -0.6, glow, { Material = Enum.Material.Neon })
		onTorso(Vector3.new(0.5, 1.6, 0.5), -0.4, 2.4, 0.6, Color3.fromRGB(120, 80, 45), nil, CFrame.Angles(0, 0, math.rad(25))) -- 箭筒
	elseif w == "Staff" then
		onArm(R, Vector3.new(0.22, 4.4, 0.22), 1.05, 2.6, -0.35, Color3.fromRGB(110, 70, 40))
		onArm(R, Vector3.new(0.9, 0.9, 0.9), 1.05, 4.95, -0.35, glow, { Shape = Enum.PartType.Ball, Material = Enum.Material.Neon })
		onArm(R, Vector3.new(0.12, 1.2, 1.2), 1.05, 4.95, -0.35, GOLD, { Shape = Enum.PartType.Cylinder }, CFrame.Angles(0, math.rad(90), 0))
	elseif w == "Fan" then
		for i = -3, 3 do
			onArm(R, Vector3.new(0.06, 1.3, 0.28), 1.05, 1.9, -0.45, i % 2 == 0 and accent or Color3.new(1, 1, 1), nil,
				CFrame.Angles(math.rad(i * 14), 0, 0) * CFrame.new(0, 0.5, 0))
		end
	elseif w == "Cannon" then
		onArm(R, Vector3.new(0.9, 0.9, 2.6), 1.2, 1.6, -0.8, Color3.fromRGB(90, 90, 100), { Material = Enum.Material.Metal })
		onArm(R, Vector3.new(1.0, 1.0, 0.25), 1.2, 1.6, -2.05, accent)
		onArm(R, Vector3.new(0.55, 0.55, 0.1), 1.2, 1.6, -2.2, glow, { Material = Enum.Material.Neon })
	elseif w == "Fists" then
		for side, arm in pairs(arms) do
			round(onArm(arm, Vector3.new(0.8, 0.75, 0.8), side * 1.05, 1.4, 0, accent))
			round(onArm(arm, Vector3.new(0.72, 0.18, 0.72), side * 1.05, 1.7, 0, METAL, { Material = Enum.Material.Metal }))
		end
	end

	------------------------------------------------------------
	-- 稀有度光效
	------------------------------------------------------------
	if not opts.Ghost and not opts.NoFx then
		if Config.HighRarity[def.Rarity] then
			if def.Rarity ~= "Legendary" then
				local light = Instance.new("PointLight")
				light.Color = rar.Color
				light.Range = 8
				light.Brightness = 1.5
				light.Shadows = false
				light.Parent = platform
			end
			local sparkle = Instance.new("ParticleEmitter")
			sparkle.Color = ColorSequence.new(rar.Color)
			sparkle.LightEmission = 1
			sparkle.Rate = def.Rarity == "Legendary" and 2 or 6
			sparkle.Lifetime = NumberRange.new(1, 1.6)
			sparkle.Speed = NumberRange.new(1.5, 3.5)
			sparkle.Size = NumberSequence.new(0.35, 0)
			sparkle.SpreadAngle = Vector2.new(25, 25)
			sparkle.Parent = platform
		end
	end

	model:SetAttribute("Weapon", w)
	model:SetAttribute("Anim", TDModels.AnimType[w] or "Idle")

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

-- 給 ViewportFrame 用的頭像：回傳 model 與建議的鏡頭位置
function TDModels.Portrait(viewport, name, mode)
	local model = TDModels.BuildUnit(name, CFrame.new(), { Static = true, NoFx = true })
	if mode ~= "Full" then
		-- 頭像只看得到胸口以上，下面的零件直接刪掉（介面比較不卡）
		for _, p in ipairs(model:GetDescendants()) do
			if p:IsA("BasePart") and p.Name ~= "Root" and p.Position.Y + p.Size.Magnitude / 2 < 2.3 then p:Destroy() end
		end
	end
	model.Parent = viewport
	local cam = Instance.new("Camera")
	cam.FieldOfView = 35
	if mode == "Full" then
		cam.CFrame = CFrame.lookAt(Vector3.new(2.5, 3.8, -10.5), Vector3.new(0, 2.9, 0))
	else
		cam.CFrame = CFrame.lookAt(Vector3.new(1.3, 4.4, -6.2), Vector3.new(0, 3.8, 0))
	end
	cam.Parent = viewport
	viewport.CurrentCamera = cam
	viewport.Ambient = Color3.fromRGB(200, 190, 210)
	viewport.LightColor = Color3.new(1, 1, 1)
	viewport.LightDirection = Vector3.new(-0.5, -1, 0.6)
	return model, cam
end

return TDModels
