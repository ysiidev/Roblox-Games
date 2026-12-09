--!strict
-- Server/MapBuilder.luau
-- Builds the BIG Multi-Biome Corridor Map + Safe Zone + 8 Player Bases + Cosmic Portal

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

local function makeBillboard(parent: BasePart, text: string, offsetY: number, color: Color3?): TextLabel
	local bb = Instance.new("BillboardGui")
	bb.Size = UDim2.new(0, 240, 0, 56)
	bb.StudsOffset = Vector3.new(0, offsetY, 0)
	bb.AlwaysOnTop = true
	bb.Parent = parent

	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.new(1, 0, 1, 0)
	lbl.BackgroundTransparency = 1
	lbl.Text = text
	lbl.TextColor3 = color or Color3.new(1, 1, 1)
	lbl.TextStrokeTransparency = 0.2
	lbl.Font = Enum.Font.FredokaOne
	lbl.TextScaled = true
	lbl.Parent = bb
	return lbl
end

function MapBuilder.Build(): { BasePlot }
	local existing = workspace:FindFirstChild("StealAMeteor")
	if existing then
		existing:Destroy()
	end

	-- Bright vibrant daytime sky (matches reference!)
	Lighting.ClockTime = 14
	Lighting.Ambient = Color3.fromRGB(140, 145, 165)

	local root = Instance.new("Folder")
	root.Name = "StealAMeteor"
	root.Parent = workspace

	local width = Config.CORRIDOR_WIDTH
	local wallH = Config.WALL_HEIGHT

	-- 1. SAFE ZONE (Z: 0 to +SAFE_ZONE_LENGTH)
	local safeZ = Config.SAFE_ZONE_LENGTH / 2
	makePart({
		Name = "SafeZoneFloor",
		Size = Vector3.new(width + 60, 4, Config.SAFE_ZONE_LENGTH),
		Position = Vector3.new(0, -2, safeZ),
		Color = Color3.fromRGB(85, 220, 115),
	}, root)

	-- Safe Zone Divider Line at Z = 0
	local safeLine = makePart({
		Name = "SafeZoneLine",
		Size = Vector3.new(width, 0.4, 3),
		Position = Vector3.new(0, 0.2, 0),
		Color = Color3.fromRGB(56, 200, 255),
		Material = Enum.Material.Neon,
	}, root)
	makeBillboard(safeLine, "🛡️ SAFE ZONE — BRING METEORS HERE!", 6, Color3.fromRGB(120, 240, 255))

	-- 2. BIG 5-BIOME CORRIDOR (stretching along -Z!)
	for _, biome in ipairs(Config.Biomes) do
		local zStart = -((biome.Index - 1) * Config.ZONE_LENGTH)
		local zCenter = zStart - (Config.ZONE_LENGTH / 2)

		local zoneFloor = makePart({
			Name = "BiomeFloor_" .. biome.Id,
			Size = Vector3.new(width, 4, Config.ZONE_LENGTH),
			Position = Vector3.new(0, -2, zCenter),
			Color = biome.FloorColor,
		}, root)
		makeBillboard(zoneFloor, string.format("☄️ %s (%.0fx Luck)", biome.Name, biome.LuckBonus), 10, Color3.new(1, 1, 1))

		-- Left & Right Canyon Walls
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

	-- Giant Cosmic Portal Arch at the very end of Zone 5!
	local endZ = -(#Config.Biomes * Config.ZONE_LENGTH)
	local portalArch = makePart({
		Name = "CosmicPortalArch",
		Size = Vector3.new(width, 36, 10),
		Position = Vector3.new(0, 18, endZ),
		Color = Color3.fromRGB(125, 60, 255),
		Material = Enum.Material.Neon,
		Transparency = 0.2,
	}, root)
	makeBillboard(portalArch, "🌌 COSMIC ABYSS PORTAL — 1/1M SECRETS!", 22, Color3.fromRGB(0, 255, 215))

	-- 3. 8 PLAYER SPACE BASES lined up in the SAFE ZONE (4 on Left, 4 on Right)
	local plots: { BasePlot } = {}
	local baseColors = {
		Color3.fromRGB(56, 182, 255), Color3.fromRGB(255, 85, 145),
		Color3.fromRGB(255, 195, 50), Color3.fromRGB(165, 90, 255),
		Color3.fromRGB(60, 235, 160), Color3.fromRGB(255, 120, 55),
		Color3.fromRGB(90, 240, 255), Color3.fromRGB(255, 95, 220),
	}

	for i = 1, Config.NUM_BASES do
		local side = if i <= 4 then -1 else 1
		local rowIdx = if i <= 4 then i else (i - 4)
		local bx = side * 62
		local bz = 14 + (rowIdx - 1) * 22
		local centerCF = CFrame.lookAt(Vector3.new(bx, 0, bz), Vector3.new(0, 0, bz))
		local accent = baseColors[i]

		local baseFolder = Instance.new("Folder")
		baseFolder.Name = "SpaceBase_" .. i
		baseFolder.Parent = root

		makePart({
			Name = "BaseFloor",
			Size = Vector3.new(20, 1.5, 24),
			CFrame = centerCF * CFrame.new(0, 0.5, 0),
			Color = Color3.fromRGB(32, 36, 62),
		}, baseFolder)

		local arch = makePart({
			Name = "FrontArch",
			Size = Vector3.new(20, 2, 2),
			CFrame = centerCF * CFrame.new(0, 12, -11),
			Color = accent,
			Material = Enum.Material.Neon,
		}, baseFolder)
		local signLabel = makeBillboard(arch, "EMPTY BASE #" .. i, 4, accent)

		local shieldBarrier = makePart({
			Name = "LaserShield",
			Size = Vector3.new(19, 11, 1),
			CFrame = centerCF * CFrame.new(0, 6, -11),
			Color = Color3.fromRGB(0, 225, 255),
			Material = Enum.Material.ForceField,
			Transparency = 1,
			CanCollide = false,
		}, baseFolder)

		local console = makePart({
			Name = "ShieldConsole",
			Size = Vector3.new(2.5, 4, 2),
			CFrame = centerCF * CFrame.new(-7.5, 2.5, -8),
			Color = Color3.fromRGB(0, 200, 255),
			Material = Enum.Material.Neon,
		}, baseFolder)
		local shieldPrompt = Instance.new("ProximityPrompt")
		shieldPrompt.ActionText = "Lock Shield"
		shieldPrompt.ObjectText = "Shield Console"
		shieldPrompt.HoldDuration = 0
		shieldPrompt.MaxActivationDistance = 10
		shieldPrompt.Parent = console

		local energyCore = makePart({
			Name = "EnergyCore",
			Shape = Enum.PartType.Ball,
			Size = Vector3.new(4, 4, 4),
			CFrame = centerCF * CFrame.new(0, 4, -5),
			Color = Color3.fromRGB(255, 160, 40),
			Material = Enum.Material.Neon,
		}, baseFolder)
		local coreClick = Instance.new("ClickDetector")
		coreClick.MaxActivationDistance = 20
		coreClick.Parent = energyCore

		local cashPad = makePart({
			Name = "CashCollector",
			Size = Vector3.new(7, 1, 5),
			CFrame = centerCF * CFrame.new(6, 1.4, -8),
			Color = Color3.fromRGB(60, 255, 140),
			Material = Enum.Material.Neon,
		}, baseFolder)
		local cashLabel = makeBillboard(cashPad, "🪙 $0", 4, Color3.fromRGB(110, 255, 165))

		local pedestals = {}
		for slot = 1, Config.STARTER_PEDESTALS do
			local col = ((slot - 1) % 3) - 1
			local row = math.floor((slot - 1) / 3)
			local ped = makePart({
				Name = "Pedestal_" .. slot,
				Size = Vector3.new(4.5, 1.6, 4.5),
				CFrame = centerCF * CFrame.new(col * 6, 1.6, 2 + row * 7),
				Color = Color3.fromRGB(52, 58, 96),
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
			SpawnCFrame = centerCF * CFrame.new(0, 5, -14),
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
