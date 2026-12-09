--!strict
-- Server/MapBuilder.luau
-- Builds the exact Steal a Meteor Plaza Map Concept:
-- 1. Central Meteor Spawn + Monument  2. 8 Showcase Player Bases in a Ring
-- 3. Stealing Zone  4. Purple Upgrades Pad  5. Live Top Stealers Leaderboard
-- 6. Meteor Skybox (Floating Asteroids, Glowing Planets, Blocky Trees & Perimeter Walls)

local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))

local DataManager = require(script.Parent:WaitForChild("DataManager"))

local MapBuilder = {}

export type BasePlot = {
	Index: number,
	Folder: Folder,
	CenterCFrame: CFrame,
	SpawnCFrame: CFrame,
	Owner: Player?,
	SignLabel: TextLabel,
	ShieldBarrier: BasePart,
	ShieldPrompt: ProximityPrompt,
	EnergyCore: BasePart,
	CoreClick: ClickDetector,
	CashPad: BasePart,
	CashLabel: TextLabel,
	Pedestals: { { Part: BasePart, Prompt: ProximityPrompt, Orb: BasePart? } },
}

local function makePart(props: { [string]: any }, parent: Instance): Part
	local p = Instance.new("Part")
	p.Anchored = true
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Material = Enum.Material.SmoothPlastic
	for k, v in pairs(props) do
		(p :: any)[k] = v
	end
	p.Parent = parent
	return p
end

local function makeBillboard(parent: BasePart, text: string, offsetY: number, color: Color3?, sizeX: number?): TextLabel
	local bb = Instance.new("BillboardGui")
	bb.Size = UDim2.new(0, sizeX or 240, 0, 56)
	bb.StudsOffset = Vector3.new(0, offsetY, 0)
	bb.AlwaysOnTop = true
	bb.Parent = parent

	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.new(1, 0, 1, 0)
	lbl.BackgroundTransparency = 1
	lbl.Text = text
	lbl.TextColor3 = color or Color3.new(1, 1, 1)
	lbl.TextStrokeTransparency = 0.15
	lbl.Font = Enum.Font.FredokaOne
	lbl.TextScaled = true
	lbl.Parent = bb
	return lbl
end

local function makeSurfaceSign(part: BasePart, face: Enum.NormalId, text: string, textColor: Color3?): TextLabel
	local sg = Instance.new("SurfaceGui")
	sg.Face = face
	sg.Parent = part

	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.new(1, -16, 1, -16)
	lbl.Position = UDim2.new(0, 8, 0, 8)
	lbl.BackgroundTransparency = 1
	lbl.Font = Enum.Font.FredokaOne
	lbl.TextColor3 = textColor or Color3.new(1, 1, 1)
	lbl.TextStrokeTransparency = 0.2
	lbl.TextScaled = true
	lbl.Text = text
	lbl.Parent = sg
	return lbl
end

local function buildTree(pos: Vector3, parent: Instance)
	makePart({
		Name = "Trunk",
		Size = Vector3.new(3, 9, 3),
		Position = pos + Vector3.new(0, 4.5, 0),
		Color = Color3.fromRGB(130, 82, 46),
	}, parent)
	makePart({
		Name = "Leaves",
		Size = Vector3.new(10, 8, 10),
		Position = pos + Vector3.new(0, 11.5, 0),
		Color = Color3.fromRGB(68, 195, 72),
		TopSurface = Enum.SurfaceType.Studs,
	}, parent)
end

