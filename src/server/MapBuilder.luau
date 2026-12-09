--!strict
-- Server/MapBuilder.luau
-- Procedurally builds the 3D Neon Sci-Fi Space Arena:
-- Center Impact Crater + 8 Player Space Bases (Pedestals, Laser Shield, Energy Core, Cash Pad)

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
	bb.Size = UDim2.new(0, 220, 0, 52)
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

	-- Sci-fi space atmosphere
	Lighting.ClockTime = 21
	Lighting.Ambient = Color3.fromRGB(55, 55, 95)
	Lighting.OutdoorAmbient = Color3.fromRGB(70, 65, 115)

	local root = Instance.new("Folder")
	root.Name = "StealAMeteor"
	root.Parent = workspace

	-- Main Space Platform
	makePart({
		Name = "ArenaFloor",
		Size = Vector3.new(440, 6, 440),
		Position = Vector3.new(0, -3, 0),
		Color = Color3.fromRGB(18, 20, 42),
		Material = Enum.Material.SmoothPlastic,
	}, root)

	-- Center Impact Crater
	local craterFolder = Instance.new("Folder")
	craterFolder.Name = "ImpactCrater"
	craterFolder.Parent = root

	local craterDisc = makePart({
		Name = "CraterFloor",
		Shape = Enum.PartType.Cylinder,
		Size = Vector3.new(1.5, Config.CRATER_RADIUS * 2, Config.CRATER_RADIUS * 2),
		CFrame = CFrame.new(0, 0.2, 0) * CFrame.Angles(0, 0, math.rad(90)),
		Color = Color3.fromRGB(32, 22, 68),
		Material = Enum.Material.Neon,
		Transparency = 0.25,
	}, craterFolder)
	makeBillboard(craterDisc, "☄️ IMPACT CRATER — GRAB METEORS!", 14, Color3.fromRGB(255, 195, 90))

	-- Build 8 Space Bases in a ring facing the center crater
	local plots: { BasePlot } = {}
	local baseColors = {
		Color3.fromRGB(56, 182, 255),
		Color3.fromRGB(255, 85, 145),
		Color3.fromRGB(255, 195, 50),
		Color3.fromRGB(165, 90, 255),
		Color3.fromRGB(60, 235, 160),
		Color3.fromRGB(255, 120, 55),
		Color3.fromRGB(90, 240, 255),
		Color3.fromRGB(255, 95, 220),
	}

	for i = 1, Config.NUM_BASES do
		local angle = ((i - 1) / Config.NUM_BASES) * math.pi * 2
		local pos = Vector3.new(math.cos(angle) * Config.BASE_RING_RADIUS, 0, math.sin(angle) * Config.BASE_RING_RADIUS)
		local centerCF = CFrame.lookAt(pos, Vector3.new(0, 0, 0))
		local accent = baseColors[i]

		local baseFolder = Instance.new("Folder")
		baseFolder.Name = "SpaceBase_" .. i
		baseFolder.Parent = root

		-- Base Floor
		makePart({
			Name = "BaseFloor",
			Size = Vector3.new(44, 2, 48),
			CFrame = centerCF * CFrame.new(0, 0.5, 0),
			Color = Color3.fromRGB(28, 32, 58),
		}, baseFolder)

		-- Back, Left, Right Walls
		makePart({
			Name = "BackWall",
			Size = Vector3.new(44, 14, 2),
			CFrame = centerCF * CFrame.new(0, 8, 23),
			Color = Color3.fromRGB(24, 28, 52),
		}, baseFolder)
		makePart({
			Name = "LeftWall",
			Size = Vector3.new(2, 14, 48),
			CFrame = centerCF * CFrame.new(-21, 8, 0),
			Color = Color3.fromRGB(24, 28, 52),
		}, baseFolder)
		makePart({
			Name = "RightWall",
			Size = Vector3.new(2, 14, 48),
			CFrame = centerCF * CFrame.new(21, 8, 0),
			Color = Color3.fromRGB(24, 28, 52),
		}, baseFolder)

		-- Neon Roof Arch + Owner Sign
		local arch = makePart({
			Name = "FrontArch",
			Size = Vector3.new(44, 2.5, 2.5),
			CFrame = centerCF * CFrame.new(0, 15, -23),
			Color = accent,
			Material = Enum.Material.Neon,
		}, baseFolder)
		local signLabel = makeBillboard(arch, "EMPTY SPACE BASE #" .. i, 5, accent)

		-- Laser Shield Barrier (Doorway)
		local shieldBarrier = makePart({
			Name = "LaserShield",
			Size = Vector3.new(40, 13, 1.2),
			CFrame = centerCF * CFrame.new(0, 7.5, -23),
			Color = Color3.fromRGB(0, 225, 255),
			Material = Enum.Material.ForceField,
			Transparency = 1,
			CanCollide = false,
		}, baseFolder)

		-- Shield Console
		local console = makePart({
			Name = "ShieldConsole",
			Size = Vector3.new(3, 4.5, 2),
			CFrame = centerCF * CFrame.new(-16, 3.2, -18),
			Color = Color3.fromRGB(0, 200, 255),
			Material = Enum.Material.Neon,
		}, baseFolder)
		makeBillboard(console, "🛡️ SHIELD CONSOLE", 4, Color3.fromRGB(120, 235, 255))

		local shieldPrompt = Instance.new("ProximityPrompt")
		shieldPrompt.ActionText = "Lock Laser Shield"
		shieldPrompt.ObjectText = "Shield Console"
		shieldPrompt.HoldDuration = 0
		shieldPrompt.MaxActivationDistance = 12
		shieldPrompt.Parent = console

		-- Energy Core (Clicker Station!)
		local energyCore = makePart({
			Name = "EnergyCore",
			Shape = Enum.PartType.Ball,
			Size = Vector3.new(5.5, 5.5, 5.5),
			CFrame = centerCF * CFrame.new(0, 5.5, -8),
			Color = Color3.fromRGB(255, 160, 40),
			Material = Enum.Material.Neon,
		}, baseFolder)
		makeBillboard(energyCore, "⚡ CLICK ENERGY CORE!", 5, Color3.fromRGB(255, 225, 95))

		local coreClick = Instance.new("ClickDetector")
		coreClick.MaxActivationDistance = 24
		coreClick.Parent = energyCore

		-- Cash Collector Pad
		local cashPad = makePart({
			Name = "CashCollector",
			Size = Vector3.new(10, 1, 6),
			CFrame = centerCF * CFrame.new(13, 1.6, -18),
			Color = Color3.fromRGB(60, 255, 140),
			Material = Enum.Material.Neon,
		}, baseFolder)
		local cashLabel = makeBillboard(cashPad, "🪙 COLLECT: $0", 4.5, Color3.fromRGB(110, 255, 165))

		-- 6 Starter Meteor Pedestals (2 rows of 3)
		local pedestals = {}
		for slot = 1, Config.STARTER_PEDESTALS do
			local col = ((slot - 1) % 3) - 1 -- -1, 0, 1
			local row = math.floor((slot - 1) / 3) -- 0, 1
			local ped = makePart({
				Name = "Pedestal_" .. slot,
				Size = Vector3.new(6, 2, 6),
				CFrame = centerCF * CFrame.new(col * 12, 2, 4 + row * 12),
				Color = Color3.fromRGB(50, 56, 92),
			}, baseFolder)

			local stealPrompt = Instance.new("ProximityPrompt")
			stealPrompt.ActionText = "Steal Meteor!"
			stealPrompt.ObjectText = "Pedestal #" .. slot
			stealPrompt.HoldDuration = 1.2
			stealPrompt.MaxActivationDistance = 10
			stealPrompt.Enabled = false
			stealPrompt.Parent = ped

			table.insert(pedestals, {
				Part = ped,
				Prompt = stealPrompt,
				Orb = nil,
			})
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
