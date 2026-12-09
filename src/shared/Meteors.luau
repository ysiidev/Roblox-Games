--!strict
-- Shared/Meteors.luau
-- Complete roster of 18 unique Meteors across Common -> Secret (1 in 1,000,000)

export type MeteorDef = {
	Id: string,
	Name: string,
	Rarity: "Common" | "Rare" | "Epic" | "Legendary" | "Mythic" | "Secret",
	BaseIncome: number,
	BuyCost: number,
	Color: Color3,
	Size: number,
}

local Meteors: { MeteorDef } = {
	-- COMMON
	{ Id = "moon_pebble",    Name = "Moon Pebble",    Rarity = "Common",    BaseIncome = 5,       BuyCost = 0,       Color = Color3.fromRGB(190, 195, 205), Size = 2.6 },
	{ Id = "space_rock",     Name = "Space Rock",     Rarity = "Common",    BaseIncome = 8,       BuyCost = 25,      Color = Color3.fromRGB(160, 155, 175), Size = 2.8 },
	{ Id = "iron_chunk",     Name = "Iron Chunk",     Rarity = "Common",    BaseIncome = 12,      BuyCost = 60,      Color = Color3.fromRGB(130, 140, 155), Size = 3.0 },
	{ Id = "dusty_comet",    Name = "Dusty Comet",    Rarity = "Common",    BaseIncome = 15,      BuyCost = 100,     Color = Color3.fromRGB(175, 200, 220), Size = 3.0 },

	-- RARE
	{ Id = "crystal_shard",  Name = "Crystal Shard",  Rarity = "Rare",      BaseIncome = 40,      BuyCost = 300,     Color = Color3.fromRGB(70, 195, 255),  Size = 3.2 },
	{ Id = "cobalt_core",    Name = "Cobalt Core",    Rarity = "Rare",      BaseIncome = 60,      BuyCost = 550,     Color = Color3.fromRGB(40, 120, 255),  Size = 3.4 },
	{ Id = "ice_comet",      Name = "Ice Comet",      Rarity = "Rare",      BaseIncome = 85,      BuyCost = 800,     Color = Color3.fromRGB(145, 240, 255), Size = 3.4 },

	-- EPIC
	{ Id = "plasma_meteor",  Name = "Plasma Meteor",  Rarity = "Epic",      BaseIncome = 250,     BuyCost = 2500,    Color = Color3.fromRGB(195, 85, 255),  Size = 3.8 },
	{ Id = "solar_flare",    Name = "Solar Flare",    Rarity = "Epic",      BaseIncome = 380,     BuyCost = 4200,    Color = Color3.fromRGB(255, 130, 40),  Size = 4.0 },
	{ Id = "neon_asteroid",  Name = "Neon Asteroid",  Rarity = "Epic",      BaseIncome = 500,     BuyCost = 6000,    Color = Color3.fromRGB(255, 65, 200),  Size = 4.0 },

	-- LEGENDARY
	{ Id = "supernova_core", Name = "Supernova Core", Rarity = "Legendary", BaseIncome = 1500,    BuyCost = 25000,   Color = Color3.fromRGB(255, 210, 50),  Size = 4.4 },
	{ Id = "antimatter_orb", Name = "Antimatter Orb", Rarity = "Legendary", BaseIncome = 2400,    BuyCost = 42000,   Color = Color3.fromRGB(115, 255, 225), Size = 4.5 },
	{ Id = "star_heart",     Name = "Star Heart",     Rarity = "Legendary", BaseIncome = 3500,    BuyCost = 60000,   Color = Color3.fromRGB(255, 175, 70),  Size = 4.6 },

	-- MYTHIC
	{ Id = "black_hole",     Name = "Black Hole",     Rarity = "Mythic",    BaseIncome = 15000,   BuyCost = 250000,  Color = Color3.fromRGB(25, 15, 45),    Size = 5.0 },
	{ Id = "neutron_star",   Name = "Neutron Star",   Rarity = "Mythic",    BaseIncome = 25000,   BuyCost = 450000,  Color = Color3.fromRGB(130, 225, 255), Size = 5.2 },
	{ Id = "galaxy_egg",     Name = "Galaxy Egg",     Rarity = "Mythic",    BaseIncome = 40000,   BuyCost = 750000,  Color = Color3.fromRGB(255, 65, 155),  Size = 5.2 },

	-- SECRET (1 in 1,000,000)
	{ Id = "the_big_bang",   Name = "The Big Bang",   Rarity = "Secret",    BaseIncome = 500000,  BuyCost = 5000000, Color = Color3.fromRGB(255, 255, 255), Size = 5.8 },
	{ Id = "cosmic_eye",     Name = "Cosmic Eye",     Rarity = "Secret",    BaseIncome = 1000000, BuyCost = 9000000, Color = Color3.fromRGB(0, 255, 215),   Size = 6.0 },
}

local ById: { [string]: MeteorDef } = {}
for _, m in ipairs(Meteors) do
	ById[m.Id] = m
end

local Module = {}
Module.List = Meteors
Module.ById = ById

function Module.GetById(id: string): MeteorDef?
	return ById[id]
end

function Module.GetByRarity(rarity: string): { MeteorDef }
	local out = {}
	for _, m in ipairs(Meteors) do
		if m.Rarity == rarity then
			table.insert(out, m)
		end
	end
	return out
end

return Module
