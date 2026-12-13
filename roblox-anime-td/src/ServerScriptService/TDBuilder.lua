-- TDBuilder (ModuleScript)  ServerScriptService
-- 蓋出：大廳主城、各世界戰場、敵人模型、燈光

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Lighting = game:GetService("Lighting")
local Config = require(ReplicatedStorage:WaitForChild("TDConfig"))

local TDBuilder = {}

local VERTICAL = CFrame.Angles(0, 0, math.rad(90))
local C = Color3.fromRGB
local WALL = C(245, 235, 215)
local WOOD = C(90, 60, 40)
local STONE = C(150, 150, 145)

----------------------------------------------------------------
-- 小工具
----------------------------------------------------------------
local function part(parent, size, cf, color, material, props)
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
TDBuilder.Part = part

local function wedge(parent, size, cf, color, material)
	local w = Instance.new("WedgePart")
	w.Anchored = true
	w.Size = size
	w.CFrame = cf
	w.Color = color
	w.Material = material or Enum.Material.Slate
	w.CanTouch = false
	w.Parent = parent
	return w
end

local function light(parentPart, color, range, brightness)
	local l = Instance.new("PointLight")
	l.Color = color
	l.Range = range or 10
	l.Brightness = brightness or 1.5
	l.Parent = parentPart
	return l
end

local function sign(parentPart, text, color, size, offset)
	local bb = Instance.new("BillboardGui")
	bb.Size = size or UDim2.fromOffset(260, 60)
	bb.StudsOffset = offset or Vector3.new(0, 4, 0)
	bb.MaxDistance = 140
	bb.LightInfluence = 0
	bb.Parent = parentPart
	local label = Instance.new("TextLabel")
	label.Name = "Label"
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.Font = Enum.Font.FredokaOne
	label.Text = text
	label.TextScaled = true
	label.TextColor3 = color or Color3.new(1, 1, 1)
	label.TextStrokeTransparency = 0
	label.Parent = bb
	return label
end
TDBuilder.Sign = sign

local function particles(parentPart, props)
	local pe = Instance.new("ParticleEmitter")
	for k, v in pairs(props) do pe[k] = v end
	pe.Parent = parentPart
	return pe
end

----------------------------------------------------------------
-- 燈光
----------------------------------------------------------------
function TDBuilder.SetupLighting()
	local function ensure(className)
		local o = Lighting:FindFirstChildOfClass(className) or Instance.new(className)
		o.Parent = Lighting
		return o
	end
	Lighting.ClockTime = 16.3
	Lighting.Brightness = 2.2
	Lighting.Ambient = C(90, 80, 105)
	Lighting.OutdoorAmbient = C(150, 140, 165)
	local atm = ensure("Atmosphere")
	atm.Density = 0.25
	atm.Haze = 1.1
	atm.Glare = 0.3
	atm.Color = C(255, 220, 230)
	atm.Decay = C(150, 120, 175)
	local bloom = ensure("BloomEffect")
	bloom.Intensity = 0.5
	bloom.Size = 30
	bloom.Threshold = 1.6
	local cc = ensure("ColorCorrectionEffect")
	cc.Saturation = 0.15
	cc.Contrast = 0.05
	cc.TintColor = C(255, 246, 250)
	ensure("SunRaysEffect").Intensity = 0.06
end

----------------------------------------------------------------
-- 裝飾
----------------------------------------------------------------
local PALETTES = {
	{ Roof = C(70, 80, 110), Accent = C(40, 70, 150) },
	{ Roof = C(150, 70, 50), Accent = C(200, 60, 60) },
	{ Roof = C(60, 95, 70), Accent = C(230, 170, 50) },
}

