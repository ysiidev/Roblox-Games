--!strict
-- Shared/Config.luau
-- Central configuration for Steal a Meteor

local Config = {}

Config.GAME_NAME = "Steal a Meteor"
Config.VERSION = "1.0.0"

-- Map Geometry
Config.CRATER_RADIUS = 72
Config.BASE_RING_RADIUS = 148
Config.NUM_BASES = 8
Config.STARTER_PEDESTALS = 6
Config.MAX_PEDESTALS = 12

-- Shield & Core Clicker
Config.SHIELD_DURATION = 60         -- seconds locked
Config.SHIELD_COOLDOWN = 30         -- seconds unlocked before next lock
Config.CORE_SHIELD_REDUCE = 1.0     -- seconds shaved off shield cooldown per click
Config.OVERDRIVE_MAX = 3.0
Config.OVERDRIVE_DURATION = 10

-- Crater Spawner
Config.NORMAL_SPAWN_INTERVAL = 4.5
Config.SHOWER_SPAWN_INTERVAL = 1.5
Config.MAX_CRATER_METEORS = 14
Config.METEOR_LIFETIME = 45

-- Events & Shop
Config.SHOP_ROTATION_SECONDS = 300  -- 5 minutes
Config.SHOWER_INTERVAL = 900        -- 15 minutes
Config.SHOWER_DURATION = 120        -- 2 minutes
Config.SHOWER_LUCK_MULT = 3.0

-- Rebirths
Config.REBIRTH_BASE_COST = 25000
Config.REBIRTH_COST_MULT = 5
Config.REBIRTH_CASH_BONUS = 0.50    -- +50% permanent cash per rebirth
Config.REBIRTH_LUCK_BONUS = 0.25    -- +25% permanent luck per rebirth

-- Rarity Tiers
Config.Rarities = {
	Common = {
		Order = 1,
		Weight = 600000,
		Color = Color3.fromRGB(205, 215, 225),
		Announce = false,
	},
	Rare = {
		Order = 2,
		Weight = 250000,
		Color = Color3.fromRGB(56, 182, 255),
		Announce = false,
	},
	Epic = {
		Order = 3,
		Weight = 100000,
		Color = Color3.fromRGB(190, 95, 255),
		Announce = false,
	},
	Legendary = {
		Order = 4,
		Weight = 45000,
		Color = Color3.fromRGB(255, 205, 55),
		Announce = true,
	},
	Mythic = {
		Order = 5,
		Weight = 4999,
		Color = Color3.fromRGB(255, 70, 145),
		Announce = true,
	},
	Secret = {
		Order = 6,
		Weight = 1, -- 1 in 1,000,000!
		Color = Color3.fromRGB(0, 255, 215),
		Announce = true,
	},
}

-- Weather Mutations
Config.Mutations = {
	Normal = {
		Name = "Normal",
		Chance = 0.88,
		ShowerChance = 0.45,
		Multiplier = 1,
		Color = Color3.fromRGB(255, 255, 255),
	},
	Golden = {
		Name = "Golden",
		Chance = 0.08,
		ShowerChance = 0.28,
		Multiplier = 2.5,
		Color = Color3.fromRGB(255, 215, 0),
	},
	Radioactive = {
		Name = "Radioactive",
		Chance = 0.028,
		ShowerChance = 0.15,
		Multiplier = 5,
		Color = Color3.fromRGB(57, 255, 20),
	},
	Glitched = {
		Name = "Glitched",
		Chance = 0.010,
		ShowerChance = 0.09,
		Multiplier = 10,
		Color = Color3.fromRGB(0, 255, 225),
	},
	Rainbow = {
		Name = "Rainbow",
		Chance = 0.002,
		ShowerChance = 0.03,
		Multiplier = 25,
		Color = Color3.fromRGB(255, 100, 255),
	},
}

return Config
