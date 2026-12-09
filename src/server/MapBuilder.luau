--!strict
-- Server/MapBuilder.luau
-- Builds the Safe Zone Hub (Showcase Bases, Center Monument, Upgrades Pad, Top Stealers Board,
-- Wooden Tutorial Sign) connected to the BIG 5-Biome Meteor Corridor!

local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))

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

local function makeSurfaceSign(part: BasePart, face: Enum.NormalId, text: string, textColor: Color3?)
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

function MapBuilder.Build(): { BasePlot }
	local existing = workspace:FindFirstChild("StealAMeteor")
	if existing then
		existing:Destroy()
	end

	-- Bright vibrant daytime sky matching reference
	Lighting.ClockTime = 13.5
	Lighting.Ambient = Color3.fromRGB(145, 155, 175)

	local root = Instance.new("Folder")
	root.Name = "StealAMeteor"
	root.Parent = workspace

	local width = Config.CORRIDOR_WIDTH
	local wallH = Config.WALL_HEIGHT

	-- 1. SAFE ZONE HUB (Z: 0 to +110)
	local safeZ = 55
	makePart({
		Name = "SafeZoneGrass",
		Size = Vector3.new(width + 70, 4, 110),
		Position = Vector3.new(0, -2, safeZ),
		Color = Color3.fromRGB(82, 212, 95),
		TopSurface = Enum.SurfaceType.Studs,
	}, root)

	-- Stone Stud Walkway down the middle of the Safe Zone
	makePart({
		Name = "StoneWalkway",
		Size = Vector3.new(22, 0.4, 108),
		Position = Vector3.new(0, 0.2, safeZ),
		Color = Color3.fromRGB(150, 155, 165),
		TopSurface = Enum.SurfaceType.Studs,
	}, root)

	-- Center "STEAL A METEOR" Monument + Floating Glowing Meteor
	local monument = makePart({
		Name = "CenterMonument",
		Size = Vector3.new(16, 7, 16),
		Position = Vector3.new(0, 3.5, 42),
		Color = Color3.fromRGB(55, 58, 72),
	}, root)
	makePart({
		Name = "MonumentGlowRing",
		Size = Vector3.new(18, 1, 18),
		Position = Vector3.new(0, 0.5, 42),
		Color = Color3.fromRGB(255, 165, 30),
		Material = Enum.Material.Neon,
	}, root)
	makeBillboard(monument, "☄️ STEAL A METEOR", 13, Color3.fromRGB(255, 195, 50), 300)

	makePart({
		Name = "FloatingCenterMeteor",
		Shape = Enum.PartType.Ball,
		Size = Vector3.new(9, 9, 9),
		Position = Vector3.new(0, 14, 42),
		Color = Color3.fromRGB(255, 115, 25),
		Material = Enum.Material.Neon,
		CanCollide = false,
	}, root)

	-- Wooden Tutorial Sign (Left of walkway)
	local tutSign = makePart({
		Name = "TutorialSign",
		Size = Vector3.new(14, 8, 1.2),
		Position = Vector3.new(-22, 5, 78),
		Color = Color3.fromRGB(145, 92, 50),
	}, root)
	makeSurfaceSign(tutSign, Enum.NormalId.Front, "🔒 Steal other players' meteors!\n⭐ Upgrade your base!\n🏆 Be the richest!", Color3.fromRGB(255, 245, 220))
	makeSurfaceSign(tutSign, Enum.NormalId.Back, "🔒 Steal other players' meteors!\n⭐ Upgrade your base!\n🏆 Be the richest!", Color3.fromRGB(255, 245, 220))

	-- Purple Glowing UPGRADES Pad (Right of walkway)
	local upgPad = makePart({
		Name = "UpgradesPad",
		Size = Vector3.new(14, 1.4, 10),
		Position = Vector3.new(22, 0.7, 78),
		Color = Color3.fromRGB(215, 75, 255),
		Material = Enum.Material.Neon,
	}, root)
	makeBillboard(upgPad, "⬆️ UPGRADES", 5.5, Color3.fromRGB(235, 150, 255), 220)

	-- Top Stealers Leaderboard Board (Right side)
	local lbBoard = makePart({
		Name = "TopStealersBoard",
		Size = Vector3.new(16, 16, 1.8),
		Position = Vector3.new(38, 8.5, 58),
		Color = Color3.fromRGB(58, 45, 38),
	}, root)
	makeSurfaceSign(lbBoard, Enum.NormalId.Front, "👑 TOP STEALERS\n1. Climb to #1!\n2. Steal Mythic Meteors\n3. Rebirth for 2x Luck", Color3.fromRGB(255, 220, 95))

	-- Safe Zone Divider Line at Z = 0
	local safeLine = makePart({
		Name = "SafeZoneLine",
		Size = Vector3.new(width, 0.5, 3),
		Position = Vector3.new(0, 0.25, 0),
		Color = Color3.fromRGB(56, 210, 255),
		Material = Enum.Material.Neon,
	}, root)
	makeBillboard(safeLine, "🛡️ SAFE ZONE — ENTER CORRIDOR FOR METEORS!", 6, Color3.fromRGB(120, 240, 255), 340)

	-- 2. BIG 5-BIOME CORRIDOR (stretching along -Z!)
	for _, biome in ipairs(Config.Biomes) do
		local zStart = -((biome.Index - 1) * Config.ZONE_LENGTH)
		local zCenter = zStart - (Config.ZONE_LENGTH / 2)

		local zoneFloor = makePart({
			Name = "BiomeFloor_" .. biome.Id,
			Size = Vector3.new(width, 4, Config.ZONE_LENGTH),
			Position = Vector3.new(0, -2, zCenter),
			Color = biome.FloorColor,
			TopSurface = Enum.SurfaceType.Studs,
		}, root)
		makeBillboard(zoneFloor, string.format("☄️ %s (%.0fx Luck)", biome.Name, biome.LuckBonus), 10, Color3.new(1, 1, 1))

		makePart({
			Name = "LeftWall_" .. biome.Id,
			Size = Vector3.new(8, wallH, Config.ZONE_LENGTH),
			Position = Vector3.new(-(width / 2) - 4, wallH / 2 - 2, zCenter),
			Color = biome.WallColor,
		}, root)
		makePart({
			Name = "RightWall_" .. biome.Id,
			Size = Vector3.new(8, wallH, Config.ZONE_LENGTH),
			Position = Vector3.new((width / 2) + 4, wallH / 2 - 2, zCenter),
			Color = biome.WallColor,
		}, root)
	end

	-- Giant Cosmic Portal Arch at the end of Zone 5
	local endZ = -(#Config.Biomes * Config.ZONE_LENGTH)
	local portalArch = makePart({
		Name = "CosmicPortalArch",
		Size = Vector3.new(width, 36, 10),
		Position = Vector3.new(0, 18, endZ),
		Color = Color3.fromRGB(125, 60, 255),
		Material = Enum.Material.Neon,
		Transparency = 0.2,
	}, root)
	makeBillboard(portalArch, "🌌 COSMIC ABYSS PORTAL — 1/1M SECRETS!", 22, Color3.fromRGB(0, 255, 215), 360)

	-- 3. 8 SLEEK SHOWCASE BASES (matching reference image!)
	local plots: { BasePlot } = {}
	local baseThemes = {
		{ Frame = Color3.fromRGB(58, 64, 80),   Glow = Color3.fromRGB(0, 195, 255) },   -- Sleek Slate + Cyan
		{ Frame = Color3.fromRGB(220, 55, 65),  Glow = Color3.fromRGB(255, 95, 105) },  -- Red Base
		{ Frame = Color3.fromRGB(145, 65, 225), Glow = Color3.fromRGB(190, 115, 255) }, -- Purple Base
		{ Frame = Color3.fromRGB(240, 175, 35), Glow = Color3.fromRGB(255, 215, 75) },  -- Gold Base
		{ Frame = Color3.fromRGB(45, 185, 130), Glow = Color3.fromRGB(85, 255, 185) },  -- Emerald Base
		{ Frame = Color3.fromRGB(235, 105, 40), Glow = Color3.fromRGB(255, 155, 75) },  -- Orange Base
		{ Frame = Color3.fromRGB(45, 135, 235), Glow = Color3.fromRGB(95, 200, 255) },  -- Cobalt Base
		{ Frame = Color3.fromRGB(225, 65, 165), Glow = Color3.fromRGB(255, 125, 215) }, -- Pink Base
	}

	for i = 1, Config.NUM_BASES do
		local side = if i <= 4 then -1 else 1
		local rowIdx = if i <= 4 then i else (i - 4)
		local bx = side * 66
		local bz = 18 + (rowIdx - 1) * 24
		local centerCF = CFrame.lookAt(Vector3.new(bx, 0, bz), Vector3.new(0, 0, bz))
		local theme = baseThemes[i]

		local baseFolder = Instance.new("Folder")
		baseFolder.Name = "SpaceBase_" .. i
		baseFolder.Parent = root

		-- Base Showcase Floor + Neon Inner Floor Glow
		makePart({
			Name = "BaseFloor",
			Size = Vector3.new(22, 1.5, 26),
			CFrame = centerCF * CFrame.new(0, 0.5, 0),
			Color = Color3.fromRGB(28, 32, 46),
		}, baseFolder)
		makePart({
			Name = "InnerGlowFloor",
			Size = Vector3.new(18, 0.3, 20),
			CFrame = centerCF * CFrame.new(0, 1.3, 1),
			Color = theme.Glow,
			Material = Enum.Material.Neon,
			Transparency = 0.45,
		}, baseFolder)

		-- Thick Colored Showcase Frame (Back, Left, Right, Roof)
		makePart({ Name = "BackWall",  Size = Vector3.new(22, 13, 2),  CFrame = centerCF * CFrame.new(0, 7.5, 12),   Color = theme.Frame }, baseFolder)
		makePart({ Name = "LeftWall",  Size = Vector3.new(2, 13, 26),  CFrame = centerCF * CFrame.new(-10, 7.5, 0),  Color = theme.Frame }, baseFolder)
		makePart({ Name = "RightWall", Size = Vector3.new(2, 13, 26),  CFrame = centerCF * CFrame.new(10, 7.5, 0),   Color = theme.Frame }, baseFolder)
		makePart({ Name = "Roof",      Size = Vector3.new(22, 2, 26),  CFrame = centerCF * CFrame.new(0, 14.5, 0),   Color = theme.Frame }, baseFolder)

		-- Bold Top Header Sign Box ("YOUR BASE" style)
		local signBox = makePart({
			Name = "HeaderSignBox",
			Size = Vector3.new(18, 3.2, 2.2),
			CFrame = centerCF * CFrame.new(0, 16.5, -11.5),
			Color = Color3.fromRGB(26, 30, 42),
		}, baseFolder)
		local signLabel = makeSurfaceSign(signBox, Enum.NormalId.Front, "BASE #" .. i, Color3.new(1, 1, 1))

		-- Neon Trim Strip under Sign
		makePart({
			Name = "SignTrim",
			Size = Vector3.new(20, 0.6, 2.4),
			CFrame = centerCF * CFrame.new(0, 14.8, -11.5),
			Color = theme.Glow,
			Material = Enum.Material.Neon,
		}, baseFolder)

		-- Laser Shield Barrier
		local shieldBarrier = makePart({
			Name = "LaserShield",
			Size = Vector3.new(18, 12, 1),
			CFrame = centerCF * CFrame.new(0, 7, -12),
			Color = theme.Glow,
			Material = Enum.Material.ForceField,
			Transparency = 1,
			CanCollide = false,
		}, baseFolder)

		-- Shield Console
		local console = makePart({
			Name = "ShieldConsole",
			Size = Vector3.new(2.2, 3.8, 1.8),
			CFrame = centerCF * CFrame.new(-8, 2.8, -9),
			Color = theme.Glow,
			Material = Enum.Material.Neon,
		}, baseFolder)
		local shieldPrompt = Instance.new("ProximityPrompt")
		shieldPrompt.ActionText = "Lock Shield"
		shieldPrompt.ObjectText = "Shield Console"
		shieldPrompt.HoldDuration = 0
		shieldPrompt.MaxActivationDistance = 10
		shieldPrompt.Parent = console

		-- Energy Core Clicker
		local energyCore = makePart({
			Name = "EnergyCore",
			Shape = Enum.PartType.Ball,
			Size = Vector3.new(3.6, 3.6, 3.6),
			CFrame = centerCF * CFrame.new(0, 4.2, -6),
			Color = Color3.fromRGB(255, 165, 35),
			Material = Enum.Material.Neon,
		}, baseFolder)
		local coreClick = Instance.new("ClickDetector")
		coreClick.MaxActivationDistance = 20
		coreClick.Parent = energyCore

		-- Cash Collector Pad
		local cashPad = makePart({
			Name = "CashCollector",
			Size = Vector3.new(6.5, 0.8, 4.5),
			CFrame = centerCF * CFrame.new(6, 1.5, -9),
			Color = Color3.fromRGB(60, 255, 140),
			Material = Enum.Material.Neon,
		}, baseFolder)
		local cashLabel = makeBillboard(cashPad, "🪙 $0", 4, Color3.fromRGB(110, 255, 165))

		-- 6 Glowing Showcase Pedestals inside the bay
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