local function house(parent, d, snowy)
	local m = Instance.new("Model")
	m.Name = "House"
	local pal = PALETTES[(d.Seed or 0) % 3 + 1]
	local base = d.CF
	local function at(x, y, z) return base * CFrame.new(x, y, z) end
	local small = { CastShadow = false, CanCollide = false }
	part(m, Vector3.new(14.6, 1, 12.6), at(0, 0.5, 0), STONE, Enum.Material.Slate)
	part(m, Vector3.new(14, 7, 12), at(0, 4.5, 0), WALL)
	for _, x in ipairs({ -6.8, 6.8 }) do
		for _, z in ipairs({ -5.8, 5.8 }) do
			part(m, Vector3.new(0.8, 7, 0.8), at(x, 4.5, z), WOOD, Enum.Material.Wood, small)
		end
	end
	part(m, Vector3.new(14.2, 0.6, 0.4), at(0, 5.2, -6.05), WOOD, Enum.Material.Wood, small)
	part(m, Vector3.new(3, 4.2, 0.3), at(0, 3.1, -6.05), C(60, 40, 30), Enum.Material.Wood, small)
	part(m, Vector3.new(3.6, 1.3, 0.2), at(0, 4.6, -6.3), pal.Accent, Enum.Material.Fabric, small)
	for _, x in ipairs({ -4.5, 4.5 }) do
		local win = part(m, Vector3.new(2.6, 2, 0.2), at(x, 4.4, -6.1), C(255, 235, 180), Enum.Material.Neon, small)
		win.Transparency = 0.25
	end
	local roofColor = snowy and C(245, 250, 255) or pal.Roof
	local roofMat = snowy and Enum.Material.Snow or Enum.Material.Slate
	wedge(m, Vector3.new(15.6, 4, 7.4), at(0, 10, -3.7), roofColor, roofMat)
	wedge(m, Vector3.new(15.6, 4, 7.4), at(0, 10, 3.7) * CFrame.Angles(0, math.pi, 0), roofColor, roofMat)
	part(m, Vector3.new(15.9, 0.6, 0.9), at(0, 12.1, 0), C(40, 40, 50), Enum.Material.Slate, small)
	local lantern = part(m, Vector3.new(1.2, 1.5, 1.2), at(5.5, 6.6, -6.9), C(230, 50, 50), Enum.Material.Neon,
		{ Shape = Enum.PartType.Ball, CastShadow = false, CanCollide = false })
	light(lantern, C(255, 150, 100), 10)
	m.Parent = parent
end

local function sakura(parent, d, scale)
	scale = scale or 1
	local m = Instance.new("Model")
	m.Name = "Sakura"
	local base = d.CF
	local s = scale
	part(m, Vector3.new(1.3, 6, 1.3) * s, base * CFrame.new(0, 3 * s, 0), C(100, 65, 50), Enum.Material.Wood)
	part(m, Vector3.new(0.7, 3, 0.7) * s, base * CFrame.new(1 * s, 5.5 * s, 0) * CFrame.Angles(0, 0, math.rad(-40)), C(100, 65, 50), Enum.Material.Wood, { CastShadow = false })
	local leaf = { Shape = Enum.PartType.Ball, CanCollide = false }
	local main = part(m, Vector3.new(8, 7, 8) * s, base * CFrame.new(0, 8 * s, 0), C(255, 185, 210), Enum.Material.SmoothPlastic, leaf)
	part(m, Vector3.new(5.5, 5, 5.5) * s, base * CFrame.new(3 * s, 7 * s, 1.5 * s), C(255, 165, 195), Enum.Material.SmoothPlastic, leaf)
	part(m, Vector3.new(5.5, 5, 5.5) * s, base * CFrame.new(-2.5 * s, 7.3 * s, -1.8 * s), C(255, 200, 220), Enum.Material.SmoothPlastic, leaf)
	particles(main, {
		Color = ColorSequence.new(C(255, 185, 210)), Rate = 3 * s, Lifetime = NumberRange.new(5, 7),
		Speed = NumberRange.new(0.5, 1.5), SpreadAngle = Vector2.new(180, 180), Acceleration = Vector3.new(0.6, -1.2, 0),
		Size = NumberSequence.new(0.25 * s), Rotation = NumberRange.new(0, 360), RotSpeed = NumberRange.new(-90, 90),
	})
	m.Parent = parent
	return m
end

local function pine(parent, d)
	local m = Instance.new("Model")
	m.Name = "Pine"
	local base = d.CF
	part(m, Vector3.new(1.2, 4, 1.2), base * CFrame.new(0, 2, 0), C(90, 60, 45), Enum.Material.Wood)
	local sizes = { { 7, 3.5, 4.5 }, { 5.5, 3, 7 }, { 3.8, 2.6, 9.2 }, { 2, 2, 11 } }
	for _, s in ipairs(sizes) do
		part(m, Vector3.new(s[1], s[2], s[1]), base * CFrame.new(0, s[3], 0) * CFrame.Angles(0, math.rad(45), 0), C(40, 110, 70), Enum.Material.Grass, { CanCollide = false })
		part(m, Vector3.new(s[1] * 0.85, 0.5, s[1] * 0.85), base * CFrame.new(0, s[3] + s[2] / 2, 0) * CFrame.Angles(0, math.rad(45), 0), C(245, 250, 255), Enum.Material.Snow, { CanCollide = false, CastShadow = false })
	end
	m.Parent = parent
end

