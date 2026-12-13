-- TDModels (ModuleScript)  ReplicatedStorage
-- 用 Part 拼出原創動漫角色：Roblox 人偶比例，有手肘和膝蓋，每種武器有自己的帥氣站姿。
-- 伺服器（戰場上的角色）和玩家端（頭像 / 展示畫面）共用。

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage:WaitForChild("TDConfig"))

local TDModels = {}

local SKIN = Color3.fromRGB(255, 224, 196)
local SHIRT = Color3.fromRGB(245, 245, 250)
local WHITE = Color3.new(1, 1, 1)
local GOLD = Color3.fromRGB(255, 205, 70)
local METAL = Color3.fromRGB(205, 215, 228)
local DARK = Color3.fromRGB(30, 26, 36)
local WOOD = Color3.fromRGB(120, 80, 45)
local VERTICAL = CFrame.Angles(0, 0, math.rad(90)) -- 圓柱轉成直立
local ALONG_Z = CFrame.Angles(0, math.rad(90), 0)  -- 圓柱轉成前後方向
local rad = math.rad

local function A(x, y, z)
	return CFrame.Angles(rad(x or 0), rad(y or 0), rad(z or 0))
end

local function darker(c, k)
	k = k or 0.7
	return Color3.new(c.R * k, c.G * k, c.B * k)
end

local function newPart(parent, size, cf, color, props, class)
	local p = Instance.new(class or "Part")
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

-- 球形 Mesh：方塊變成橢圓球（ViewportFrame 也看得到）
local function round(p)
	local m = Instance.new("SpecialMesh")
	m.MeshType = Enum.MeshType.Sphere
	m.Parent = p
	return p
end

-- 動作類型（TDFx 依這個決定攻擊動作）
TDModels.AnimType = {
	Katana = "Swing", Greatsword = "Swing", Dagger = "Swing", Spear = "Swing", Scythe = "Swing",
	Bow = "Aim", Cannon = "Aim", Staff = "Cast", Fan = "Cast", Fists = "Punch", None = "Idle",
}

----------------------------------------------------------------
-- 骨架（站直時的關節位置；角色面向 -Z，+X 是角色的右手邊）
-- Root(固定) ─Body→ 下半身 ─Waist→ 上半身 ─Neck→ 頭
--                    │                 ├RShoulder→ 右上臂 ─RElbow→ 右前臂+手
--                    │                 └LShoulder→ 左上臂 ─LElbow→ 左前臂+手
--                    ├RHip→ 右大腿 ─RKnee→ 右小腿+鞋
--                    └LHip→ 左大腿 ─LKnee→ 左小腿+鞋
----------------------------------------------------------------
local BONES = {
	{ "Body", "Root", Vector3.new(0, 2.3, 0) },
	{ "Waist", "Body", Vector3.new(0, 2.72, 0) },
	{ "Neck", "Waist", Vector3.new(0, 4.07, 0) },
	{ "RShoulder", "Waist", Vector3.new(1.3, 3.82, 0) },
	{ "RElbow", "RShoulder", Vector3.new(1.3, 2.9, 0) },
	{ "LShoulder", "Waist", Vector3.new(-1.3, 3.82, 0) },
	{ "LElbow", "LShoulder", Vector3.new(-1.3, 2.9, 0) },
	{ "RHip", "Body", Vector3.new(0.47, 2.25, 0) },
	{ "RKnee", "RHip", Vector3.new(0.47, 1.3, 0) },
	{ "LHip", "Body", Vector3.new(-0.47, 2.25, 0) },
	{ "LKnee", "LHip", Vector3.new(-0.47, 1.3, 0) },
}
TDModels.Bones = BONES

-- 站姿（每種武器一種）。角度：X 正 = 往前抬，Z 正 = 往 +X 擺。
local POSES = {
	Katana = { -- 雙手握刀、刀尖朝前上方
		Body = CFrame.new(0, -0.07, 0), Waist = A(0, -15, 0), Neck = A(0, 12, 0),
		RShoulder = A(0, 12, 0) * A(32, 0, 8), RElbow = A(22),
		LShoulder = A(0, -25, 0) * A(45, 0, 0), LElbow = A(40),
		RHip = A(18, 0, 6), RKnee = A(-22), LHip = A(-12, 0, -6), LKnee = A(-8),
	},
	Greatsword = { -- 大劍扛在肩上、另一手叉腰
		Body = CFrame.new(0, -0.03, 0), Waist = A(0, 10, 0), Neck = A(-4, -12, 0),
		RShoulder = A(60, 0, 14), RElbow = A(110),
		LShoulder = A(0, 0, -38), LElbow = A(0, 0, 80),
		RHip = A(0, 0, 10), LHip = A(0, 0, -10),
	},
	Dagger = { -- 忍者低姿勢
		Body = CFrame.new(0, -0.36, 0), Waist = A(-18, 0, 0), Neck = A(14, 0, 0),
		RShoulder = A(45, 0, 35), RElbow = A(70), LShoulder = A(-25, 0, -45), LElbow = A(55),
		RHip = A(35, 0, 12), RKnee = A(-70), LHip = A(35, 0, -12), LKnee = A(-70),
	},
	Spear = { -- 長槍斜立在身旁
		Body = CFrame.new(0, -0.13, 0), Waist = A(0, -20, 0), Neck = A(0, 15, 0),
		RShoulder = A(15, 0, 22), RElbow = A(75), LShoulder = A(0, -25, 0) * A(55, 0, 0), LElbow = A(40),
		RHip = A(25, 0, 5), RKnee = A(-35), LHip = A(-15, 0, -5), LKnee = A(-15),
	},
	Bow = { -- 側身拉弓
		Waist = A(0, -25, 0), Neck = A(0, 25, 0),
		LShoulder = A(0, 25, 0) * A(90, 0, 0), LElbow = A(0),
		RShoulder = A(0, 25, 0) * A(85, 0, 0), RElbow = A(0, 0, -120),
		RHip = A(0, 0, 10), LHip = A(0, 0, -10),
	},
	Staff = { -- 法杖立在身旁、另一手施法
		Waist = A(0, 10, 0), Neck = A(0, -8, 0),
		RShoulder = A(10, 0, 14), RElbow = A(80), LShoulder = A(65, 0, -25), LElbow = A(30),
		RHip = A(0, 0, 6), LHip = A(5, 0, -8), LKnee = A(-10),
	},
	Fan = { -- 扇子高舉
		Waist = A(0, 15, 0), Neck = A(5, -10, 0),
		RShoulder = A(150, 0, 25), RElbow = A(25), LShoulder = A(30, 0, -10), LElbow = A(85),
		RHip = A(10, 0, 4), RKnee = A(-25), LHip = A(-5, 0, -8),
	},
	Cannon = { -- 手臂砲朝前
		Waist = A(0, -15, 0), Neck = A(0, 15, 0),
		RShoulder = A(0, 15, 0) * A(90, 0, 0), RElbow = A(0),
		LShoulder = A(0, -30, 0) * A(60, 0, 0), LElbow = A(45),
		RHip = A(0, 0, 10), LHip = A(0, 0, -10),
	},
	Fists = { -- 格鬥架式
		Body = CFrame.new(0, -0.07, 0), Waist = A(0, -20, 0), Neck = A(-5, 20, 0),
		RShoulder = A(0, 20, 0) * A(50, 0, 10), RElbow = A(95),
		LShoulder = A(0, -15, 0) * A(70, 0, 0), LElbow = A(45),
		RHip = A(20, 0, 12), RKnee = A(-35), LHip = A(-10, 0, -12), LKnee = A(-15),
	},
	Scythe = { -- 浮在空中、鐮刀立在身旁
		Body = CFrame.new(0, 0.35, 0), Waist = A(0, 15, 0), Neck = A(-10, -10, 0),
		RShoulder = A(30, 0, 42), RElbow = A(50), LShoulder = A(15, 0, -30), LElbow = A(30),
		RHip = A(-8, 0, 3), RKnee = A(-25), LHip = A(10, 0, -3), LKnee = A(-40),
	},
	None = { -- 雙手捧著錢袋
		Neck = A(5, 0, 8),
		RShoulder = A(45, 0, -18), RElbow = A(55), LShoulder = A(45, 0, 18), LElbow = A(55),
	},
}
TDModels.Poses = POSES