function MapBuilder.Build(): { BasePlot }
	local existing = workspace:FindFirstChild("StealAMeteor")
	if existing then
		existing:Destroy()
	end

	-- Bright vibrant sky matching the reference concept
	Lighting.ClockTime = 13.5
	Lighting.Ambient = Color3.fromRGB(150, 165, 190)

	local root = Instance.new("Folder")
	root.Name = "StealAMeteor"
	root.Parent = workspace

	-- Main Grass Stud Plaza
	makePart({
		Name = "PlazaGrass",
		Size = Vector3.new(280, 4, 280),
		Position = Vector3.new(0, -2, 0),
		Color = Color3.fromRGB(82, 212, 95),
		TopSurface = Enum.SurfaceType.Studs,
	}, root)

	-- Stone Stud Cross Walkways
	makePart({
		Name = "WalkwayNS",
		Size = Vector3.new(22, 0.4, 240),
		Position = Vector3.new(0, 0.2, 0),
		Color = Color3.fromRGB(150, 155, 165),
		TopSurface = Enum.SurfaceType.Studs,
	}, root)
	makePart({
		Name = "WalkwayEW",
		Size = Vector3.new(240, 0.4, 22),
		Position = Vector3.new(0, 0.2, 0),
		Color = Color3.fromRGB(150, 155, 165),
		TopSurface = Enum.SurfaceType.Studs,
	}, root)

	-- 1. CENTRAL METEOR SPAWN PLATFORM & MONUMENT
	makePart({
		Name = "CentralSpawnPad",
		Shape = Enum.PartType.Cylinder,
		Size = Vector3.new(1.2, 86, 86),
		CFrame = CFrame.new(0, 0.6, 0) * CFrame.Angles(0, 0, math.rad(90)),
		Color = Color3.fromRGB(110, 115, 130),
		TopSurface = Enum.SurfaceType.Studs,
	}, root)

	makePart({
		Name = "CenterGlowRing",
		Shape = Enum.PartType.Cylinder,
		Size = Vector3.new(1.4, 26, 26),
		CFrame = CFrame.new(0, 0.7, 0) * CFrame.Angles(0, 0, math.rad(90)),
		Color = Color3.fromRGB(255, 165, 30),
		Material = Enum.Material.Neon,
	}, root)

	local monument = makePart({
		Name = "CenterMonument",
		Size = Vector3.new(16, 7, 16),
		Position = Vector3.new(0, 4, 0),
		Color = Color3.fromRGB(52, 56, 70),
	}, root)
	makeBillboard(monument, "☄️ STEAL A METEOR", 13, Color3.fromRGB(255, 195, 50), 320)

	-- Giant Hovering Showcase Meteor above Center Monument
	makePart({
		Name = "FloatingCenterMeteor",
		Shape = Enum.PartType.Ball,
		Size = Vector3.new(10, 10, 10),
		Position = Vector3.new(0, 16, 0),
		Color = Color3.fromRGB(255, 110, 20),
		Material = Enum.Material.Neon,
		CanCollide = false,
	}, root)

	-- 2. WOODEN TUTORIAL SIGN (Front-Left of Walkway)
	local tutSign = makePart({
		Name = "TutorialSign",
		Size = Vector3.new(15, 8.5, 1.4),
		Position = Vector3.new(-24, 5.2, 58),
		Color = Color3.fromRGB(145, 92, 50),
	}, root)
	makeSurfaceSign(tutSign, Enum.NormalId.Front, "🔒 Steal other players' meteors!\n⭐ Upgrade your base!\n🏆 Be the richest!", Color3.fromRGB(255, 245, 220))
	makeSurfaceSign(tutSign, Enum.NormalId.Back, "🔒 Steal other players' meteors!\n⭐ Upgrade your base!\n🏆 Be the richest!", Color3.fromRGB(255, 245, 220))

	-- 3. UPGRADE AREA (Purple Glowing Pad on Front-Right)
	local upgPad = makePart({
		Name = "UpgradesPad",
		Size = Vector3.new(16, 1.4, 12),
		Position = Vector3.new(24, 0.7, 58),
		Color = Color3.fromRGB(215, 75, 255),
		Material = Enum.Material.Neon,
	}, root)
	makeBillboard(upgPad, "⬆️ UPGRADES (Press E)", 5.5, Color3.fromRGB(240, 170, 255), 260)

	-- 4. LIVE "TOP STEALERS" LEADERBOARD (Right Side)
	local lbBoard = makePart({
		Name = "TopStealersBoard",
		Size = Vector3.new(18, 18, 2),
		Position = Vector3.new(46, 9.5, 36),
		Color = Color3.fromRGB(58, 45, 38),
	}, root)
	local lbFront = makeSurfaceSign(lbBoard, Enum.NormalId.Front, "👑 TOP STEALERS\nLoading...", Color3.fromRGB(255, 220, 95))
	local lbBack = makeSurfaceSign(lbBoard, Enum.NormalId.Back, "👑 TOP STEALERS\nLoading...", Color3.fromRGB(255, 220, 95))

	-- Live Leaderboard Updater
	task.spawn(function()
		while true do
			task.wait(3)
			local list = {}
			for _, p in ipairs(Players:GetPlayers()) do
				local d = DataManager.GetData(p)
				table.insert(list, { Name = p.DisplayName, Cash = if d then math.floor(d.Cash) else 0 })
			end
			table.sort(list, function(a, b) return a.Cash > b.Cash end)
			local lines = { "👑 TOP STEALERS" }
			for idx = 1, math.min(5, #list) do
				table.insert(lines, string.format("%d. %s — $%d", idx, list[idx].Name, list[idx].Cash))
			end
			local txt = table.concat(lines, "\n")
			lbFront.Text = txt
			lbBack.Text = txt
		end
	end)

	-- 5. METEOR SKYBOX (Floating Asteroids, Glowing Planets, Blocky Trees & Perimeter Walls)
	local skyFolder = Instance.new("Folder")
	skyFolder.Name = "MeteorSkybox"
	skyFolder.Parent = root

	for i = 1, 16 do
		local a = (i / 16) * math.pi * 2
		local r = 75 + math.random(15, 70)
		local h = 45 + math.random(10, 60)
		makePart({
			Name = "FloatingAsteroid_" .. i,
			Size = Vector3.new(math.random(7, 15), math.random(7, 14), math.random(7, 15)),
			CFrame = CFrame.new(math.cos(a) * r, h, math.sin(a) * r) * CFrame.Angles(math.random(), math.random(), math.random()),
			Color = Color3.fromRGB(105, 110, 128),
		}, skyFolder)
	end

	-- Glowing Planets in the Sky
	makePart({
		Name = "GlowingPlanet_1",
		Shape = Enum.PartType.Ball,
		Size = Vector3.new(26, 26, 26),
		Position = Vector3.new(-120, 110, -140),
		Color = Color3.fromRGB(175, 85, 255),
		Material = Enum.Material.Neon,
	}, skyFolder)
	makePart({
		Name = "GlowingPlanet_2",
		Shape = Enum.PartType.Ball,
		Size = Vector3.new(18, 18, 18),
		Position = Vector3.new(135, 95, -110),
		Color = Color3.fromRGB(255, 165, 55),
		Material = Enum.Material.Neon,
	}, skyFolder)

	-- Perimeter Stone/Grass Canyon Walls + Blocky Trees
	for i = 1, 4 do
		local isNS = (i <= 2)
		local sign = if i % 2 == 1 then -1 else 1
		local pos = if isNS then Vector3.new(0, 10, sign * 136) else Vector3.new(sign * 136, 10, 0)
		local sz = if isNS then Vector3.new(280, 22, 8) else Vector3.new(8, 22, 280)
		makePart({ Name = "PerimeterWall_" .. i, Size = sz, Position = pos, Color = Color3.fromRGB(115, 120, 132) }, root)
	end

	for i = 1, 10 do
		local a = (i / 10) * math.pi * 2 + 0.2
		buildTree(Vector3.new(math.cos(a) * 116, 0, math.sin(a) * 116), root)
	end

	-- 6. 8 SLEEK SHOWCASE PLAYER BASES IN A RING AROUND CENTRAL METEOR SPAWN
	local plots: { BasePlot } = {}
	local baseThemes = {
		{ Frame = Color3.fromRGB(58, 64, 80),   Glow = Color3.fromRGB(0, 195, 255) },   -- Slate + Cyan
		{ Frame = Color3.fromRGB(220, 55, 65),  Glow = Color3.fromRGB(255, 95, 105) },  -- Red
		{ Frame = Color3.fromRGB(145, 65, 225), Glow = Color3.fromRGB(190, 115, 255) }, -- Purple
		{ Frame = Color3.fromRGB(240, 175, 35), Glow = Color3.fromRGB(255, 215, 75) },  -- Gold
		{ Frame = Color3.fromRGB(45, 185, 130), Glow = Color3.fromRGB(85, 255, 185) },  -- Emerald
		{ Frame = Color3.fromRGB(235, 105, 40), Glow = Color3.fromRGB(255, 155, 75) },  -- Orange
		{ Frame = Color3.fromRGB(45, 135, 235), Glow = Color3.fromRGB(95, 200, 255) },  -- Cobalt
		{ Frame = Color3.fromRGB(225, 65, 165), Glow = Color3.fromRGB(255, 125, 215) }, -- Pink
	}

	local ringRadius = 86
	for i = 1, Config.NUM_BASES do
		local angle = ((i - 1) / Config.NUM_BASES) * math.pi * 2
		local pos = Vector3.new(math.cos(angle) * ringRadius, 0, math.sin(angle) * ringRadius)
		local centerCF = CFrame.lookAt(pos, Vector3.new(0, 0, 0))
		local theme = baseThemes[i]

		local baseFolder = Instance.new("Folder")
		baseFolder.Name = "SpaceBase_" .. i
		baseFolder.Parent = root

		makePart({ Name = "BaseFloor", Size = Vector3.new(22, 1.5, 26), CFrame = centerCF * CFrame.new(0, 0.5, 0), Color = Color3.fromRGB(28, 32, 46) }, baseFolder)
		makePart({ Name = "InnerGlowFloor", Size = Vector3.new(18, 0.3, 20), CFrame = centerCF * CFrame.new(0, 1.3, 1), Color = theme.Glow, Material = Enum.Material.Neon, Transparency = 0.45 }, baseFolder)

		makePart({ Name = "BackWall",  Size = Vector3.new(22, 13, 2), CFrame = centerCF * CFrame.new(0, 7.5, 12),  Color = theme.Frame }, baseFolder)
		makePart({ Name = "LeftWall",  Size = Vector3.new(2, 13, 26), CFrame = centerCF * CFrame.new(-10, 7.5, 0), Color = theme.Frame }, baseFolder)
		makePart({ Name = "RightWall", Size = Vector3.new(2, 13, 26), CFrame = centerCF * CFrame.new(10, 7.5, 0),  Color = theme.Frame }, baseFolder)
		makePart({ Name = "Roof",      Size = Vector3.new(22, 2, 26), CFrame = centerCF * CFrame.new(0, 14.5, 0),  Color = theme.Frame }, baseFolder)

		local signBox = makePart({ Name = "HeaderSignBox", Size = Vector3.new(18, 3.2, 2.2), CFrame = centerCF * CFrame.new(0, 16.5, -11.5), Color = Color3.fromRGB(26, 30, 42) }, baseFolder)
		local signLabel = makeSurfaceSign(signBox, Enum.NormalId.Front, "BASE #" .. i, Color3.new(1, 1, 1))
		makePart({ Name = "SignTrim", Size = Vector3.new(20, 0.6, 2.4), CFrame = centerCF * CFrame.new(0, 14.8, -11.5), Color = theme.Glow, Material = Enum.Material.Neon }, baseFolder)

		local shieldBarrier = makePart({ Name = "LaserShield", Size = Vector3.new(18, 12, 1), CFrame = centerCF * CFrame.new(0, 7, -12), Color = theme.Glow, Material = Enum.Material.ForceField, Transparency = 1, CanCollide = false }, baseFolder)

		local console = makePart({ Name = "ShieldConsole", Size = Vector3.new(2.2, 3.8, 1.8), CFrame = centerCF * CFrame.new(-8, 2.8, -9), Color = theme.Glow, Material = Enum.Material.Neon }, baseFolder)
		local shieldPrompt = Instance.new("ProximityPrompt")
		shieldPrompt.ActionText = "Lock Shield"
		shieldPrompt.ObjectText = "Shield Console"
		shieldPrompt.HoldDuration = 0
		shieldPrompt.MaxActivationDistance = 10
		shieldPrompt.Parent = console

		local energyCore = makePart({ Name = "EnergyCore", Shape = Enum.PartType.Ball, Size = Vector3.new(3.6, 3.6, 3.6), CFrame = centerCF * CFrame.new(0, 4.2, -6), Color = Color3.fromRGB(255, 165, 35), Material = Enum.Material.Neon }, baseFolder)
		local coreClick = Instance.new("ClickDetector")
		coreClick.MaxActivationDistance = 20
		coreClick.Parent = energyCore

		local cashPad = makePart({ Name = "CashCollector", Size = Vector3.new(6.5, 0.8, 4.5), CFrame = centerCF * CFrame.new(6, 1.5, -9), Color = Color3.fromRGB(60, 255, 140), Material = Enum.Material.Neon }, baseFolder)
		local cashLabel = makeBillboard(cashPad, "🪙 $0", 4, Color3.fromRGB(110, 255, 165))

		local pedestals = {}
		for slot = 1, Config.STARTER_PEDESTALS do
			local col = ((slot - 1) % 3) - 1
			local row = math.floor((slot - 1) / 3)
			local ped = makePart({
				Name = "Pedestal_" .. slot,
				Shape = Enum.PartType.Cylinder,
				Size = Vector3.new(1.2, 4.6, 4.6),
				CFrame = centerCF * CFrame.new(col * 5.6, 1.8, 1.5 + row * 6.8) * CFrame.Angles(0, 0, math.rad(90)),
				Color = theme.Glow,
				Material = Enum.Material.Neon,
			}, baseFolder)

			local stealPrompt = Instance.new("ProximityPrompt")
			stealPrompt.ActionText = "Steal Meteor!"
			stealPrompt.ObjectText = "Pedestal #" .. slot
			stealPrompt.HoldDuration = 1.2
			stealPrompt.MaxActivationDistance = 9
			stealPrompt.Enabled = false
			stealPrompt.Parent = ped

			table.insert(pedestals, { Part = ped, Prompt = stealPrompt, Orb = nil })
		end

		table.insert(plots, {
			Index = i,
			Folder = baseFolder,
			CenterCFrame = centerCF,
			SpawnCFrame = centerCF * CFrame.new(0, 5, -15),
			Owner = nil,
			SignLabel = signLabel,
			ShieldBarrier = shieldBarrier,
			ShieldPrompt = shieldPrompt,
			EnergyCore = energyCore,
			CoreClick = coreClick,
			CashPad = cashPad,
			CashLabel = cashLabel,
			Pedestals = pedestals,
		})
	end

	return plots
end

return MapBuilder