local function lantern(parent, d)
	local m = Instance.new("Model")
	m.Name = "StoneLantern"
	local base = d.CF
	local small = { CastShadow = false }
	part(m, Vector3.new(1.8, 0.6, 1.8), base * CFrame.new(0, 0.3, 0), STONE, Enum.Material.Slate)
	part(m, Vector3.new(0.7, 2.2, 0.7), base * CFrame.new(0, 1.7, 0), STONE, Enum.Material.Slate, small)
	part(m, Vector3.new(1.4, 0.3, 1.4), base * CFrame.new(0, 2.95, 0), STONE, Enum.Material.Slate, small)
	local glow = part(m, Vector3.new(0.9, 0.9, 0.9), base * CFrame.new(0, 3.55, 0), C(255, 220, 130), Enum.Material.Neon, small)
	part(m, Vector3.new(2, 0.4, 2), base * CFrame.new(0, 4.2, 0), STONE, Enum.Material.Slate, small)
	part(m, Vector3.new(0.6, 0.5, 0.6), base * CFrame.new(0, 4.6, 0), STONE, Enum.Material.Slate, small)
	light(glow, C(255, 200, 120), 9)
	m.Parent = parent
end

local function bush(parent, d)
	local base = d.CF
	for i = 1, 3 do
		local a = i * 2.1
		part(parent, Vector3.new(2.6, 2.2, 2.6), base * CFrame.new(math.cos(a) * 0.9, 1, math.sin(a) * 0.9), C(70, 150, 70), Enum.Material.Grass,
			{ Shape = Enum.PartType.Ball, CanCollide = false })
	end
end

local function snowman(parent, d)
	local base = d.CF
	part(parent, Vector3.new(3, 3, 3), base * CFrame.new(0, 1.5, 0), C(250, 252, 255), Enum.Material.Snow, { Shape = Enum.PartType.Ball })
	part(parent, Vector3.new(2.2, 2.2, 2.2), base * CFrame.new(0, 3.6, 0), C(250, 252, 255), Enum.Material.Snow, { Shape = Enum.PartType.Ball })
	part(parent, Vector3.new(0.25, 0.25, 0.9), base * CFrame.new(0, 3.6, -1.3), C(255, 140, 40), nil, { CastShadow = false })
	part(parent, Vector3.new(2.4, 0.4, 2.4), base * CFrame.new(0, 2.7, 0), C(220, 50, 50), Enum.Material.Fabric, { CastShadow = false })
end

local function rock(parent, d)
	local base = d.CF
	local r = d.Seed or 0
	part(parent, Vector3.new(5, 4, 4.5), base * CFrame.new(0, 1.6, 0) * CFrame.Angles(math.rad(r % 20), math.rad(r % 90), math.rad(r % 15)), C(60, 50, 50), Enum.Material.Basalt)
	part(parent, Vector3.new(3, 2.5, 3), base * CFrame.new(2, 1, 1.5) * CFrame.Angles(math.rad(r % 30), 0, math.rad(20)), C(75, 60, 55), Enum.Material.Basalt)
end

local function crystal(parent, d, color)
	local base = d.CF
	color = color or C(255, 120, 60)
	for i = 0, 2 do
		local c = part(parent, Vector3.new(1.2, 4 - i, 1.2), base * CFrame.new((i - 1) * 0.9, 2 - i * 0.3, 0) * CFrame.Angles(0, 0, math.rad((i - 1) * 20)), color, Enum.Material.Neon, { CastShadow = false })
		if i == 1 then light(c, color, 12, 2) end
	end
end

local function lavaPool(parent, d)
	local base = d.CF
	part(parent, Vector3.new(9, 0.6, 9), base * CFrame.new(0, 0.1, 0), C(60, 50, 50), Enum.Material.Basalt, { Shape = Enum.PartType.Cylinder, CFrame = base * CFrame.new(0, 0.1, 0) * VERTICAL, Size = Vector3.new(0.6, 9, 9) })
	local lava = part(parent, Vector3.new(0.4, 7, 7), base * CFrame.new(0, 0.3, 0) * VERTICAL, C(255, 100, 20), Enum.Material.Neon, { Shape = Enum.PartType.Cylinder, CanCollide = false })
	light(lava, C(255, 120, 40), 14, 2)
	particles(lava, {
		Color = ColorSequence.new(C(255, 160, 60)), LightEmission = 1, Rate = 4, Lifetime = NumberRange.new(1, 2),
		Speed = NumberRange.new(2, 4), Size = NumberSequence.new(0.3, 0), EmissionDirection = Enum.NormalId.Right,
	})
end