-- 攻擊動作：a = 0~1 的進度，回傳 { 骨頭名 = 疊加在站姿上的 CFrame }（TDFx 每格呼叫）
function TDModels.AttackPose(weapon, a)
	local k = math.sin(a * math.pi) -- 0 → 1 → 0
	local lunge = CFrame.new(0, 0, -0.45 * k)
	if weapon == "Katana" then
		local up = a < 0.4 and math.sin(a / 0.4 * math.pi / 2) or math.max(1 - (a - 0.4) / 0.6 * 1.8, -0.5) * (1 - a) / 0.6
		return { Body = lunge, Waist = A(0, -30 * k, 0), RShoulder = A(110 * up, 0, 0), LShoulder = A(90 * up, 0, 0) }
	elseif weapon == "Greatsword" then
		return { Body = lunge, Waist = A(-18 * k, 0, 0), RShoulder = A(55 * k, 0, 0), RElbow = A(-115 * k, 0, 0) }
	elseif weapon == "Dagger" then
		local r, l = math.sin(math.min(a * 2, 1) * math.pi), math.sin(math.max(a * 2 - 1, 0) * math.pi)
		return { Body = lunge, RShoulder = A(70 * r, 0, -30 * r), LShoulder = A(110 * l, 0, 40 * l), Waist = A(0, 25 * (r - l), 0) }
	elseif weapon == "Spear" then
		return { Body = CFrame.new(0, 0, -0.7 * k), RShoulder = A(65 * k, 0, -15 * k), Waist = A(0, 20 * k, 0) }
	elseif weapon == "Scythe" then
		return { Waist = A(0, 80 * k * (1 - 2 * a), 0), RShoulder = A(45 * k, 0, 0), Body = CFrame.new(0, 0.2 * k, 0) }
	elseif weapon == "Bow" then
		return { Body = CFrame.new(0, 0, 0.2 * k), RElbow = A(0, 0, 60 * k), Waist = A(6 * k, 0, 0) }
	elseif weapon == "Cannon" then
		return { Body = CFrame.new(0, 0, 0.35 * k), RShoulder = A(25 * k, 0, 0), Waist = A(8 * k, 0, 0) }
	elseif weapon == "Staff" then
		return { RShoulder = A(35 * k, 0, 0), LShoulder = A(50 * k, 0, 0), Body = CFrame.new(0, 0.3 * k, 0), Waist = A(-8 * k, 0, 0) }
	elseif weapon == "Fan" then
		return { RShoulder = A(-95 * k, 0, 0), Waist = A(0, -35 * k, 0), LShoulder = A(40 * k, 0, 0) }
	elseif weapon == "Fists" then
		local r, l = math.sin(math.min(a * 2, 1) * math.pi), math.sin(math.max(a * 2 - 1, 0) * math.pi)
		return {
			Body = CFrame.new(0, 0, -0.5 * (r + l)), Waist = A(0, 30 * r - 30 * l, 0),
			RShoulder = A(30 * r, 0, 0), RElbow = A(-90 * r, 0, 0), LShoulder = A(15 * l, 0, 0), LElbow = A(-55 * l, 0, 0),
		}
	end
	-- 招財商人：開心地跳一下
	return { Body = CFrame.new(0, 0.45 * k, 0), RShoulder = A(70 * k, 0, 20 * k), LShoulder = A(70 * k, 0, -20 * k) }
end

