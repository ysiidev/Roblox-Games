--!strict
-- Server/MeteorSpawner.luau
-- Spawns 3D glowing meteors across all 5 progressive Biomes (further = rarer & bigger!)

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local Meteors = require(Shared:WaitForChild("Meteors"))
local Remotes = require(Shared:WaitForChild("Remotes"))

local DataManager = require(script.Parent:WaitForChild("DataManager"))
local StealSystem = require(script.Parent:WaitForChild("StealSystem"))

local MeteorSpawner = {}
MeteorSpawner.IsShowerActive = false

local activeCount = 0

local function rollRarity(luckMult: number): string
	local weights = {
		{ Name = "Common",    Weight = Config.Rarities.Common.Weight },
		{ Name = "Rare",      Weight = Config.Rarities.Rare.Weight * math.pow(luckMult, 0.5) },
		{ Name = "Epic",      Weight = Config.Rarities.Epic.Weight * math.pow(luckMult, 0.7) },
		{ Name = "Legendary", Weight = Config.Rarities.Legendary.Weight * math.pow(luckMult, 0.9) },
		{ Name = "Mythic",    Weight = Config.Rarities.Mythic.Weight * math.pow(luckMult, 1.0) },
		{ Name = "Secret",    Weight = Config.Rarities.Secret.Weight * luckMult },
	}
	local total = 0
	for _, e in ipairs(weights) do
		total += e.Weight
	end
	local roll = math.random() * total
	local cum = 0
	for _, e in ipairs(weights) do
		cum += e.Weight
		if roll <= cum then
			return e.Name
		end
	end
	return "Common"
end

local function rollMutation(isShower: boolean): string
	local roll = math.random()
	local cum = 0
	for _, mName in ipairs({ "Rainbow", "Glitched", "Radioactive", "Golden", "Normal" }) do
		local def = Config.Mutations[mName]
		cum += if isShower then def.ShowerChance else def.Chance
		if roll <= cum then
			return mName
		end
	end
	return "Normal"
end

function MeteorSpawner.SpawnOne()
	if activeCount >= Config.MAX_CRATER_METEORS then
		return
	end

	-- Pick a random biome along the 5-zone corridor
	local biome = Config.Biomes[math.random(1, #Config.Biomes)]
	local zStart = -((biome.Index - 1) * Config.ZONE_LENGTH)
	local landX = math.random(-math.floor(Config.CORRIDOR_WIDTH / 2 - 12), math.floor(Config.CORRIDOR_WIDTH / 2 - 12))
	local landZ = zStart - math.random(12, Config.ZONE_LENGTH - 12)

	local showerMult = if MeteorSpawner.IsShowerActive then Config.SHOWER_LUCK_MULT else 1.0
	local rarity = rollRarity(biome.LuckBonus * showerMult)
	local pool = Meteors.GetByRarity(rarity)
	local def = pool[math.random(1, #pool)]
	local mutation = rollMutation(MeteorSpawner.IsShowerActive)
	local mutDef = Config.Mutations[mutation] or Config.Mutations.Normal

	local landPos = Vector3.new(landX, def.Size * 0.5 + 0.5, landZ)
	local skyPos = landPos + Vector3.new(math.random(-20, 20), 115, math.random(-20, 20))

	local orb = Instance.new("Part")
	orb.Name = "CorridorMeteor_" .. def.Id
	orb.Shape = Enum.PartType.Ball
	orb.Size = Vector3.new(def.Size, def.Size, def.Size)
	orb.Position = skyPos
	orb.Anchored = true
	orb.CanCollide = false
	orb.Material = Enum.Material.Neon
	orb.Color = if mutation ~= "Normal" then mutDef.Color else def.Color
	orb.Parent = workspace

	activeCount += 1

	local fallTween = TweenService:Create(orb, TweenInfo.new(0.8, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
		Position = landPos,
	})
	fallTween:Play()

	fallTween.Completed:Connect(function()
		if not orb.Parent then
			return
		end

		local inc = DataManager.GetMeteorIncome(def.Id, mutation)
		local mutTag = if mutation ~= "Normal" then ("[" .. mutation .. "] ") else ""
		local costText = if def.BuyCost > 0 then ("$" .. def.BuyCost) else "FREE"

		local bb = Instance.new("BillboardGui")
		bb.Size = UDim2.new(0, 210, 0, 58)
		bb.StudsOffset = Vector3.new(0, def.Size * 0.7 + 2, 0)
		bb.AlwaysOnTop = true
		bb.Parent = orb

		local lbl = Instance.new("TextLabel")
		lbl.Size = UDim2.new(1, 0, 1, 0)
		lbl.BackgroundTransparency = 1
		lbl.Font = Enum.Font.FredokaOne
		lbl.TextScaled = true
		lbl.TextStrokeTransparency = 0.2
		lbl.TextColor3 = Config.Rarities[def.Rarity].Color
		lbl.Text = string.format("%s%s\n+$%d/s | %s", mutTag, def.Name, inc, costText)
		lbl.Parent = bb

		local prompt = Instance.new("ProximityPrompt")
		prompt.ActionText = if def.BuyCost > 0 then ("Buy ($" .. def.BuyCost .. ")") else "Grab Meteor"
		prompt.ObjectText = mutTag .. def.Name
		prompt.HoldDuration = 0.3
		prompt.MaxActivationDistance = 12
		prompt.Parent = orb

		local claimed = false
		prompt.Triggered:Connect(function(player: Player)
			if claimed or StealSystem.IsCarrying(player) then
				return
			end
			local data = DataManager.GetData(player)
			if not data or data.Cash < def.BuyCost then
				return
			end
			claimed = true
			data.Cash -= def.BuyCost
			DataManager.SyncToClient(player)
			activeCount = math.max(0, activeCount - 1)
			orb:Destroy()
			StealSystem.StartCarry(player, def.Id, mutation, nil, nil)
		end)

		if Config.Rarities[def.Rarity].Announce then
			Remotes.GetEvent("ServerAlert"):FireAllClients(
				string.format("☄️ %s %s%s LANDED IN %s!", string.upper(def.Rarity), mutTag, def.Name, biome.Name)
			)
		end

		task.delay(Config.METEOR_LIFETIME, function()
			if orb and orb.Parent and not claimed then
				activeCount = math.max(0, activeCount - 1)
				orb:Destroy()
			end
		end)
	end)
end

function MeteorSpawner.Start()
	task.spawn(function()
		while true do
			local waitTime = if MeteorSpawner.IsShowerActive then Config.SHOWER_SPAWN_INTERVAL else Config.NORMAL_SPAWN_INTERVAL
			task.wait(waitTime)
			MeteorSpawner.SpawnOne()
		end
	end)
end

return MeteorSpawner