local function pillar(parent, d)
	local base = d.CF
	part(parent, Vector3.new(5, 1, 5), base * CFrame.new(0, 0.5, 0), C(70, 60, 60), Enum.Material.Basalt)
	part(parent, Vector3.new(3.5, 14, 3.5), base * CFrame.new(0, 7.5, 0) * CFrame.Angles(0, 0, math.rad((d.Seed or 0) % 8)), C(90, 75, 70), Enum.Material.Basalt)
	local cap = part(parent, Vector3.new(1.5, 1.5, 1.5), base * CFrame.new(0, 15.5, 0), C(255, 120, 40), Enum.Material.Neon, { Shape = Enum.PartType.Ball })
	light(cap, C(255, 120, 40), 14, 2)
end

local DECOR = {
	House = function(p, d) house(p, d, false) end,
	SnowHouse = function(p, d) house(p, d, true) end,
	Sakura = function(p, d) sakura(p, d) end,
	Pine = pine, Lantern = lantern, Bush = bush, Snowman = snowman,
	Rock = rock, Crystal = function(p, d) crystal(p, d) end, LavaPool = lavaPool, Pillar = pillar,
}

function TDBuilder.Decor(parent, kind, cf, seed)
	local fn = DECOR[kind]
	if fn then fn(parent, { CF = cf, Seed = seed }) end
end

----------------------------------------------------------------
-- 傳送門 / 基地
----------------------------------------------------------------
local function portal(parent, center, color)
	local m = Instance.new("Model")
	m.Name = "Portal"
	local radius = 6.5
	for i = 1, 18 do
		local a = (i / 18) * math.pi * 2
		local pos = center + Vector3.new(0, math.sin(a) * radius, math.cos(a) * radius)
		local tangent = Vector3.new(0, math.cos(a), -math.sin(a))
		part(m, Vector3.new(1, 1, 2.6), CFrame.lookAt(pos, pos + tangent), color, Enum.Material.Neon, { CanCollide = false, CastShadow = false })
	end
	local disc = part(m, Vector3.new(0.3, radius * 2 - 0.5, radius * 2 - 0.5), CFrame.new(center), C(40, 0, 70), Enum.Material.Neon,
		{ Shape = Enum.PartType.Cylinder, Transparency = 0.35, CanCollide = false, CastShadow = false })
	particles(disc, {
		Color = ColorSequence.new(C(200, 120, 255)), LightEmission = 1, Rate = 20, Lifetime = NumberRange.new(1, 2),
		Speed = NumberRange.new(1, 3), Size = NumberSequence.new(0.5, 0), SpreadAngle = Vector2.new(60, 60),
	})
	light(disc, C(170, 80, 255), 18, 3)
	m.Parent = parent
end

local function shrineBase(parent, pos, color)
	local m = Instance.new("Model")
	m.Name = "Base"
	local red = C(200, 40, 40)
	for _, dz in ipairs({ -5, 5 }) do
		part(m, Vector3.new(1.5, 14, 1.5), CFrame.new(pos + Vector3.new(4, 7, dz)), red)
	end
	part(m, Vector3.new(2.5, 1.5, 16), CFrame.new(pos + Vector3.new(4, 14, 0)), red)
	part(m, Vector3.new(1.5, 1, 13), CFrame.new(pos + Vector3.new(4, 11.5, 0)), red)
	local gem = part(m, Vector3.new(5, 5, 5), CFrame.new(pos + Vector3.new(10, 4, 0)) * CFrame.Angles(math.rad(45), 0, math.rad(45)), color, Enum.Material.Neon)
	light(gem, color, 16, 2)
	m.Parent = parent
end

----------------------------------------------------------------
-- 戰場
----------------------------------------------------------------
local THEMES = {
	Sakura = { Ground = C(120, 200, 95), GroundMat = Enum.Material.Grass, Path = C(175, 165, 150), PathMat = Enum.Material.Cobblestone, Gem = C(100, 230, 255) },
	Snow = { Ground = C(235, 242, 250), GroundMat = Enum.Material.Snow, Path = C(150, 160, 180), PathMat = Enum.Material.Cobblestone, Gem = C(150, 220, 255) },
	Lava = { Ground = C(60, 50, 50), GroundMat = Enum.Material.Basalt, Path = C(110, 90, 80), PathMat = Enum.Material.Cobblestone, Gem = C(255, 130, 50) },
}