----------------------------------------------------------------
-- 角色模型
-- opts.Static：全部固定（ViewportFrame 用）
-- opts.Ghost ：半透明、不能被點（放置預覽用）
-- opts.Extra ：{ 骨頭名 = CFrame } 疊加在站姿上（預覽動作用）
----------------------------------------------------------------
function TDModels.BuildUnit(name, rootCF, opts)
	opts = opts or {}
	local def = Config.Units[name]
	local look = def.Look
	local rar = Config.Rarities[def.Rarity]
	local hairC = look.HairColor
	local hairDark = darker(hairC, 0.78)
	local main = look.Main
	local accent = look.Accent or rar.Color
	local outfit = look.Outfit or "Uniform"
	local w = def.Weapon
	local glow = def.EffectColor or accent
	local girl = look.Blush == true
	local skin = look.Skin or SKIN
	local high = def.Rarity == "Mythic" or def.Rarity == "Secret"

	local model = Instance.new("Model")
	model.Name = name

	local root = newPart(model, Vector3.new(0.4, 0.4, 0.4), rootCF, Color3.new(), {
		Name = "Root", Anchored = true, Transparency = 1, CanQuery = false,
	})
	model.PrimaryPart = root

	-- 算出每根骨頭擺好姿勢後的位置
	local pose = {}
	for k, v in pairs(POSES[w] or POSES.None) do pose[k] = v end
	for k, v in pairs(opts.Extra or {}) do pose[k] = (pose[k] or CFrame.new()) * v end
	local bones = { Root = { world = rootCF, joint = Vector3.new(), part = root } }
	for _, b in ipairs(BONES) do
		local parent = bones[b[2]]
		bones[b[1]] = {
			joint = b[3], parent = parent,
			world = parent.world * CFrame.new(b[3] - parent.joint) * (pose[b[1]] or CFrame.new()),
		}
	end

	-- 在骨頭上加零件。cf 用「站直時」的座標，會自動套上姿勢。
	-- 每根骨頭第一個加上的零件就是它的主零件（關節接在它上面）。
	local function add(boneName, size, cf, color, props, kind)
		local b = bones[boneName]
		if kind == "cyl" then
			props = props or {}
			props.Shape = Enum.PartType.Cylinder
		elseif kind == "orb" then
			props = props or {}
			props.Shape = Enum.PartType.Ball
		end
		local p = newPart(model, size, b.world * CFrame.new(-b.joint) * cf, color, props, kind == "wedge" and "WedgePart" or nil)
		if kind == "ball" then round(p) end
		if b.part then weld(b.part, p) else b.part = p end
		return p
	end
	local function at(x, y, z)
		return CFrame.new(x, y, z)
	end
	-- 尖刺（兩個楔形拼成的三角形）：頭髮、角、刀尖都用它
	local function spike(boneName, base, dir, normal, len, width, thick, color, props)
		local d = dir.Unit
		local n = (normal - d * normal:Dot(d)).Unit
		local z = -d
		local frame = CFrame.fromMatrix(base, n, z:Cross(n), z)
		add(boneName, Vector3.new(thick, width / 2, len), frame * CFrame.new(0, width / 4, -len / 2), color, props, "wedge")
		add(boneName, Vector3.new(thick, width / 2, len), frame * CFrame.new(0, -width / 4, -len / 2) * CFrame.Angles(0, 0, math.pi), color, props, "wedge")
	end

	------------------------------------------------------------
	-- 服裝顏色
	------------------------------------------------------------
	local pantsC = darker(main, 0.55)
	if outfit == "Ninja" or outfit == "Robe" then pantsC = main end
	if outfit == "Kimono" then pantsC = accent end
	if outfit == "Armor" then pantsC = darker(main, 0.8) end
	if outfit == "Dress" then pantsC = darker(main, 0.45) end
	pantsC = look.Bottom or pantsC
	local shoeC = look.Shoes or darker(pantsC, 0.45)
	local handC = (outfit == "Armor" or outfit == "Ninja") and DARK or skin
	local wide = outfit == "Kimono" or outfit == "Robe"

	------------------------------------------------------------
	-- 身體（每根骨頭的主零件先加）
	------------------------------------------------------------
	local platform = add("Root", Vector3.new(0.3, 4.6, 4.6), at(0, 0.15, 0) * VERTICAL, rar.Color, {
		Name = "Platform", Anchored = true, Material = Enum.Material.Neon, Transparency = 0.4,
	}, "cyl")
	add("Root", Vector3.new(0.32, 3.6, 3.6), at(0, 0.16, 0) * VERTICAL, darker(rar.Color, 0.5), { Anchored = true, Transparency = 0.2 }, "cyl")

	add("Body", Vector3.new(1.8, 0.6, 0.95), at(0, 2.42, 0), pantsC, { Name = "LowerTorso" })
	add("Waist", Vector3.new(1.8, 1.35, 0.95), at(0, 3.395, 0), main, { Name = "UpperTorso" })
	local HY = 4.725 -- 頭的中心高度
	local HR = 0.64  -- 頭的半徑
	add("Neck", Vector3.new(1.25, HR * 2, HR * 2), at(0, HY, 0) * VERTICAL, skin, { Name = "Head" }, "cyl")
	add("Waist", Vector3.new(0.3, 0.56, 0.56), at(0, 4.12, 0) * VERTICAL, skin, nil, "cyl") -- 脖子

	for _, s in ipairs({ 1, -1 }) do
		local R = s == 1
		local sh, el, hip, knee = R and "RShoulder" or "LShoulder", R and "RElbow" or "LElbow", R and "RHip" or "LHip", R and "RKnee" or "LKnee"
		local x = s * 1.3
		-- 手臂
		if wide then
			add(sh, Vector3.new(0.86, 1.0, 0.9), at(x, 3.4, 0), main, { Name = R and "RightUpperArm" or "LeftUpperArm" })
		else
			add(sh, Vector3.new(0.74, 1.0, 0.8), at(x, 3.4, 0), main, { Name = R and "RightUpperArm" or "LeftUpperArm" })
		end
		add(el, Vector3.new(0.7, 0.7, 0.76), at(x, 2.55, 0), main, { Name = R and "RightLowerArm" or "LeftLowerArm" })
		add(el, Vector3.new(0.66, 0.5, 0.72), at(x, 1.95, 0), handC, { Name = R and "RightHand" or "LeftHand" })
		-- 腿
		local lx = s * 0.47
		if outfit == "Kimono" then -- 寬褲裙
			add(hip, Vector3.new(0.98, 1.0, 1.02), at(lx, 1.8, 0), pantsC, { Name = R and "RightUpperLeg" or "LeftUpperLeg" })
			add(knee, Vector3.new(0.98, 0.78, 1.04), at(lx, 1.0, 0), pantsC, { Name = R and "RightLowerLeg" or "LeftLowerLeg" })
		else
			add(hip, Vector3.new(0.86, 1.0, 0.9), at(lx, 1.8, 0), pantsC, { Name = R and "RightUpperLeg" or "LeftUpperLeg" })
			add(knee, Vector3.new(0.82, 0.76, 0.86), at(lx, 1.0, 0), pantsC, { Name = R and "RightLowerLeg" or "LeftLowerLeg" })
		end
		add(knee, Vector3.new(0.9, 0.42, 1.12), at(lx, 0.51, -0.09), shoeC)                -- 鞋
		add(knee, Vector3.new(0.92, 0.1, 1.14), at(lx, 0.33, -0.09), darker(shoeC, 0.6))  -- 鞋底

		-- 袖子 / 手腕
		if wide then
			add(el, Vector3.new(0.95, 0.82, 1.02), at(x + s * 0.04, 2.5, 0.06), main)        -- 寬袖
			add(el, Vector3.new(0.97, 0.1, 1.04), at(x + s * 0.04, 2.1, 0.06), accent)
		elseif outfit == "Uniform" then
			add(el, Vector3.new(0.72, 0.14, 0.78), at(x, 2.26, 0), SHIRT)
		elseif outfit == "Ninja" then
			add(el, Vector3.new(0.74, 0.45, 0.8), at(x, 2.5, 0), DARK)
			add(knee, Vector3.new(0.86, 0.45, 0.9), at(lx, 0.98, 0), Color3.fromRGB(225, 225, 215)) -- 綁腿
		elseif outfit == "Armor" then
			add(sh, Vector3.new(0.22, 1.0, 1.02), at(x + s * 0.5, 3.45, 0), main, nil)        -- 大袖（肩甲）
			add(sh, Vector3.new(0.24, 0.07, 1.04), at(x + s * 0.5, 3.3, 0), accent)
			add(sh, Vector3.new(0.24, 0.07, 1.04), at(x + s * 0.5, 3.6, 0), accent)
			add(el, Vector3.new(0.74, 0.5, 0.8), at(x, 2.5, 0), METAL, { Material = Enum.Material.Metal })
			add(knee, Vector3.new(0.6, 0.6, 0.12), at(lx, 1.0, -0.47), METAL, { Material = Enum.Material.Metal }) -- 護脛
		elseif outfit == "Dress" then
			add(sh, Vector3.new(0.9, 0.6, 0.95), at(x, 3.7, 0), main, nil, "ball")           -- 泡泡袖
			add(el, Vector3.new(0.72, 0.12, 0.78), at(x, 2.26, 0), accent)
			add(knee, Vector3.new(0.9, 0.1, 0.94), at(lx, 0.95, 0), accent)                  -- 長靴口
			add(knee, Vector3.new(0.86, 0.4, 0.9), at(lx, 0.75, 0), shoeC)
		elseif outfit == "Coat" then
			add(el, Vector3.new(0.74, 0.16, 0.8), at(x, 2.26, 0), accent)
		end
	end

	------------------------------------------------------------
	-- 服裝細節
	------------------------------------------------------------
	local FZ = -0.49 -- 胸前表面
	if outfit == "Uniform" then
		add("Waist", Vector3.new(0.6, 1.25, 0.04), at(0, 3.45, FZ), SHIRT)
		add("Waist", Vector3.new(0.18, 0.85, 0.05), at(0, 3.42, FZ - 0.03), accent)    -- 領帶
		add("Waist", Vector3.new(0.26, 0.16, 0.06), at(0, 3.92, FZ - 0.035), accent)
		for _, s in ipairs({ -1, 1 }) do
			add("Waist", Vector3.new(0.2, 0.95, 0.05), at(s * 0.38, 3.62, FZ - 0.02), darker(main, 0.75), nil, A(0, 0, s * 14)) -- 翻領
			add("Waist", Vector3.new(0.1, 0.1, 0.05), at(s * 0.45, 3.0, FZ - 0.02), GOLD)
		end
		add("Body", Vector3.new(1.84, 0.16, 0.99), at(0, 2.64, 0), DARK)                 -- 皮帶
		add("Body", Vector3.new(0.26, 0.16, 0.05), at(0, 2.64, -0.5), METAL)
	elseif outfit == "Ninja" then
		add("Waist", Vector3.new(0.16, 1.1, 0.04), at(0.14, 3.6, FZ), darker(main, 0.55), nil, A(0, 0, 25))
		add("Waist", Vector3.new(0.16, 1.1, 0.05), at(-0.14, 3.6, FZ - 0.01), darker(main, 0.55), nil, A(0, 0, -25))
		add("Body", Vector3.new(1.84, 0.3, 0.99), at(0, 2.6, 0), accent)                  -- 腰帶
		add("Body", Vector3.new(0.25, 0.75, 0.06), at(0.55, 2.25, -0.5), accent, nil, A(0, 0, 12))
	elseif outfit == "Coat" then
		add("Waist", Vector3.new(0.6, 1.3, 0.04), at(0, 3.42, FZ), accent)                 -- 內襯
		for _, s in ipairs({ -1, 1 }) do
			add("Waist", Vector3.new(0.1, 1.3, 0.05), at(s * 0.33, 3.42, FZ - 0.01), GOLD)
			add("Waist", Vector3.new(0.14, 0.55, 0.85), at(s * 0.82, 4.2, 0.05), main)     -- 立領
			add("Body", Vector3.new(0.62, 1.55, 0.1), at(s * 0.6, 1.8, -0.5), main)        -- 大衣前擺
			add("Body", Vector3.new(0.1, 1.55, 0.97), at(s * 0.94, 1.8, 0), main)          -- 大衣側擺
		end
		add("Waist", Vector3.new(1.6, 0.55, 0.14), at(0, 4.2, 0.45), main)
		add("Body", Vector3.new(1.86, 1.55, 0.1), at(0, 1.8, 0.5), main)                   -- 大衣後擺
		add("Body", Vector3.new(1.84, 0.16, 0.99), at(0, 2.64, 0), DARK)
	elseif outfit == "Kimono" then
		add("Waist", Vector3.new(0.15, 1.0, 0.04), at(-0.13, 3.62, FZ), accent, nil, A(0, 0, -28)) -- 交領
		add("Waist", Vector3.new(0.15, 1.0, 0.05), at(0.13, 3.62, FZ - 0.01), SHIRT, nil, A(0, 0, 28))
		add("Waist", Vector3.new(1.84, 0.42, 0.99), at(0, 2.92, 0), pantsC)                -- 腰帶
		add("Waist", Vector3.new(1.86, 0.07, 1.01), at(0, 2.92, 0), GOLD)
		add("Waist", Vector3.new(0.65, 0.42, 0.3), at(0, 2.92, 0.6), pantsC)               -- 背後的結
	elseif outfit == "Robe" then
		add("Waist", Vector3.new(0.22, 1.3, 0.04), at(0, 3.4, FZ), accent)
		add("Waist", Vector3.new(1.84, 0.3, 0.99), at(0, 2.88, 0), accent)
		add("Body", Vector3.new(2.0, 2.0, 1.15), at(0, 1.37, 0), main)                     -- 長袍下擺
		add("Body", Vector3.new(2.02, 0.12, 1.17), at(0, 0.45, 0), accent)
		add("Body", Vector3.new(0.22, 2.0, 0.04), at(0, 1.37, -0.595), accent)
	elseif outfit == "Armor" then
		add("Waist", Vector3.new(1.9, 1.05, 1.05), at(0, 3.5, 0), main)                    -- 胸甲
		for i = 0, 3 do
			add("Waist", Vector3.new(1.92, 0.06, 1.07), at(0, 3.12 + i * 0.22, 0), accent)
		end
		add("Waist", Vector3.new(0.4, 0.4, 0.05), at(0, 3.55, -0.55), accent, { Material = Enum.Material.Neon })
		for _, s in ipairs({ -1, 1 }) do                                                    -- 草摺
			add("Body", Vector3.new(0.85, 0.8, 0.12), at(s * 0.45, 2.05, -0.54), main)
			add("Body", Vector3.new(0.85, 0.8, 0.12), at(s * 0.45, 2.05, 0.54), main)
			add("Body", Vector3.new(0.12, 0.8, 0.85), at(s * 0.97, 2.05, 0), main)
			add("Body", Vector3.new(0.87, 0.06, 0.14), at(s * 0.45, 1.85, -0.54), accent)
		end
	elseif outfit == "Dress" then
		add("Waist", Vector3.new(1.3, 0.22, 0.05), at(0, 3.95, FZ), SHIRT)
		add("Waist", Vector3.new(0.45, 0.26, 0.07), at(0, 3.78, FZ - 0.03), accent)        -- 蝴蝶結
		add("Waist", Vector3.new(1.84, 0.18, 0.99), at(0, 2.84, 0), accent)
		add("Body", Vector3.new(2.15, 0.9, 1.3), at(0, 2.1, 0), main)                      -- 裙子
		add("Body", Vector3.new(2.17, 0.12, 1.32), at(0, 1.71, 0), accent)
		add("Body", Vector3.new(2.05, 0.1, 1.22), at(0, 1.6, 0), WHITE)
	end

	------------------------------------------------------------
	-- 精緻細節：布料花紋、滾邊、徽章、護肩、護腕、靴子
	-- （opts.Detail == false 時省略花紋，零件比較少）
	------------------------------------------------------------
	local TH = 0.03 -- 貼片厚度
	-- 在方塊表面貼一片薄片。face：F 前(-Z) / B 後(+Z) / R 右(+X) / L 左(-X)
	-- c = 表面中心（站直座標），u = 表面上的左右偏移，v = 上下偏移
	local function plate(bone, c, face, u, v, w, h, color, rot, kind, props, lift)
		local d = TH / 2 + 0.004 + (lift or 0)
		local cf
		if face == "F" then
			cf = CFrame.new(c + Vector3.new(u, v, -d))
		elseif face == "B" then
			cf = CFrame.new(c + Vector3.new(-u, v, d)) * A(0, 180, 0)
		elseif face == "R" then
			cf = CFrame.new(c + Vector3.new(d, v, u)) * A(0, -90, 0)
		else
			cf = CFrame.new(c + Vector3.new(-d, v, -u)) * A(0, 90, 0)
		end
		return add(bone, Vector3.new(w, h, TH), cf * A(0, 0, rot or 0), color, props, kind)
	end
	local NORMAL = { F = Vector3.new(0, 0, -1), B = Vector3.new(0, 0, 1), R = Vector3.new(1, 0, 0), L = Vector3.new(-1, 0, 0) }
	local function faceAxes(face)
		if face == "F" then return Vector3.new(1, 0, 0) end
		if face == "B" then return Vector3.new(-1, 0, 0) end
		if face == "R" then return Vector3.new(0, 0, 1) end
		return Vector3.new(0, 0, -1)
	end

	-- 在一塊 W×H 的區域鋪花紋
	local pc = look.PatternColor or accent
	local pc2 = look.PatternColor2 or darker(pc, 0.7)
	local function pattern(kind, bone, c, face, W, H)
		local function grid(sp, fn)
			local cols, rows = math.max(1, math.floor(W / sp)), math.max(1, math.floor(H / sp))
			for j = 1, rows do
				for i = 1, cols do
					local u = (i - (cols + 1) / 2) * sp
					local v = (j - (rows + 1) / 2) * sp
					if j % 2 == 0 then u += sp / 2 end
					if math.abs(u) <= W / 2 - 0.05 then fn(u, v, i, j) end
				end
			end
		end
		if kind == "Diamonds" then
			grid(0.42, function(u, v) plate(bone, c, face, u, v, 0.2, 0.2, pc, 45) end)
		elseif kind == "Dots" then
			grid(0.4, function(u, v) plate(bone, c, face, u, v, 0.17, 0.17, pc, 0, "ball") end)
		elseif kind == "Sakura" then
			grid(0.5, function(u, v)
				plate(bone, c, face, u, v, 0.24, 0.24, pc, 0, "ball")
				plate(bone, c, face, u, v, 0.09, 0.09, pc2, 0, "ball", nil, TH)
			end)
		elseif kind == "Stars" then
			grid(0.5, function(u, v)
				plate(bone, c, face, u, v, 0.17, 0.17, pc, 0, nil, { Material = Enum.Material.Neon })
				plate(bone, c, face, u, v, 0.17, 0.17, pc, 45, nil, { Material = Enum.Material.Neon })
			end)
		elseif kind == "Stripes" then
			local n = math.max(1, math.floor(H / 0.3))
			for j = 1, n do
				plate(bone, c, face, 0, (j - (n + 1) / 2) * 0.3, W - 0.04, 0.08, pc)
			end
		elseif kind == "Chevron" then
			grid(0.42, function(u, v)
				plate(bone, c, face, u - 0.08, v, 0.2, 0.07, pc, -35)
				plate(bone, c, face, u + 0.08, v, 0.2, 0.07, pc, 35)
			end)
		elseif kind == "Waves" then
			local rows = math.max(1, math.floor(H / 0.34))
			local segs = math.max(2, math.floor(W / 0.22))
			for j = 1, rows do
				for i = 1, segs do
					local u = (i - (segs + 1) / 2) * (W - 0.1) / segs
					plate(bone, c, face, u, (j - (rows + 1) / 2) * 0.34, 0.24, 0.07, i % 2 == 0 and pc or pc2, i % 2 == 0 and 30 or -30)
				end
			end
		elseif kind == "Lightning" then
			grid(0.62, function(u, v)
				plate(bone, c, face, u + 0.04, v + 0.12, 0.07, 0.22, pc, -25, nil, { Material = Enum.Material.Neon })
				plate(bone, c, face, u, v, 0.18, 0.06, pc, 20, nil, { Material = Enum.Material.Neon })
				plate(bone, c, face, u - 0.04, v - 0.12, 0.07, 0.22, pc, -25, nil, { Material = Enum.Material.Neon })
			end)
		elseif kind == "Scales" then
			grid(0.3, function(u, v, i, j) plate(bone, c, face, u, v, 0.3, 0.26, (i + j) % 2 == 0 and pc or pc2, 0, "ball") end)
		elseif kind == "Flames" then
			local n = math.max(2, math.floor(W / 0.3))
			local right, nrm = faceAxes(face), NORMAL[face]
			for i = 1, n do
				local u = (i - (n + 1) / 2) * (W - 0.1) / n
				local len = (i % 2 == 0) and H * 0.75 or H * 0.5
				local base = c + right * u + Vector3.new(0, -H / 2, 0) + nrm * (TH / 2 + 0.006)
				spike(bone, base, Vector3.new(0, 1, 0) + right * (u * 0.15), nrm, len, 0.3, TH, pc, { Material = Enum.Material.Neon })
			end
		end
	end

	local P = look.Pattern
	if P and opts.Detail ~= false then
		local regions = {}
		local function region(bone, c, face, W, H) table.insert(regions, { bone, c, face, W, H }) end
		-- 背後一定有
		if not table.find(look.Accessories or {}, "Cape") then
			region("Waist", Vector3.new(0, 3.42, 0.475), "B", 1.6, 1.1)
		end
		if outfit == "Coat" then
			region("Body", Vector3.new(0, 1.8, 0.55), "B", 1.7, 1.3)
			for _, s in ipairs({ -1, 1 }) do region("Body", Vector3.new(s * 0.6, 1.8, -0.55), "F", 0.55, 1.3) end
		elseif outfit == "Robe" then
			for _, s in ipairs({ -1, 1 }) do region("Body", Vector3.new(s * 0.55, 1.3, -0.575), "F", 0.75, 1.5) end
		elseif outfit == "Dress" then
			region("Body", Vector3.new(0, 2.12, -0.65), "F", 2.0, 0.6)
			region("Waist", Vector3.new(0, 3.3, -0.475), "F", 1.5, 0.75)
		elseif outfit == "Kimono" then
			for _, s in ipairs({ 1, -1 }) do region(s == 1 and "RHip" or "LHip", Vector3.new(s * 0.47, 1.8, -0.51), "F", 0.9, 0.85) end
			region("Waist", Vector3.new(0, 3.5, -0.475), "F", 1.6, 0.7)
		elseif outfit == "Armor" then
			for _, s in ipairs({ -1, 1 }) do region("Body", Vector3.new(s * 0.45, 2.1, -0.6), "F", 0.8, 0.6) end
		elseif outfit == "Ninja" then
			region("Waist", Vector3.new(0, 3.35, -0.475), "F", 1.6, 1.0)
			for _, s in ipairs({ 1, -1 }) do region(s == 1 and "RHip" or "LHip", Vector3.new(s * 0.47, 1.85, -0.45), "F", 0.8, 0.75) end
		else -- Uniform：外套兩側
			for _, s in ipairs({ -1, 1 }) do region("Waist", Vector3.new(s * 0.66, 3.3, -0.475), "F", 0.42, 0.95) end
		end
		-- 袖子外側
		for _, s in ipairs({ 1, -1 }) do
			local bw = wide and 0.43 or 0.37
			region(s == 1 and "RShoulder" or "LShoulder", Vector3.new(s * (1.3 + bw), 3.35, 0), s == 1 and "R" or "L", 0.7, 0.75)
		end
		for _, r in ipairs(regions) do pattern(P, r[1], r[2], r[3], r[4], r[5]) end
	end

	-- 滾邊：上衣下襬、肩口、手套、靴子
	local trim = look.Trim or (outfit == "Armor" and GOLD or accent)
	if outfit ~= "Armor" and outfit ~= "Kimono" and outfit ~= "Robe" then
		add("Waist", Vector3.new(1.83, 0.07, 0.98), at(0, 2.76, 0), trim)
	end
	for _, s in ipairs({ 1, -1 }) do
		local R = s == 1
		local sh, el, knee = R and "RShoulder" or "LShoulder", R and "RElbow" or "LElbow", R and "RKnee" or "LKnee"
		local x, lx = s * 1.3, s * 0.47
		if not wide then
			add(sh, Vector3.new(0.76, 0.07, 0.82), at(x, 2.93, 0), trim)                       -- 袖口線
		end
		add(el, Vector3.new(0.68, 0.06, 0.74), at(x, 1.7, 0), darker(handC, 0.8))             -- 手掌下緣
		add(knee, Vector3.new(0.92, 0.12, 0.3), at(lx, 0.62, -0.5), darker(shoeC, 0.75))      -- 鞋頭
		add(knee, Vector3.new(0.92, 0.07, 1.14), at(lx, 0.69, -0.09), trim)                   -- 靴口
		add(knee, Vector3.new(0.2, 0.14, 0.05), at(lx, 0.52, -0.66), METAL, { Material = Enum.Material.Metal }) -- 扣環
		if outfit == "Ninja" or outfit == "Coat" or outfit == "Uniform" then
			add(knee, Vector3.new(0.6, 0.32, 0.1), at(lx, 1.28, -0.47), darker(pantsC, 0.7))   -- 護膝
		end
	end

	-- 傳奇以上：胸前徽章、層疊護肩
	if Config.HighRarity[def.Rarity] then
		local ex = (outfit == "Uniform" or outfit == "Coat" or outfit == "Robe") and -0.55 or 0
		local ey = (outfit == "Dress") and 3.4 or 3.75
		if outfit ~= "Armor" then
			plate("Waist", Vector3.new(0, 3.395, -0.475), "F", ex, ey - 3.395, 0.34, 0.34, GOLD, 45, nil, nil, 0.02)
			plate("Waist", Vector3.new(0, 3.395, -0.475), "F", ex, ey - 3.395, 0.2, 0.2, glow, 45, nil, { Material = Enum.Material.Neon }, 0.05)
		end
		if outfit ~= "Armor" and outfit ~= "Dress" then
			for _, s in ipairs({ 1, -1 }) do
				local sh = s == 1 and "RShoulder" or "LShoulder"
				local x = s * 1.3
				add(sh, Vector3.new(1.0, 0.2, 1.0), at(x + s * 0.06, 3.98, 0), accent)
				add(sh, Vector3.new(0.92, 0.16, 0.92), at(x + s * 0.12, 3.8, 0), darker(accent, 0.7))
				add(sh, Vector3.new(0.86, 0.06, 0.94), at(x + s * 0.06, 3.9, 0), GOLD)
				add(sh, Vector3.new(0.06, 0.2, 0.2), at(x + s * 0.58, 3.85, 0), glow, { Material = Enum.Material.Neon })
				if high then -- 神話以上：護肩尖刺
					spike(sh, Vector3.new(x + s * 0.25, 4.05, 0), Vector3.new(s * 0.5, 1, 0), Vector3.new(0, 0, 1), 0.5, 0.3, 0.2, GOLD)
				end
			end
		end
	end
	-- 神話以上：護腕
	if high then
		for _, s in ipairs({ 1, -1 }) do
			local el = s == 1 and "RElbow" or "LElbow"
			add(el, Vector3.new(0.76, 0.32, 0.82), at(s * 1.3, 2.45, 0), GOLD, { Material = Enum.Material.Metal })
			plate(el, Vector3.new(s * 1.3, 2.45, -0.41), "F", 0, 0, 0.16, 0.16, glow, 45, nil, { Material = Enum.Material.Neon })
		end
	end

	------------------------------------------------------------
	-- 臉（貼在圓柱形的頭上）
	------------------------------------------------------------
	local function onFace(size, x, y, lift, color, props, roll, kind)
		local r = HR + (lift or 0.005) + size.Z / 2
		local ang = math.asin(math.clamp(x / HR, -0.95, 0.95))
		local cf = at(0, HY, 0) * CFrame.new(math.sin(ang) * r, y, -math.cos(ang) * r) * A(0, -math.deg(ang), 0) * A(0, 0, roll or 0)
		return add("Neck", size, cf, color, props, kind)
	end
	local eyeC = look.Eye or Color3.fromRGB(60, 60, 80)
	local maskOn = table.find(look.Accessories or {}, "Mask") ~= nil
	for _, s in ipairs({ 1, -1 }) do
		local ex, ey = s * 0.26, -0.02
		if girl then
			onFace(Vector3.new(0.34, 0.32, 0.03), ex, ey, 0.005, WHITE)
			onFace(Vector3.new(0.24, 0.34, 0.03), ex, ey - 0.02, 0.015, eyeC)
			onFace(Vector3.new(0.2, 0.12, 0.03), ex, ey - 0.12, 0.025, eyeC:Lerp(WHITE, 0.45))
			onFace(Vector3.new(0.1, 0.17, 0.03), ex, ey - 0.01, 0.03, DARK)
			onFace(Vector3.new(0.09, 0.09, 0.03), ex - s * 0.05, ey + 0.07, 0.04, WHITE, { Material = Enum.Material.Neon })
			onFace(Vector3.new(0.045, 0.045, 0.03), ex + s * 0.05, ey - 0.1, 0.04, WHITE, { Material = Enum.Material.Neon })
			onFace(Vector3.new(0.42, 0.08, 0.04), ex, ey + 0.17, 0.03, DARK, nil, -s * 6)       -- 睫毛
			onFace(Vector3.new(0.13, 0.065, 0.04), ex + s * 0.21, ey + 0.13, 0.03, DARK, nil, -s * 35)
			onFace(Vector3.new(0.24, 0.035, 0.03), ex, ey + 0.31, 0.01, darker(hairC, 0.6), nil, -s * 4) -- 眉毛
			onFace(Vector3.new(0.2, 0.08, 0.02), s * 0.4, -0.2, 0.005, Color3.fromRGB(255, 160, 170), { Transparency = 0.3 }) -- 腮紅
		else
			onFace(Vector3.new(0.34, 0.24, 0.03), ex, ey, 0.005, WHITE)
			onFace(Vector3.new(0.2, 0.26, 0.03), ex - s * 0.02, ey - 0.01, 0.015, eyeC)
			onFace(Vector3.new(0.16, 0.08, 0.03), ex - s * 0.02, ey - 0.1, 0.022, eyeC:Lerp(WHITE, 0.35))
			onFace(Vector3.new(0.09, 0.14, 0.03), ex - s * 0.02, ey, 0.027, DARK)
			onFace(Vector3.new(0.07, 0.07, 0.03), ex - s * 0.06, ey + 0.05, 0.035, WHITE, { Material = Enum.Material.Neon })
			onFace(Vector3.new(0.4, 0.08, 0.04), ex, ey + 0.13, 0.03, DARK, nil, s * 7)          -- 上眼線
			onFace(Vector3.new(0.34, 0.075, 0.03), ex - s * 0.01, ey + 0.27, 0.01, darker(hairC, 0.55), nil, s * 14) -- 劍眉
		end
	end
	if not maskOn then
		onFace(Vector3.new(0.14, 0.035, 0.03), 0, -0.3, 0.005, Color3.fromRGB(150, 70, 70))       -- 嘴
		onFace(Vector3.new(0.05, 0.05, 0.02), 0.02, -0.15, 0.005, darker(skin, 0.85))               -- 鼻子
	end

	------------------------------------------------------------
	-- 頭髮（髮頂 + 後髮 + 瀏海 + 髮型）
	------------------------------------------------------------
	local H = Vector3.new(0, HY, 0)
	local FRONT = Vector3.new(0, 0, 1) -- 尖刺的面朝前
	local SIDE = Vector3.new(1, 0, 0)
	add("Neck", Vector3.new(1.52, 0.95, 1.52), at(0, HY + 0.5, 0.03), hairC, nil, "ball")              -- 髮頂（圓弧）
	add("Neck", Vector3.new(0.95, 1.4, 1.4), at(0, HY + 0.02, 0.18) * VERTICAL, hairDark, nil, "cyl")  -- 後髮
	-- 瀏海
	for i, x in ipairs({ -0.44, -0.16, 0.14, 0.42 }) do
		local len = (i == 2 or i == 3) and 0.42 or 0.34
		spike("Neck", H + Vector3.new(x, 0.46, -0.64), Vector3.new(x * 0.5, -1, -0.15), FRONT, len, 0.34, 0.14, i % 2 == 0 and hairC or hairDark)
	end
	for i = 1, 7 do -- 一圈往外翹的髮束，讓輪廓有層次
		local a = math.rad(70 + (i - 1) * 36.7)
		local out = Vector3.new(math.sin(a), 0, -math.cos(a))
		spike("Neck", H + out * 0.62 + Vector3.new(0, 0.42, 0), out + Vector3.new(0, -0.75, 0), out:Cross(Vector3.new(0, 1, 0)), 0.5, 0.5, 0.22, i % 2 == 0 and hairDark or hairC)
	end
	for _, s in ipairs({ -1, 1 }) do -- 鬢角
		spike("Neck", H + Vector3.new(s * 0.62, 0.25, -0.2), Vector3.new(s * 0.08, -1, -0.1), SIDE, 0.75, 0.36, 0.14, hairC)
	end

	local style = look.Hair or "Short"
	if style == "Spiky" then
		local spikes = {
			{ Vector3.new(0, 0.75, 0.1), Vector3.new(0, 1, 0.35), 0.95, 0.55 },
			{ Vector3.new(0.38, 0.68, 0.1), Vector3.new(0.6, 1, 0.3), 0.85, 0.5 },
			{ Vector3.new(-0.38, 0.68, 0.1), Vector3.new(-0.6, 1, 0.3), 0.85, 0.5 },
			{ Vector3.new(0.62, 0.42, 0.1), Vector3.new(1, 0.45, 0.25), 0.75, 0.45 },
			{ Vector3.new(-0.62, 0.42, 0.1), Vector3.new(-1, 0.45, 0.25), 0.75, 0.45 },
			{ Vector3.new(0.2, 0.68, -0.4), Vector3.new(0.35, 1, -0.55), 0.7, 0.45 },
			{ Vector3.new(-0.25, 0.65, -0.35), Vector3.new(-0.4, 1, -0.4), 0.6, 0.4 },
		}
		for _, sp in ipairs(spikes) do
			spike("Neck", H + sp[1], sp[2], FRONT, sp[3], sp[4], 0.34, hairC)
		end
		spike("Neck", H + Vector3.new(0, 0.45, 0.55), Vector3.new(0, 0.45, 1), Vector3.new(0, 1, 0), 0.85, 0.55, 0.34, hairDark)
		spike("Neck", H + Vector3.new(0.4, 0.15, 0.5), Vector3.new(0.55, 0.05, 1), Vector3.new(0, 1, 0), 0.7, 0.5, 0.3, hairDark)
		spike("Neck", H + Vector3.new(-0.4, 0.15, 0.5), Vector3.new(-0.55, 0.05, 1), Vector3.new(0, 1, 0), 0.7, 0.5, 0.3, hairDark)
		spike("Neck", H + Vector3.new(0, -0.25, 0.55), Vector3.new(0, -0.5, 1), Vector3.new(0, 1, 0), 0.6, 0.5, 0.3, hairDark)
	elseif style == "Long" then
		add("Neck", Vector3.new(1.34, 1.75, 0.36), at(0, HY - 1.0, 0.55), hairDark)
		for _, x in ipairs({ -0.42, 0, 0.42 }) do
			spike("Neck", H + Vector3.new(x, -1.85, 0.55), Vector3.new(x * 0.2, -1, 0.1), FRONT, 0.55, 0.45, 0.3, hairDark)
		end
		for _, s in ipairs({ -1, 1 }) do
			add("Neck", Vector3.new(0.3, 1.3, 0.42), at(s * 0.6, HY - 0.75, -0.18), hairC)
			spike("Neck", H + Vector3.new(s * 0.6, -1.4, -0.18), Vector3.new(0, -1, 0), SIDE, 0.45, 0.4, 0.28, hairC)
		end
	elseif style == "Twintail" then
		for _, s in ipairs({ -1, 1 }) do
			add("Neck", Vector3.new(0.3, 0.3, 0.3), at(s * 0.72, HY + 0.38, 0.25), accent, nil, "ball")
			add("Neck", Vector3.new(0.62, 1.5, 0.62), at(s * 1.0, HY - 0.25, 0.32), hairC, nil, "ball")
			spike("Neck", H + Vector3.new(s * 1.05, -0.85, 0.32), Vector3.new(s * 0.25, -1, 0.1), FRONT, 1.3, 0.62, 0.5, hairDark)
		end
	elseif style == "Ponytail" then
		add("Neck", Vector3.new(0.32, 0.32, 0.32), at(0, HY + 0.3, 0.7), accent, nil, "ball")
		add("Neck", Vector3.new(0.6, 1.2, 0.6), at(0, HY - 0.15, 0.92), hairC, nil, "ball")
		spike("Neck", H + Vector3.new(0, -0.55, 0.98), Vector3.new(0, -1, 0.35), SIDE, 1.3, 0.6, 0.45, hairDark)
	elseif style == "Bun" then
		add("Neck", Vector3.new(0.8, 0.75, 0.8), at(0, HY + 0.85, 0.42), hairC, nil, "ball")
		add("Neck", Vector3.new(0.08, 0.08, 1.2), at(0.1, HY + 0.95, 0.42) * A(0, 0, 0) * A(-20, 30, 0), accent)
		for _, s in ipairs({ -1, 1 }) do
			spike("Neck", H + Vector3.new(s * 0.35, -0.2, 0.55), Vector3.new(s * 0.2, -1, 0.3), FRONT, 0.55, 0.45, 0.3, hairDark)
		end
	else -- Short：後面翹幾撮
		for _, s in ipairs({ -1, 0, 1 }) do
			spike("Neck", H + Vector3.new(s * 0.35, -0.3, 0.55), Vector3.new(s * 0.35, -1, 0.5), FRONT, 0.5, 0.45, 0.3, hairDark)
		end
		spike("Neck", H + Vector3.new(0.15, 0.78, -0.05), Vector3.new(0.5, 1, -0.2), FRONT, 0.45, 0.2, 0.12, hairC) -- 呆毛
	end

	------------------------------------------------------------
	-- 配件
	------------------------------------------------------------
	for _, acc in ipairs(look.Accessories or {}) do
		if acc == "Headband" then
			add("Neck", Vector3.new(0.2, 1.54, 1.54), at(0, HY + 0.33, 0) * VERTICAL, accent, nil, "cyl")
			add("Neck", Vector3.new(0.5, 0.22, 0.06), at(0, HY + 0.33, -0.78), METAL, { Material = Enum.Material.Metal })
			for _, s in ipairs({ -1, 1 }) do
				spike("Neck", H + Vector3.new(s * 0.1, 0.33, 0.76), Vector3.new(s * 0.45, -0.5, 1), Vector3.new(0, 1, 0), 0.85, 0.22, 0.06, accent)
			end
		elseif acc == "WitchHat" then
			add("Neck", Vector3.new(0.1, 2.7, 2.7), at(0, HY + 0.72, 0) * VERTICAL, accent, nil, "cyl")
			add("Neck", Vector3.new(0.3, 1.46, 1.46), at(0, HY + 0.85, 0) * VERTICAL, accent, nil, "cyl")
			add("Neck", Vector3.new(0.14, 1.5, 1.5), at(0, HY + 0.86, 0) * VERTICAL, GOLD, nil, "cyl")
			for _, n in ipairs({ FRONT, SIDE }) do -- 兩片交叉的三角形 = 尖帽
				spike("Neck", H + Vector3.new(0, 0.95, 0.02), Vector3.new(0, 1, 0.3), n, 1.7, 1.42, 0.62, accent)
			end
			add("Neck", Vector3.new(0.3, 0.3, 0.3), at(0, HY + 2.55, 0.52), GOLD, { Material = Enum.Material.Neon }, "ball")
		elseif acc == "Horns" then
			for _, s in ipairs({ -1, 1 }) do
				spike("Neck", H + Vector3.new(s * 0.42, 0.75, 0), Vector3.new(s * 0.45, 1, 0.55), FRONT, 0.8, 0.32, 0.26, accent, { Material = Enum.Material.Neon })
			end
		elseif acc == "Crown" then
			add("Neck", Vector3.new(0.24, 1.05, 1.05), at(0, HY + 0.92, 0) * VERTICAL, GOLD, { Material = Enum.Material.Neon }, "cyl")
			for i = 0, 4 do
				local a = i * math.pi * 2 / 5
				spike("Neck", H + Vector3.new(math.sin(a) * 0.45, 1.0, -math.cos(a) * 0.45), Vector3.new(0, 1, 0), Vector3.new(math.sin(a), 0, -math.cos(a)), 0.4, 0.26, 0.08, GOLD, { Material = Enum.Material.Neon })
			end
			add("Neck", Vector3.new(0.22, 0.22, 0.22), at(0, HY + 0.92, -0.55), accent, { Material = Enum.Material.Neon }, "ball")
		elseif acc == "Halo" then
			for i = 0, 11 do
				local a = i * math.pi * 2 / 12
				add("Neck", Vector3.new(0.34, 0.1, 0.12), at(math.sin(a) * 0.6, HY + 1.35, 0.15 + math.cos(a) * 0.6) * A(0, math.deg(a), 0), accent,
					{ Material = Enum.Material.Neon, Transparency = 0.15 })
			end
		elseif acc == "Mask" then
			add("Neck", Vector3.new(0.46, 1.33, 1.33), at(0, HY - 0.36, 0) * VERTICAL, DARK, nil, "cyl")
		elseif acc == "FoxEars" then
			for _, s in ipairs({ -1, 1 }) do
				spike("Neck", H + Vector3.new(s * 0.42, 0.78, 0.05), Vector3.new(s * 0.4, 1, 0), FRONT, 0.6, 0.5, 0.18, hairC)
				spike("Neck", H + Vector3.new(s * 0.42, 0.8, -0.05), Vector3.new(s * 0.4, 1, 0), FRONT, 0.42, 0.28, 0.06, Color3.fromRGB(255, 175, 185))
			end
		elseif acc == "FoxTails" then
			for i = -2, 2 do
				local cf = at(i * 0.3, 2.3, 0.55) * A(40, 0, -i * 24) * CFrame.new(0, 1.05, 0)
				add("Body", Vector3.new(0.7, 2.3, 0.7), cf, hairC, nil, "ball")
				add("Body", Vector3.new(0.62, 0.7, 0.62), cf * CFrame.new(0, 1.0, 0), WHITE, nil, "ball")
			end
		elseif acc == "MerchantHat" then
			add("Neck", Vector3.new(0.12, 2.5, 2.5), at(0, HY + 0.72, 0) * VERTICAL, accent, nil, "cyl")
			add("Neck", Vector3.new(0.4, 1.2, 1.2), at(0, HY + 0.95, 0) * VERTICAL, accent, nil, "cyl")
			add("Neck", Vector3.new(0.12, 1.24, 1.24), at(0, HY + 0.82, 0) * VERTICAL, GOLD, nil, "cyl")
		elseif acc == "CaptainHat" then
			add("Neck", Vector3.new(0.55, 1.5, 1.5), at(0, HY + 0.92, 0) * VERTICAL, DARK, nil, "cyl")
			add("Neck", Vector3.new(2.3, 0.14, 1.7), at(0, HY + 0.68, 0.05), DARK)
			add("Neck", Vector3.new(0.1, 1.54, 1.54), at(0, HY + 0.72, 0) * VERTICAL, accent, nil, "cyl")
			add("Neck", Vector3.new(0.34, 0.34, 0.05), at(0, HY + 0.95, -0.77), accent, { Material = Enum.Material.Neon })
		elseif acc == "Goggles" then
			add("Neck", Vector3.new(0.16, 1.54, 1.54), at(0, HY + 0.45, 0) * VERTICAL, DARK, nil, "cyl")
			for _, s in ipairs({ -1, 1 }) do
				add("Neck", Vector3.new(0.14, 0.42, 0.42), at(s * 0.26, HY + 0.5, -0.74) * ALONG_Z, accent, nil, "cyl")
				add("Neck", Vector3.new(0.15, 0.3, 0.3), at(s * 0.26, HY + 0.5, -0.76) * ALONG_Z, Color3.fromRGB(140, 220, 255),
					{ Material = Enum.Material.Glass, Transparency = 0.25 }, "cyl")
			end
		elseif acc == "Cape" then
			add("Waist", Vector3.new(2.2, 0.32, 1.2), at(0, 4.0, 0.05), accent)                  -- 披肩
			add("Waist", Vector3.new(2.2, 3.1, 0.1), at(0, 2.5, 0.66) * A(-7, 0, 0), accent)     -- 披風
			add("Waist", Vector3.new(2.1, 3.0, 0.05), at(0, 2.5, 0.6) * A(-7, 0, 0), darker(accent, 0.5))
			for _, s in ipairs({ -1, 1 }) do
				add("Waist", Vector3.new(0.18, 0.18, 0.18), at(s * 0.55, 3.95, -0.52), GOLD, nil, "ball")
			end
			local capeCF = at(0, 2.95, 0.66) * A(-7, 0, 0)                                     -- 披風上的紋章
			add("Waist", Vector3.new(0.95, 0.95, 0.04), capeCF * CFrame.new(0, 0, 0.07) * A(0, 0, 45), GOLD)
			add("Waist", Vector3.new(0.75, 0.75, 0.04), capeCF * CFrame.new(0, 0, 0.1) * A(0, 0, 45), darker(accent, 0.55))
			add("Waist", Vector3.new(0.36, 0.36, 0.04), capeCF * CFrame.new(0, 0, 0.13), glow, { Material = Enum.Material.Neon }, "ball")
			add("Waist", Vector3.new(2.22, 0.08, 0.12), at(0, 1.05, 0.86) * A(-7, 0, 0), GOLD)
			if def.Rarity == "Secret" then -- 破碎的下襬
				for _, x in ipairs({ -0.75, -0.25, 0.25, 0.75 }) do
					spike("Waist", Vector3.new(x, 0.98, 0.85), Vector3.new(x * 0.2, -1, 0.15), FRONT, 0.55, 0.5, 0.1, accent)
				end
			end
		elseif acc == "Scarf" then
			add("Waist", Vector3.new(1.25, 0.38, 1.12), at(0, 4.14, 0), accent)
			add("Waist", Vector3.new(0.38, 1.25, 0.08), at(0.8, 3.95, 0.55) * A(10, 0, 65), accent) -- 被風吹起的圍巾
			add("Waist", Vector3.new(0.3, 0.9, 0.08), at(0.55, 3.55, 0.6) * A(10, 0, 35), darker(accent, 0.8))
		end
	end

	------------------------------------------------------------
	-- 武器（座標以右手 (1.3, 1.95, 0) / 左手 (-1.3, 1.95, 0) 為準）
	------------------------------------------------------------
	local RX, HYd = 1.3, 1.95
	if w == "Katana" then
		add("RElbow", Vector3.new(0.14, 0.14, 0.75), at(RX, HYd, 0.05), DARK)
		add("RElbow", Vector3.new(0.06, 0.44, 0.44), at(RX, HYd, -0.34) * ALONG_Z, GOLD, nil, "cyl")
		add("RElbow", Vector3.new(0.24, 0.08, 3.1), at(RX, HYd, -1.9), METAL, { Material = Enum.Material.Metal })
		add("RElbow", Vector3.new(0.07, 0.09, 3.0), at(RX + 0.1, HYd, -1.9), glow, { Material = Enum.Material.Neon })
		spike("RElbow", Vector3.new(RX, HYd, -3.45), Vector3.new(0, 0, -1), Vector3.new(0, 1, 0), 0.4, 0.24, 0.08, METAL, { Material = Enum.Material.Metal })
		add("Body", Vector3.new(0.16, 0.26, 2.4), at(-0.98, 2.3, 0.3) * A(25, 0, 0), DARK)  -- 刀鞘
		add("Body", Vector3.new(0.18, 0.28, 0.12), at(-0.98, 2.62, -0.4) * A(25, 0, 0), accent)
	elseif w == "Greatsword" then
		add("RElbow", Vector3.new(0.18, 0.18, 0.8), at(RX, HYd, 0.1), DARK)
		add("RElbow", Vector3.new(0.3, 1.2, 0.28), at(RX, HYd, -0.35), GOLD)
		add("RElbow", Vector3.new(0.2, 0.8, 3.6), at(RX, HYd, -2.25), METAL, { Material = Enum.Material.Metal })
		add("RElbow", Vector3.new(0.22, 0.22, 3.2), at(RX, HYd, -2.15), glow, { Material = Enum.Material.Neon, Transparency = 0.2 })
		spike("RElbow", Vector3.new(RX, HYd, -4.05), Vector3.new(0, 0, -1), SIDE, 0.6, 0.8, 0.2, METAL, { Material = Enum.Material.Metal })
	elseif w == "Dagger" then
		for _, s in ipairs({ 1, -1 }) do
			local bone = s == 1 and "RElbow" or "LElbow"
			add(bone, Vector3.new(0.3, 0.1, 0.3), at(s * RX, HYd - 0.3, 0), accent)
			add(bone, Vector3.new(0.07, 0.9, 0.22), at(s * RX, HYd - 0.8, 0), METAL, { Material = Enum.Material.Metal })
			add(bone, Vector3.new(0.08, 0.85, 0.05), at(s * RX, HYd - 0.8, -0.1), glow, { Material = Enum.Material.Neon })
		end
	elseif w == "Spear" then
		local bamboo = Color3.fromRGB(150, 175, 90)
		add("RElbow", Vector3.new(0.17, 0.17, 5.2), at(RX, HYd, -0.4), bamboo) -- 竹槍
		for i = 0, 3 do
			add("RElbow", Vector3.new(0.2, 0.2, 0.06), at(RX, HYd, 1.6 - i * 1.1), darker(bamboo, 0.7))
		end
		add("RElbow", Vector3.new(0.27, 0.27, 0.2), at(RX, HYd, -2.95), accent)
		spike("RElbow", Vector3.new(RX, HYd, -3.0), Vector3.new(0, 0, -1), SIDE, 0.85, 0.42, 0.1, METAL, { Material = Enum.Material.Metal })
	elseif w == "Bow" then
		local LX = -RX
		add("LElbow", Vector3.new(0.16, 0.3, 0.3), at(LX, HYd, 0), DARK)
		add("LElbow", Vector3.new(0.12, 0.14, 1.45), at(LX, HYd - 0.05, -0.75) * A(14, 0, 0), WOOD)
		add("LElbow", Vector3.new(0.12, 0.14, 1.45), at(LX, HYd - 0.05, 0.75) * A(-14, 0, 0), WOOD)
		add("LElbow", Vector3.new(0.03, 0.03, 2.86), at(LX, HYd + 0.12, 0), WHITE)
		add("LElbow", Vector3.new(0.2, 0.2, 0.2), at(LX, HYd - 0.12, 0), glow, { Material = Enum.Material.Neon }, "ball")
		add("Waist", Vector3.new(0.45, 1.5, 0.45), at(-0.35, 3.5, 0.7) * A(0, 0, -25), WOOD)  -- 箭筒
		for _, x in ipairs({ -0.1, 0.1 }) do
			spike("Waist", Vector3.new(-0.35 + x - 0.36, 4.2, 0.7), Vector3.new(-0.42, 1, 0), FRONT, 0.35, 0.18, 0.05, WHITE)
		end
	elseif w == "Staff" then
		add("RElbow", Vector3.new(0.18, 0.18, 5.4), at(RX, HYd, -0.1), WOOD)
		add("RElbow", Vector3.new(0.75, 0.75, 0.75), at(RX, HYd, -3.0), glow, { Material = Enum.Material.Neon }, "orb")
		for _, s in ipairs({ -1, 1 }) do
			spike("RElbow", Vector3.new(RX, HYd + s * 0.12, -2.55), Vector3.new(0, s, -0.7), SIDE, 0.75, 0.25, 0.12, GOLD)
		end
		if high then -- 左手的魔力球
			add("LElbow", Vector3.new(0.45, 0.45, 0.45), at(-RX, HYd - 0.4, 0), glow, { Material = Enum.Material.Neon, Transparency = 0.15 }, "orb")
		end
	elseif w == "Fan" then
		for i = -3, 3 do
			add("RElbow", Vector3.new(0.26, 1.25, 0.05), at(RX, HYd, 0) * A(0, 0, i * 16) * CFrame.new(0, -0.62, 0), i % 2 == 0 and accent or WHITE)
		end
		add("RElbow", Vector3.new(0.12, 0.2, 0.2), at(RX, HYd, -0.05) * ALONG_Z, GOLD, nil, "cyl")
	elseif w == "Cannon" then
		add("RElbow", Vector3.new(2.0, 0.95, 0.95), at(RX, 1.75, 0) * VERTICAL, Color3.fromRGB(95, 95, 105), { Material = Enum.Material.Metal }, "cyl")
		add("RElbow", Vector3.new(0.25, 1.12, 1.12), at(RX, 0.82, 0) * VERTICAL, accent, nil, "cyl")
		add("RElbow", Vector3.new(0.1, 0.6, 0.6), at(RX, 0.7, 0) * VERTICAL, glow, { Material = Enum.Material.Neon }, "cyl")
		add("RElbow", Vector3.new(0.5, 0.6, 0.6), at(RX, 2.35, 0.5), accent)
	elseif w == "Fists" then
		for _, s in ipairs({ 1, -1 }) do
			local bone = s == 1 and "RElbow" or "LElbow"
			add(bone, Vector3.new(0.72, 0.56, 0.78), at(s * RX, HYd, 0), accent)                  -- 拳套
			add(bone, Vector3.new(0.74, 0.12, 0.8), at(s * RX, 2.2, 0), glow, { Material = Enum.Material.Neon })
		end
	elseif w == "Scythe" then
		add("RElbow", Vector3.new(0.16, 0.16, 5.4), at(RX, HYd, -0.8), DARK)
		add("RElbow", Vector3.new(0.3, 0.3, 0.3), at(RX, HYd, -3.45), accent, { Material = Enum.Material.Neon }, "ball")
		spike("RElbow", Vector3.new(RX, HYd, -3.35), Vector3.new(1, 0, 0.35), Vector3.new(0, 1, 0), 2.4, 0.7, 0.1, METAL, { Material = Enum.Material.Metal })
		spike("RElbow", Vector3.new(RX + 0.05, HYd, -3.22), Vector3.new(1, 0, 0.3), Vector3.new(0, 1, 0), 2.2, 0.22, 0.13, glow, { Material = Enum.Material.Neon })
		spike("RElbow", Vector3.new(RX, HYd, 1.9), Vector3.new(0, 0, 1), SIDE, 0.35, 0.2, 0.1, METAL)
	elseif w == "None" then
		add("RElbow", Vector3.new(0.9, 0.85, 0.9), at(RX - 0.55, 1.7, -0.1), Color3.fromRGB(160, 115, 60), nil, "ball") -- 錢袋
		add("RElbow", Vector3.new(0.4, 0.14, 0.4), at(RX - 0.55, 2.1, -0.1), GOLD, nil, "cyl")
		add("RElbow", Vector3.new(0.3, 0.3, 0.05), at(RX - 0.55, 1.75, -0.56), GOLD, { Material = Enum.Material.Neon })
	end

	------------------------------------------------------------
	-- 關節（Motor6D）：零件已經擺好姿勢，Transform = 0 時就是這個站姿
	------------------------------------------------------------
	for _, b in ipairs(BONES) do
		local bn = bones[b[1]]
		local m = Instance.new("Motor6D")
		m.Name = b[1]
		m.Part0 = bn.parent.part
		m.Part1 = bn.part
		m.C0 = bn.parent.part.CFrame:ToObjectSpace(bn.world)
		m.C1 = bn.part.CFrame:ToObjectSpace(bn.world)
		m.Parent = root
	end

	------------------------------------------------------------
	-- 稀有度光效
	------------------------------------------------------------
	if not opts.Ghost and not opts.NoFx and Config.HighRarity[def.Rarity] then
		if high then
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
		sparkle.Rate = high and 6 or 2
		sparkle.Lifetime = NumberRange.new(1, 1.6)
		sparkle.Speed = NumberRange.new(1.5, 3.5)
		sparkle.Size = NumberSequence.new(0.35, 0)
		sparkle.SpreadAngle = Vector2.new(25, 25)
		sparkle.Parent = platform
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

