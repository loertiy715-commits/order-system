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
	-- 下半身（依服裝）
	------------------------------------------------------------
	local legColor = main
	if outfit == "Dress" then legColor = SKIN end
	for _, x in ipairs({ -0.36, 0.36 }) do
		weld(root, newPart(model, Vector3.new(0.56, 1.1, 0.56), at(x, 1.0, 0), legColor))
		-- 靴子
		weld(root, newPart(model, Vector3.new(0.64, 0.42, 0.82), at(x, 0.52, -0.08), darker(main, 0.45)))
		weld(root, newPart(model, Vector3.new(0.66, 0.1, 0.84), at(x, 0.75, -0.08), accent))
		if outfit == "Ninja" then
			weld(root, newPart(model, Vector3.new(0.6, 0.15, 0.6), at(x, 1.15, 0), accent))
		end
	end

	------------------------------------------------------------
	-- 身體
	------------------------------------------------------------
	local torso = newPart(model, Vector3.new(1.6, 1.4, 0.9), at(0, 2.2, 0), main, { Name = "Torso" })
	motor(root, "Body", root, torso, at(0, 2.2, 0))
	local function onTorso(size, x, y, z, color, props, rot)
		local p = newPart(model, size, at(x, y, z) * (rot or CFrame.new()), color, props)
		weld(torso, p)
		return p
	end
	-- 脖子
	onTorso(Vector3.new(0.6, 0.3, 0.6), 0, 2.95, 0, SKIN)

	if outfit == "Uniform" then
		onTorso(Vector3.new(0.5, 1.2, 0.05), 0, 2.25, -0.46, SHIRT)
		onTorso(Vector3.new(0.18, 0.8, 0.05), 0, 2.3, -0.49, accent)       -- 領帶
		onTorso(Vector3.new(1.62, 0.25, 0.92), 0, 1.62, 0, darker(main, 0.6)) -- 皮帶
		onTorso(Vector3.new(1.65, 0.5, 0.95), 0, 1.35, 0, darker(main, 0.8))
	elseif outfit == "Kimono" then
		onTorso(Vector3.new(0.12, 1.2, 0.05), -0.15, 2.3, -0.46, SHIRT, nil, CFrame.Angles(0, 0, math.rad(-25)))
		onTorso(Vector3.new(1.66, 0.4, 0.96), 0, 1.7, 0, accent)              -- 腰帶
		onTorso(Vector3.new(0.6, 0.5, 0.3), 0, 1.75, 0.6, accent)             -- 背後的結
		onTorso(Vector3.new(1.9, 0.9, 1.15), 0, 1.15, 0, darker(main, 0.75))  -- 褲裙
	elseif outfit == "Robe" then
		onTorso(Vector3.new(1.66, 0.3, 0.96), 0, 1.65, 0, accent)
		onTorso(Vector3.new(2.0, 1.4, 1.3), 0, 0.95, 0, main)                 -- 長袍下擺
		onTorso(Vector3.new(2.02, 0.15, 1.32), 0, 0.3, 0, accent)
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
		onTorso(Vector3.new(2.1, 0.75, 1.35), 0, 1.25, 0, main)                -- 蓬裙
		onTorso(Vector3.new(2.15, 0.15, 1.4), 0, 0.92, 0, accent)
	end

	------------------------------------------------------------
	-- 手臂
	------------------------------------------------------------
	local arms = {}
	local wideSleeve = outfit == "Kimono" or outfit == "Robe"
	for _, side in ipairs({ -1, 1 }) do
		local arm = newPart(model, Vector3.new(0.5, 1.3, 0.5), at(side * 1.05, 2.2, 0), main, {
			Name = side == 1 and "RightArm" or "LeftArm",
		})
		local hand = newPart(model, Vector3.new(0.5, 0.4, 0.5), at(side * 1.05, 1.42, 0), SKIN)
		weld(arm, hand)
		if wideSleeve then
			weld(arm, newPart(model, Vector3.new(0.75, 0.6, 0.85), at(side * 1.08, 1.85, 0), main))
			weld(arm, newPart(model, Vector3.new(0.77, 0.12, 0.87), at(side * 1.08, 1.6, 0), accent))
		elseif outfit == "Armor" then
			weld(arm, newPart(model, Vector3.new(0.58, 0.5, 0.58), at(side * 1.05, 1.75, 0), accent, { Material = Enum.Material.Metal }))
		elseif outfit == "Ninja" then
			weld(arm, newPart(model, Vector3.new(0.54, 0.15, 0.54), at(side * 1.05, 1.75, 0), accent))
		else
			weld(arm, newPart(model, Vector3.new(0.54, 0.12, 0.54), at(side * 1.05, 1.68, 0), SHIRT))
		end
		motor(root, side == 1 and "RShoulder" or "LShoulder", torso, arm, at(side * 1.05, 2.75, 0))
		arms[side] = arm
	end

	------------------------------------------------------------
	-- 頭
	------------------------------------------------------------
	local headCF = at(0, 3.95, 0)
	local head = newPart(model, Vector3.new(2.0, 1.85, 1.85), headCF, SKIN, { Name = "Head" })
	motor(root, "Neck", torso, head, at(0, 3.0, 0))
	local function onHead(size, x, y, z, color, props, rot)
		local p = newPart(model, size, headCF * CFrame.new(x, y, z) * (rot or CFrame.new()), color, props)
		weld(head, p)
		return p
	end

	-- 大眼睛（外框 / 虹膜 / 瞳孔 / 兩個高光）+ 眉毛
	local eyeC = look.Eye or Color3.fromRGB(60, 60, 80)
	for _, x in ipairs({ -0.43, 0.43 }) do
		onHead(Vector3.new(0.48, 0.68, 0.08), x, -0.08, -0.92, DARK)
		onHead(Vector3.new(0.36, 0.5, 0.06), x, -0.13, -0.95, eyeC)
		onHead(Vector3.new(0.36, 0.2, 0.05), x, -0.28, -0.965, eyeC:Lerp(Color3.new(1, 1, 1), 0.35), { Transparency = 0.2 })
		onHead(Vector3.new(0.16, 0.24, 0.04), x, -0.1, -0.98, DARK)
		onHead(Vector3.new(0.15, 0.15, 0.03), x + 0.08, 0.06, -0.995, Color3.new(1, 1, 1), { Material = Enum.Material.Neon })
		onHead(Vector3.new(0.07, 0.07, 0.03), x - 0.09, -0.27, -0.995, Color3.new(1, 1, 1), { Material = Enum.Material.Neon })
		onHead(Vector3.new(0.4, 0.07, 0.05), x, 0.38, -0.93, darker(hairC, 0.6), nil, CFrame.Angles(0, 0, math.rad(x > 0 and -8 or 8)))
		if look.Blush then
			onHead(Vector3.new(0.36, 0.13, 0.04), x * 1.42, -0.5, -0.93, Color3.fromRGB(255, 150, 165), { Transparency = 0.2 })
		end
	end
	onHead(Vector3.new(0.28, 0.07, 0.04), 0, -0.58, -0.93, Color3.fromRGB(150, 60, 60)) -- 嘴
	for _, x in ipairs({ -1, 1 }) do
		onHead(Vector3.new(0.15, 0.45, 0.35), x * 1.04, -0.1, 0, SKIN) -- 耳朵
	end

	-- 頭髮基本形狀
	onHead(Vector3.new(2.2, 0.7, 2.05), 0, 0.95, 0.05, hairC)
	onHead(Vector3.new(2.2, 1.6, 0.5), 0, 0.15, 0.88, hairC)
	for i, x in ipairs({ -0.7, -0.25, 0.25, 0.7 }) do
		onHead(Vector3.new(0.55, 0.6 + (i % 2) * 0.15, 0.25), x, 0.55 - (i % 2) * 0.08, -0.94, hairC, nil, CFrame.Angles(0, 0, math.rad(-x * 18)))
	end
	for _, x in ipairs({ -1, 1 }) do
		onHead(Vector3.new(0.28, 1.25, 1.05), x * 1.08, 0.15, -0.15, hairC)
		onHead(Vector3.new(0.25, 0.6, 0.35), x * 1.02, -0.6, -0.55, hairC) -- 鬢角
	end

	local style = look.Hair or "Short"
	if style == "Spiky" then
		for _, a in ipairs({ -60, -35, -10, 15, 40, 60 }) do
			onHead(Vector3.new(0.55, 1.2, 0.55), math.sin(math.rad(a)) * 0.95, 1.35, 0.25, hairC, nil,
				CFrame.Angles(math.rad(-20), 0, math.rad(-a)))
		end
		onHead(Vector3.new(0.6, 1.1, 0.6), 0, 0.9, 1.1, hairC, nil, CFrame.Angles(math.rad(50), 0, 0))
	elseif style == "Long" then
		onHead(Vector3.new(2.2, 3.2, 0.5), 0, -0.7, 0.9, hairC)
		for _, x in ipairs({ -1, 1 }) do
			onHead(Vector3.new(0.32, 2.4, 0.9), x * 1.1, -0.5, 0.15, hairC)
		end
	elseif style == "Twintail" then
		for _, x in ipairs({ -1, 1 }) do
			onHead(Vector3.new(0.5, 0.5, 0.5), x * 1.15, 0.75, 0.4, accent, { Shape = Enum.PartType.Ball })
			onHead(Vector3.new(0.85, 1.6, 0.85), x * 1.55, -0.1, 0.5, hairC, nil, CFrame.Angles(0, 0, math.rad(x * 12)))
			onHead(Vector3.new(0.7, 1.4, 0.7), x * 1.75, -1.3, 0.55, hairC, nil, CFrame.Angles(0, 0, math.rad(x * 5)))
		end
	elseif style == "Ponytail" then
		onHead(Vector3.new(0.45, 0.45, 0.45), 0, 0.6, 1.1, accent, { Shape = Enum.PartType.Ball })
		onHead(Vector3.new(0.75, 1.4, 0.75), 0, 0.1, 1.45, hairC, nil, CFrame.Angles(math.rad(25), 0, 0))
		onHead(Vector3.new(0.6, 1.3, 0.6), 0, -0.9, 1.75, hairC, nil, CFrame.Angles(math.rad(10), 0, 0))
	elseif style == "Bun" then
		onHead(Vector3.new(1.05, 1.05, 1.05), 0, 1.4, 0.55, hairC, { Shape = Enum.PartType.Ball })
		onHead(Vector3.new(1.2, 0.15, 0.15), 0, 1.45, 0.55, accent)
	end
	onHead(Vector3.new(0.28, 0.85, 0.28), 0.3, 1.55, -0.2, hairC, nil, CFrame.Angles(0, 0, math.rad(-30))) -- 呆毛

	------------------------------------------------------------
	-- 配件
	------------------------------------------------------------
	for _, acc in ipairs(look.Accessories or {}) do
		if acc == "Headband" then
			onHead(Vector3.new(2.25, 0.3, 2.1), 0, 0.5, 0, accent)
			onHead(Vector3.new(0.7, 0.4, 0.05), 0, 0.5, -1.06, METAL, { Material = Enum.Material.Metal })
			onHead(Vector3.new(0.25, 0.9, 0.1), 0.25, 0.1, 1.12, accent, nil, CFrame.Angles(0, 0, math.rad(15)))
			onHead(Vector3.new(0.25, 0.9, 0.1), -0.25, 0.1, 1.12, accent, nil, CFrame.Angles(0, 0, math.rad(-15)))
		elseif acc == "WitchHat" then
			onHead(Vector3.new(0.15, 3.5, 3.5), 0, 1.3, 0, accent, { Shape = Enum.PartType.Cylinder }, VERTICAL)
			onHead(Vector3.new(2.0, 0.9, 2.0), 0, 1.8, 0, accent)
			onHead(Vector3.new(2.02, 0.2, 2.02), 0, 1.45, 0, GOLD)
			onHead(Vector3.new(1.35, 0.9, 1.35), 0, 2.6, 0.1, accent, nil, CFrame.Angles(math.rad(-8), 0, 0))
			onHead(Vector3.new(0.7, 0.9, 0.7), 0, 3.35, 0.35, accent, nil, CFrame.Angles(math.rad(-20), 0, 0))
			onHead(Vector3.new(0.35, 0.35, 0.35), 0, 3.85, 0.6, GOLD, { Shape = Enum.PartType.Ball, Material = Enum.Material.Neon })
		elseif acc == "Horns" then
			for _, x in ipairs({ -1, 1 }) do
				onHead(Vector3.new(0.32, 0.8, 0.32), x * 0.7, 1.4, -0.1, accent, { Material = Enum.Material.Neon },
					CFrame.Angles(math.rad(-20), 0, math.rad(-x * 25)))
				onHead(Vector3.new(0.24, 0.6, 0.24), x * 0.95, 1.9, 0.05, accent, { Material = Enum.Material.Neon },
					CFrame.Angles(math.rad(-40), 0, math.rad(-x * 45)))
			end
		elseif acc == "Crown" then
			onHead(Vector3.new(1.45, 0.3, 1.45), 0, 1.4, 0, GOLD, { Material = Enum.Material.Neon })
			for i = 0, 4 do
				local a = i * math.pi * 2 / 5
				onHead(Vector3.new(0.25, 0.55, 0.25), math.cos(a) * 0.62, 1.7, math.sin(a) * 0.62, GOLD, { Material = Enum.Material.Neon })
			end
			onHead(Vector3.new(0.3, 0.3, 0.3), 0, 1.45, -0.72, accent, { Shape = Enum.PartType.Ball, Material = Enum.Material.Neon })
		elseif acc == "Halo" then
			onHead(Vector3.new(0.12, 1.9, 1.9), 0, 2.05, 0, accent,
				{ Shape = Enum.PartType.Cylinder, Material = Enum.Material.Neon, Transparency = 0.2 }, VERTICAL)
		elseif acc == "Mask" then
			onHead(Vector3.new(2.02, 0.78, 0.1), 0, -0.5, -0.93, DARK)
		elseif acc == "FoxEars" then
			for _, x in ipairs({ -1, 1 }) do
				onHead(Vector3.new(0.55, 0.85, 0.25), x * 0.68, 1.4, 0, hairC, nil, CFrame.Angles(0, 0, math.rad(-x * 15)))
				onHead(Vector3.new(0.3, 0.5, 0.1), x * 0.68, 1.35, -0.15, Color3.fromRGB(255, 170, 180), nil, CFrame.Angles(0, 0, math.rad(-x * 15)))
			end
		elseif acc == "FoxTails" then
			for i = -2, 2 do
				local p = newPart(model, Vector3.new(0.6, 2.4, 0.6), at(i * 0.35, 1.9, 0.9) * CFrame.Angles(math.rad(-40), 0, math.rad(i * 22)) * CFrame.new(0, 1, 0), hairC)
				weld(torso, p)
				local tip = newPart(model, Vector3.new(0.62, 0.5, 0.62), p.CFrame * CFrame.new(0, 1.1, 0), Color3.new(1, 1, 1))
				weld(torso, tip)
			end
		elseif acc == "MerchantHat" then
			onHead(Vector3.new(0.2, 2.9, 2.9), 0, 1.35, 0, accent, { Shape = Enum.PartType.Cylinder }, VERTICAL)
			onHead(Vector3.new(1.45, 0.65, 1.45), 0, 1.65, 0, accent)
			onHead(Vector3.new(1.47, 0.15, 1.47), 0, 1.45, 0, GOLD)
		elseif acc == "CaptainHat" then
			onHead(Vector3.new(2.6, 0.25, 2.0), 0, 1.3, 0, DARK)
			onHead(Vector3.new(2.0, 0.8, 1.6), 0, 1.75, 0, DARK)
			onHead(Vector3.new(2.62, 0.1, 2.02), 0, 1.42, 0, accent)
			onHead(Vector3.new(0.5, 0.5, 0.05), 0, 1.75, -0.82, accent, { Material = Enum.Material.Neon })
		elseif acc == "Goggles" then
			onHead(Vector3.new(2.25, 0.22, 2.1), 0, 0.6, 0, DARK)
			for _, x in ipairs({ -0.45, 0.45 }) do
				onHead(Vector3.new(0.12, 0.6, 0.6), x, 0.75, -0.95, accent, { Shape = Enum.PartType.Cylinder }, CFrame.Angles(0, math.rad(90), 0))
				onHead(Vector3.new(0.13, 0.45, 0.45), x, 0.75, -0.97, Color3.fromRGB(140, 220, 255), { Shape = Enum.PartType.Cylinder, Material = Enum.Material.Glass, Transparency = 0.3 }, CFrame.Angles(0, math.rad(90), 0))
			end
		elseif acc == "Cape" then
			onTorso(Vector3.new(2.0, 2.6, 0.15), 0, 1.85, 0.6, accent)
			onTorso(Vector3.new(2.0, 0.3, 0.6), 0, 2.95, 0.35, accent)
			onTorso(Vector3.new(2.02, 0.12, 0.16), 0, 0.6, 0.6, GOLD)
		elseif acc == "Scarf" then
			onTorso(Vector3.new(1.8, 0.45, 1.1), 0, 2.88, 0, accent)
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
			onArm(arm, Vector3.new(0.78, 0.68, 0.78), side * 1.05, 1.38, 0, accent)
			onArm(arm, Vector3.new(0.8, 0.15, 0.8), side * 1.05, 1.62, 0, METAL, { Material = Enum.Material.Metal })
		end
	end

	------------------------------------------------------------
	-- 稀有度光效
	------------------------------------------------------------
	if not opts.Ghost and not opts.NoFx then
		if Config.HighRarity[def.Rarity] then
			local light = Instance.new("PointLight")
			light.Color = rar.Color
			light.Range = 12
			light.Brightness = 2
			light.Parent = platform
			local sparkle = Instance.new("ParticleEmitter")
			sparkle.Color = ColorSequence.new(rar.Color)
			sparkle.LightEmission = 1
			sparkle.Rate = def.Rarity == "Legendary" and 4 or 14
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
	model.Parent = viewport
	local cam = Instance.new("Camera")
	cam.FieldOfView = 35
	if mode == "Full" then
		cam.CFrame = CFrame.lookAt(Vector3.new(2.5, 3.6, -9.5), Vector3.new(0, 2.8, 0))
	else
		cam.CFrame = CFrame.lookAt(Vector3.new(1.2, 4.3, -5.2), Vector3.new(0, 3.7, 0))
	end
	cam.Parent = viewport
	viewport.CurrentCamera = cam
	viewport.Ambient = Color3.fromRGB(200, 190, 210)
	viewport.LightColor = Color3.new(1, 1, 1)
	viewport.LightDirection = Vector3.new(-0.5, -1, 0.6)
	return model, cam
end

return TDModels
