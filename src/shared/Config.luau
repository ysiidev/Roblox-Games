--!strict
-- Shared/Config.luau
-- Central configuration for Steal a Meteor (Big Multi-Biome Corridor + Safe Zone Map)

local Config = {}

Config.GAME_NAME = "Steal a Meteor"
Config.VERSION = "2.0.0-BigMap"

-- Big Corridor Map Geometry (matches Steal An Egg style!)
Config.CORRIDOR_WIDTH = 130
Config.SAFE_ZONE_LENGTH = 90
Config.ZONE_LENGTH = 140
Config.WALL_HEIGHT = 28

Config.NUM_BASES = 8
Config.STARTER_PEDESTALS = 6
Config.MAX_PEDESTALS = 12

-- 5 Progressive Meteor Biomes stretching away from Safe Zone
Config.Biomes = {
	{
		Id = "LunarMeadows",
		Name = "Zone 1: Lunar Meadows",
		Index = 1,
		LuckBonus = 1.0,
		FloorColor = Color3.fromRGB(70, 200, 110),
		WallColor = Color3.fromRGB(165, 115, 75),
		MinRarity = "Common",
	},
	{
		Id = "SolarDunes",
		Name = "Zone 2: Solar Dunes",
		Index = 2,
		LuckBonus = 2.0,
		FloorColor = Color3.fromRGB(235, 205, 130),
		WallColor = Color3.fromRGB(210, 175, 100),
		MinRarity = "Rare",
	},
	{
		Id = "CometTundra",
		Name = "Zone 3: Comet Tundra",
		Index = 3,
		LuckBonus = 4.0,
		FloorColor = Color3.fromRGB(155, 225, 255),
		WallColor = Color3.fromRGB(110, 175, 230),
		MinRarity = "Epic",
	},
	{
		Id = "MagmaRift",
		Name = "Zone 4: Magma Rift",
		Index = 4,
		LuckBonus = 8.0,
		FloorColor = Color3.fromRGB(75, 35, 45),
		WallColor = Color3.fromRGB(185, 65, 40),
		MinRarity = "Legendary",
	},
	{
		Id = "CosmicAbyss",
		Name = "Zone 5: Cosmic Abyss",
		Index = 5,
		LuckBonus = 20.0,
		FloorColor = Color3.fromRGB(25, 18, 55),
		WallColor = Color3.fromRGB(115, 55, 215),
		MinRarity = "Mythic",
	},
}

-- Shield & Core Clicker
Config.SHIELD_DURATION = 60
Config.SHIELD_COOLDOWN = 30
Config.CORE_SHIELD_REDUCE = 1.0
Config.OVERDRIVE_MAX = 3.0
Config.OVERDRIVE_DURATION = 10

-- Spawner
Config.NORMAL_SPAWN_INTERVAL = 3.0
Config.SHOWER_SPAWN_INTERVAL = 1.0
Config.MAX_CRATER_METEORS = 28
Config.METEOR_LIFETIME = 50

-- Events & Shop
Config.SHOP_ROTATION_SECONDS = 300
Config.SHOWER_INTERVAL = 900
Config.SHOWER_DURATION = 120
Config.SHOWER_LUCK_MULT = 3.0

-- Rebirths
Config.REBIRTH_BASE_COST = 25000
Config.REBIRTH_COST_MULT = 5
Config.REBIRTH_CASH_BONUS = 0.50
Config.REBIRTH_LUCK_BONUS = 0.25

-- Rarity Tiers
Config.Rarities = {
	Common = { Order = 1, Weight = 600000, Color = Color3.fromRGB(205, 215, 225), Announce = false },
	Rare = { Order = 2, Weight = 250000, Color = Color3.fromRGB(56, 182, 255), Announce = false },
	Epic = { Order = 3, Weight = 100000, Color = Color3.fromRGB(190, 95, 255), Announce = false },
	Legendary = { Order = 4, Weight = 45000, Color = Color3.fromRGB(255, 205, 55), Announce = true },
	Mythic = { Order = 5, Weight = 4999, Color = Color3.fromRGB(255, 70, 145), Announce = true },
	Secret = { Order = 6, Weight = 1, Color = Color3.fromRGB(0, 255, 215), Announce = true },
}

-- Weather Mutations
Config.Mutations = {
	Normal = { Name = "Normal", Chance = 0.88, ShowerChance = 0.45, Multiplier = 1, Color = Color3.fromRGB(255, 255, 255) },
	Golden = { Name = "Golden", Chance = 0.08, ShowerChance = 0.28, Multiplier = 2.5, Color = Color3.fromRGB(255, 215, 0) },
	Radioactive = { Name = "Radioactive", Chance = 0.028, ShowerChance = 0.15, Multiplier = 5, Color = Color3.fromRGB(57, 255, 20) },
	Glitched = { Name = "Glitched", Chance = 0.010, ShowerChance = 0.09, Multiplier = 10, Color = Color3.fromRGB(0, 255, 225) },
	Rainbow = { Name = "Rainbow", Chance = 0.002, ShowerChance = 0.03, Multiplier = 25, Color = Color3.fromRGB(255, 100, 255) },
}

return Config