-- 給 ViewportFrame 用的頭像：回傳 model 與鏡頭
-- mode = "Full" 全身；其他 = 胸口以上
function TDModels.Portrait(viewport, name, mode)
	local model = TDModels.BuildUnit(name, CFrame.new(), { Static = true, NoFx = true })
	if mode ~= "Full" then
		-- 頭像只看得到胸口以上，下面的零件直接刪掉（介面比較不卡）
		for _, p in ipairs(model:GetDescendants()) do
			if p:IsA("BasePart") and p.Name ~= "Root" and p.Position.Y + p.Size.Magnitude / 2 < 3.0 then p:Destroy() end
		end
	end
	model.Parent = viewport
	local cam = Instance.new("Camera")
	cam.FieldOfView = 35
	if mode == "Full" then
		cam.CFrame = CFrame.lookAt(Vector3.new(2.8, 3.6, -12), Vector3.new(0, 3.1, 0))
	else
		cam.CFrame = CFrame.lookAt(Vector3.new(1.0, 4.95, -4.8), Vector3.new(0, 4.6, 0))
	end
	cam.Parent = viewport
	viewport.CurrentCamera = cam
	viewport.Ambient = Color3.fromRGB(200, 190, 210)
	viewport.LightColor = Color3.new(1, 1, 1)
	viewport.LightDirection = Vector3.new(-0.5, -1, 0.6)
	return model, cam
end

return TDModels