-- 回傳 { Folder, Placeable, Spawn = CFrame }
function TDBuilder.BuildArena(parent, world, origin)
	local theme = THEMES[world.Theme]
	local folder = Instance.new("Folder")
	folder.Name = "Map"
	folder.Parent = parent
	local placeable = Instance.new("Folder")
	placeable.Name = "Placeable"
	placeable.Parent = folder

	part(placeable, Vector3.new(240, 1, 240), CFrame.new(origin + Vector3.new(0, -0.5, 0)), theme.Ground, theme.GroundMat, { Name = "Ground" })
	local wp = world.Waypoints
	for i = 1, #wp - 1 do
		local a, b = origin + wp[i], origin + wp[i + 1]
		local len = (b - a).Magnitude + Config.PathWidth
		part(placeable, Vector3.new(Config.PathWidth, 0.2, len), CFrame.lookAt((a + b) / 2, b) + Vector3.new(0, 0.1, 0),
			theme.Path, theme.PathMat, { Name = "Path", CanCollide = false })
		if world.Theme == "Lava" then
			-- 道路兩側的熔岩光
			for _, side in ipairs({ -1, 1 }) do
				local off = CFrame.lookAt((a + b) / 2, b) * CFrame.new(side * (Config.PathWidth / 2 + 0.3), 0.15, 0)
				part(folder, Vector3.new(0.5, 0.15, len - Config.PathWidth), off, C(255, 110, 30), Enum.Material.Neon, { CanCollide = false, CastShadow = false })
			end
		end
	end
	portal(folder, origin + wp[1] + Vector3.new(-3, 7, 0), world.Theme == "Lava" and C(255, 80, 30) or C(120, 40, 200))
	shrineBase(folder, origin + wp[#wp], theme.Gem)

	local decor = Instance.new("Folder")
	decor.Name = "Decor"
	decor.Parent = folder
	for _, d in ipairs(world.Decor) do
		TDBuilder.Decor(decor, d.Type, CFrame.new(origin + Vector3.new(d.X, 0, d.Z)) * CFrame.Angles(0, math.rad(d.Rot or 0), 0), d.Seed)
	end

	-- 指揮台（玩家出生點）
	local deck = origin + Vector3.new(0, 0, 108)
	part(folder, Vector3.new(36, 1, 12), CFrame.new(deck + Vector3.new(0, 0.5, 0)), C(120, 110, 105), Enum.Material.Slate)
	for _, x in ipairs({ -17, 17 }) do
		local f = part(folder, Vector3.new(1, 6, 1), CFrame.new(deck + Vector3.new(x, 3.5, 0)), C(200, 40, 40))
		part(folder, Vector3.new(1.6, 1.6, 1.6), CFrame.new(deck + Vector3.new(x, 7, 0)), C(255, 200, 120), Enum.Material.Neon, { Shape = Enum.PartType.Ball })
		light(f, C(255, 180, 100), 14)
	end

	-- 天氣
	local sky = part(folder, Vector3.new(220, 1, 220), CFrame.new(origin + Vector3.new(0, 60, 0)), Color3.new(), nil,
		{ Transparency = 1, CanCollide = false, CanQuery = false, CastShadow = false })
	if world.Theme == "Snow" then
		particles(sky, {
			Color = ColorSequence.new(Color3.new(1, 1, 1)), Rate = 60, Lifetime = NumberRange.new(8, 12),
			Speed = NumberRange.new(4, 7), EmissionDirection = Enum.NormalId.Bottom, Size = NumberSequence.new(0.35),
			SpreadAngle = Vector2.new(15, 15),
		})
	elseif world.Theme == "Lava" then
		particles(sky, {
			Color = ColorSequence.new(C(255, 140, 50)), LightEmission = 1, Rate = 25, Lifetime = NumberRange.new(6, 9),
			Speed = NumberRange.new(2, 4), EmissionDirection = Enum.NormalId.Bottom, Size = NumberSequence.new(0.25, 0),
		})
	else
		particles(sky, {
			Color = ColorSequence.new(C(255, 185, 210)), Rate = 20, Lifetime = NumberRange.new(10, 14),
			Speed = NumberRange.new(3, 5), EmissionDirection = Enum.NormalId.Bottom, Size = NumberSequence.new(0.3),
			Rotation = NumberRange.new(0, 360), RotSpeed = NumberRange.new(-90, 90),
		})
	end

	return { Folder = folder, Placeable = placeable, Spawn = CFrame.new(deck + Vector3.new(0, 4, 0)) * CFrame.Angles(0, 0, 0) }
end

----------------------------------------------------------------
-- 大廳主城
-- 回傳 { Spawn, StoryPads = { {Part, Sign} ... }, ChallengePad, SummonPart, WorkshopPart }
----------------------------------------------------------------
function TDBuilder.BuildLobby(parent)
	local lobby = Instance.new("Folder")
	lobby.Name = "Lobby"
	lobby.Parent = parent
	local result = { StoryPads = {} }

	-- 地面
	part(lobby, Vector3.new(4, 220, 220), CFrame.new(0, -2, 0) * VERTICAL, C(120, 200, 95), Enum.Material.Grass, { Shape = Enum.PartType.Cylinder })
	part(lobby, Vector3.new(1, 130, 130), CFrame.new(0, 0.05, 0) * VERTICAL, C(190, 180, 170), Enum.Material.Slate, { Shape = Enum.PartType.Cylinder })
	part(lobby, Vector3.new(1.1, 40, 40), CFrame.new(0, 0.1, 0) * VERTICAL, C(210, 200, 190), Enum.Material.Marble, { Shape = Enum.PartType.Cylinder })
	-- 中央池塘 + 大櫻花樹
	part(lobby, Vector3.new(1.6, 30, 30), CFrame.new(0, 0.3, 0) * VERTICAL, C(150, 140, 130), Enum.Material.Slate, { Shape = Enum.PartType.Cylinder })
	local water = part(lobby, Vector3.new(1.7, 27, 27), CFrame.new(0, 0.35, 0) * VERTICAL, C(90, 170, 230), Enum.Material.Glass, { Shape = Enum.PartType.Cylinder, Transparency = 0.3, CanCollide = false })
	water.Reflectance = 0.2
	part(lobby, Vector3.new(4, 9, 9), CFrame.new(0, 1.5, 0) * VERTICAL, C(150, 140, 130), Enum.Material.Slate, { Shape = Enum.PartType.Cylinder })
	sakura(lobby, { CF = CFrame.new(0, 3.5, 0) }, 2.6)

	-- 出生點
	local spawn = Instance.new("SpawnLocation")
	spawn.Anchored = true
	spawn.Size = Vector3.new(12, 1, 12)
	spawn.CFrame = CFrame.new(0, 0.6, 50)
	spawn.Neutral = true
	spawn.Duration = 0
	spawn.Color = C(255, 200, 220)
	spawn.Material = Enum.Material.Marble
	spawn.Parent = lobby
	result.Spawn = CFrame.new(0, 4, 50)

	-- 外圍石燈籠與小攤
	for i = 0, 15 do
		local a = i / 16 * math.pi * 2
		local x, z = math.cos(a) * 68, math.sin(a) * 68
		-- 東西兩邊是傳送台區，不放燈籠
		if not (math.abs(x) > 40 and math.abs(z) < 45) then
			lantern(lobby, { CF = CFrame.new(x, 0, z) })
		end
	end
	for i = 0, 7 do
		local a = (i + 0.5) / 8 * math.pi * 2
		local pos = Vector3.new(math.cos(a) * 85, 0, math.sin(a) * 85)
		if not (math.abs(pos.X) > 60 and math.abs(pos.Z) < 50) then
			local cf = CFrame.lookAt(pos, Vector3.new(0, 0, 0))
			house(lobby, { CF = cf * CFrame.Angles(0, math.pi, 0), Seed = i })
		end
	end

	-- 北：召喚神殿
	local shrine = Vector3.new(0, 0, -50)
	part(lobby, Vector3.new(30, 2, 20), CFrame.new(shrine + Vector3.new(0, 1, 0)), C(200, 195, 190), Enum.Material.Marble)
	for i = 1, 3 do
		part(lobby, Vector3.new(10, 0.5 * i, 2), CFrame.new(shrine + Vector3.new(0, 0.25 * i, 10 + (4 - i) * 2)), C(190, 185, 180), Enum.Material.Marble)
	end
	local red = C(210, 40, 50)
	for _, x in ipairs({ -9, 9 }) do
		part(lobby, Vector3.new(1.8, 18, 1.8), CFrame.new(shrine + Vector3.new(x, 11, 6)), red)
	end
	part(lobby, Vector3.new(24, 2, 3), CFrame.new(shrine + Vector3.new(0, 20, 6)), C(40, 30, 30))
	part(lobby, Vector3.new(21, 1.2, 1.8), CFrame.new(shrine + Vector3.new(0, 17, 6)), red)
	local orb = part(lobby, Vector3.new(7, 7, 7), CFrame.new(shrine + Vector3.new(0, 9, -2)), C(255, 120, 200), Enum.Material.Neon,
		{ Shape = Enum.PartType.Ball, Name = "SummonOrb" })
	light(orb, C(255, 140, 220), 30, 3)
	particles(orb, {
		Color = ColorSequence.new(C(255, 200, 240), C(150, 120, 255)), LightEmission = 1, Rate = 25,
		Lifetime = NumberRange.new(1.5, 2.5), Speed = NumberRange.new(2, 5), Size = NumberSequence.new(0.6, 0),
		SpreadAngle = Vector2.new(180, 180),
	})
	sign(orb, "✨ 召喚神殿 ✨", C(255, 200, 240), UDim2.fromOffset(320, 70), Vector3.new(0, 7, 0))
	result.SummonPart = orb

	-- 東：冒險之門（4 個傳送台）
	local gate = Vector3.new(58, 0, 0)
	part(lobby, Vector3.new(20, 1, 70), CFrame.new(gate + Vector3.new(4, 0.5, 0)), C(80, 90, 130), Enum.Material.Slate)
	part(lobby, Vector3.new(2, 26, 74), CFrame.new(gate + Vector3.new(14, 13, 0)), C(60, 65, 100), Enum.Material.Slate)
	local banner = part(lobby, Vector3.new(0.5, 6, 40), CFrame.new(gate + Vector3.new(12.8, 21, 0)), C(120, 160, 255), Enum.Material.Neon)
	sign(banner, "⚔️ 冒險之門", C(200, 220, 255), UDim2.fromOffset(360, 80), Vector3.new(-2, 0, 0))
	for i = 1, 4 do
		local pos = gate + Vector3.new(4, 1.1, -27 + (i - 1) * 18)
		local pad = part(lobby, Vector3.new(0.4, 9, 9), CFrame.new(pos) * VERTICAL, C(120, 170, 255), Enum.Material.Neon,
			{ Shape = Enum.PartType.Cylinder, Name = "StoryPad" .. i, Transparency = 0.2 })
		part(lobby, Vector3.new(0.3, 10.5, 10.5), CFrame.new(pos - Vector3.new(0, 0.1, 0)) * VERTICAL, C(50, 55, 80), Enum.Material.Metal, { Shape = Enum.PartType.Cylinder })
		for _, dz in ipairs({ -5, 5 }) do
			local post = part(lobby, Vector3.new(1, 9, 1), CFrame.new(pos + Vector3.new(4, 4.5, dz)), C(50, 55, 80), Enum.Material.Metal)
			part(lobby, Vector3.new(1.2, 0.6, 1.2), CFrame.new(pos + Vector3.new(4, 9.3, dz)), C(120, 170, 255), Enum.Material.Neon)
			post.CanCollide = false
		end
		particles(pad, {
			Color = ColorSequence.new(C(150, 200, 255)), LightEmission = 1, Rate = 10, Lifetime = NumberRange.new(1, 1.5),
			Speed = NumberRange.new(3, 5), Size = NumberSequence.new(0.3, 0), EmissionDirection = Enum.NormalId.Right,
		})
		local label = sign(pad, "空房間\n走進來開始冒險", C(220, 235, 255), UDim2.fromOffset(240, 70), Vector3.new(0, 9, 0))
		table.insert(result.StoryPads, { Part = pad, Sign = label })
	end

	-- 西：每日挑戰
	local chal = Vector3.new(-58, 0, 0)
	part(lobby, Vector3.new(20, 1, 24), CFrame.new(chal + Vector3.new(-4, 0.5, 0)), C(110, 60, 70), Enum.Material.Slate)
	part(lobby, Vector3.new(2, 22, 26), CFrame.new(chal + Vector3.new(-14, 11, 0)), C(90, 45, 55), Enum.Material.Slate)
	local cpos = chal + Vector3.new(-4, 1.1, 0)
	local cpad = part(lobby, Vector3.new(0.4, 10, 10), CFrame.new(cpos) * VERTICAL, C(255, 90, 90), Enum.Material.Neon,
		{ Shape = Enum.PartType.Cylinder, Name = "ChallengePad", Transparency = 0.2 })
	particles(cpad, {
		Color = ColorSequence.new(C(255, 140, 120)), LightEmission = 1, Rate = 12, Lifetime = NumberRange.new(1, 1.5),
		Speed = NumberRange.new(3, 5), Size = NumberSequence.new(0.35, 0), EmissionDirection = Enum.NormalId.Right,
	})
	local clabel = sign(cpad, "🔥 每日挑戰", C(255, 200, 190), UDim2.fromOffset(300, 90), Vector3.new(0, 10, 0))
	result.ChallengePad = { Part = cpad, Sign = clabel }

	-- 西南：潛能工坊
	local ws = Vector3.new(-38, 0, 38)
	local wsCF = CFrame.lookAt(ws, Vector3.new(0, 0, 0))
	part(lobby, Vector3.new(14, 1, 10), wsCF * CFrame.new(0, 0.5, 0), C(120, 90, 70), Enum.Material.WoodPlanks)
	part(lobby, Vector3.new(12, 3, 2), wsCF * CFrame.new(0, 2.5, -3), C(140, 100, 70), Enum.Material.Wood)
	for _, x in ipairs({ -6, 6 }) do
		part(lobby, Vector3.new(0.8, 8, 0.8), wsCF * CFrame.new(x, 4.5, 3), WOOD, Enum.Material.Wood)
	end
	wedge(lobby, Vector3.new(14, 2.5, 7), wsCF * CFrame.new(0, 9.3, -0.5), C(60, 110, 160))
	local cube = part(lobby, Vector3.new(2, 2, 2), wsCF * CFrame.new(0, 5, -3) * CFrame.Angles(math.rad(45), math.rad(45), 0), C(120, 255, 220), Enum.Material.Neon, { Name = "WorkshopCube" })
	light(cube, C(120, 255, 220), 14, 2)
	sign(cube, "🧊 潛能工坊", C(170, 255, 230), UDim2.fromOffset(260, 60), Vector3.new(0, 4, 0))
	result.WorkshopPart = cube

	-- 四周的小櫻花樹
	for _, p in ipairs({ Vector3.new(30, 0, 30), Vector3.new(-30, 0, -30), Vector3.new(30, 0, -30), Vector3.new(-22, 0, 58), Vector3.new(22, 0, 58) }) do
		sakura(lobby, { CF = CFrame.new(p) }, 1.2)
	end
	return result
end

----------------------------------------------------------------
-- 敵人模型：回傳 body（主體）與 extras = { {part, offset} }，方便用 BulkMoveTo 一起移動
----------------------------------------------------------------
function TDBuilder.BuildEnemy(def, parent)
	local s = def.Size
	local extras = {}
	local body = part(nil, Vector3.new(s, s * (def.Shape == "Slime" and 0.8 or 1), s), CFrame.new(), def.Color, Enum.Material.SmoothPlastic,
		{ CanCollide = false, CanQuery = false, CastShadow = false })
	if def.Shape == "Slime" then
		body.Shape = Enum.PartType.Ball
		body.Material = Enum.Material.Glass
		body.Transparency = 0.15
	end
	local function add(size, offset, color, props)
		local p = part(nil, size, CFrame.new(), color, Enum.Material.SmoothPlastic, { CanCollide = false, CanQuery = false, CastShadow = false })
		if props then for k, v in pairs(props) do p[k] = v end end
		p.Parent = body
		table.insert(extras, { part = p, offset = offset })
		return p
	end
	-- 眼睛
	local eyeColor = def.Boss and C(255, 40, 40) or Color3.new(0, 0, 0)
	for _, x in ipairs({ -1, 1 }) do
		add(Vector3.new(s * 0.2, s * 0.28, 0.1), CFrame.new(x * s * 0.22, s * 0.12, -s / 2 - 0.05), eyeColor, { Material = Enum.Material.Neon })
		add(Vector3.new(s * 0.07, s * 0.07, 0.05), CFrame.new(x * s * 0.22 + s * 0.04, s * 0.18, -s / 2 - 0.1), Color3.new(1, 1, 1), { Material = Enum.Material.Neon })
	end
	if def.Shape == "Beast" then
		for _, x in ipairs({ -1, 1 }) do
			add(Vector3.new(s * 0.3, s * 0.45, s * 0.15), CFrame.new(x * s * 0.3, s * 0.65, 0), def.Color)
		end
		add(Vector3.new(s * 0.15, s * 0.15, s * 0.9), CFrame.new(0, 0, s * 0.8) * CFrame.Angles(math.rad(-25), 0, 0), def.Color)
	elseif def.Shape == "Oni" then
		for _, x in ipairs({ -1, 1 }) do
			add(Vector3.new(s * 0.15, s * 0.4, s * 0.15), CFrame.new(x * s * 0.28, s * 0.65, -s * 0.1) * CFrame.Angles(0, 0, math.rad(-x * 15)), C(250, 240, 220))
		end
		add(Vector3.new(s * 0.5, s * 0.1, 0.1), CFrame.new(0, -s * 0.2, -s / 2 - 0.05), C(255, 255, 240))
	elseif def.Shape == "Knight" then
		add(Vector3.new(s * 1.05, s * 0.35, s * 1.05), CFrame.new(0, s * 0.4, 0), C(170, 175, 190), { Material = Enum.Material.Metal })
		add(Vector3.new(s * 0.7, s * 0.08, 0.1), CFrame.new(0, s * 0.15, -s / 2 - 0.06), def.Boss and C(255, 40, 80) or C(120, 220, 255), { Material = Enum.Material.Neon })
	end
	if def.Boss then
		for i = 0, 4 do
			local a = i * math.pi * 2 / 5
			add(Vector3.new(s * 0.12, s * 0.3, s * 0.12), CFrame.new(math.cos(a) * s * 0.3, s * 0.68, math.sin(a) * s * 0.3), C(255, 210, 60), { Material = Enum.Material.Neon })
		end
		light(body, def.Color, s * 3, 2)
	end
	body.Parent = parent
	return body, extras
end

return TDBuilder
