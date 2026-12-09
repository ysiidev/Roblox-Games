--!strict
-- Server/DataManager.luau
-- Player data persistence, leaderstats, Overdrive, and client state syncing

local DataStoreService = game:GetService("DataStoreService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local Meteors = require(Shared:WaitForChild("Meteors"))
local Remotes = require(Shared:WaitForChild("Remotes"))

export type PedestalMeteor = {
	MeteorId: string,
	Mutation: string,
}

export type PlayerData = {
	Cash: number,
	PendingCash: number,
	Rebirths: number,
	BaseSlots: number,
	SpeedBonus: number,
	BatKnockback: number,
	Pedestals: { [number]: PedestalMeteor? },
	Index: { [string]: boolean },
}

local DataManager = {}
local dataMap: { [Player]: PlayerData } = {}
local overdriveMap: { [Player]: { Mult: number, ExpiresAt: number } } = {}

local store: DataStore? = nil
pcall(function()
	store = DataStoreService:GetDataStore("StealAMeteor_Data_v1")
end)

local function createDefaultData(): PlayerData
	return {
		Cash = 50,
		PendingCash = 0,
		Rebirths = 0,
		BaseSlots = Config.STARTER_PEDESTALS,
		SpeedBonus = 0,
		BatKnockback = 65,
		Pedestals = {
			[1] = { MeteorId = "moon_pebble", Mutation = "Normal" },
		},
		Index = {
			moon_pebble = true,
		},
	}
end

function DataManager.GetData(player: Player): PlayerData?
	return dataMap[player]
end

function DataManager.GetOverdrive(player: Player): number
	local od = overdriveMap[player]
	if od and os.clock() < od.ExpiresAt then
		return od.Mult
	end
	return 1.0
end

function DataManager.BoostOverdrive(player: Player): number
	local current = DataManager.GetOverdrive(player)
	local nextMult = math.min(Config.OVERDRIVE_MAX, math.floor((current + 0.15) * 100 + 0.5) / 100)
	overdriveMap[player] = {
		Mult = nextMult,
		ExpiresAt = os.clock() + Config.OVERDRIVE_DURATION,
	}
	return nextMult
end

function DataManager.GetLuckMultiplier(player: Player, extra: number?): number
	local data = dataMap[player]
	if not data then
		return 1.0
	end
	return (1 + data.Rebirths * Config.REBIRTH_LUCK_BONUS) * (extra or 1.0)
end

function DataManager.GetMeteorIncome(meteorId: string, mutation: string): number
	local def = Meteors.GetById(meteorId)
	if not def then
		return 0
	end
	local mutDef = Config.Mutations[mutation] or Config.Mutations.Normal
	return math.floor(def.BaseIncome * mutDef.Multiplier)
end

function DataManager.CalculateIncomePerSecond(player: Player): number
	local data = dataMap[player]
	if not data then
		return 0
	end
	local total = 0
	for slot = 1, data.BaseSlots do
		local entry = data.Pedestals[slot]
		if entry then
			total += DataManager.GetMeteorIncome(entry.MeteorId, entry.Mutation)
		end
	end
	local rebirthMult = 1 + (data.Rebirths * Config.REBIRTH_CASH_BONUS)
	local odMult = DataManager.GetOverdrive(player)
	return math.floor(total * rebirthMult * odMult)
end

function DataManager.UpdateLeaderstats(player: Player)
	local data = dataMap[player]
	if not data then
		return
	end
	local ls = player:FindFirstChild("leaderstats")
	if not ls then
		ls = Instance.new("Folder")
		ls.Name = "leaderstats"
		ls.Parent = player

		local cashVal = Instance.new("IntValue")
		cashVal.Name = "Cash"
		cashVal.Parent = ls

		local rebVal = Instance.new("IntValue")
		rebVal.Name = "Rebirths"
		rebVal.Parent = ls
	end
	(ls:FindFirstChild("Cash") :: IntValue).Value = math.floor(data.Cash);
	(ls:FindFirstChild("Rebirths") :: IntValue).Value = data.Rebirths
end

function DataManager.SyncToClient(player: Player, shieldInfo: any?)
	local data = dataMap[player]
	if not data then
		return
	end
	DataManager.UpdateLeaderstats(player)
	Remotes.GetEvent("StateSync"):FireClient(player, {
		Cash = math.floor(data.Cash),
		PendingCash = math.floor(data.PendingCash),
		IncomePerSec = DataManager.CalculateIncomePerSecond(player),
		Luck = DataManager.GetLuckMultiplier(player),
		Rebirths = data.Rebirths,
		Overdrive = DataManager.GetOverdrive(player),
		BaseSlots = data.BaseSlots,
		Shield = shieldInfo,
	})
end

function DataManager.LoadPlayer(player: Player): PlayerData
	local loaded: PlayerData? = nil
	if store then
		local ok, res = pcall(function()
			return (store :: DataStore):GetAsync("Player_" .. player.UserId)
		end)
		if ok and type(res) == "table" then
			loaded = res :: PlayerData
		end
	end
	local data = loaded or createDefaultData()
	dataMap[player] = data
	DataManager.SyncToClient(player)
	return data
end

function DataManager.SavePlayer(player: Player)
	local data = dataMap[player]
	if not data or not store then
		return
	end
	pcall(function()
		(store :: DataStore):SetAsync("Player_" .. player.UserId, data)
	end)
end

function DataManager.RemovePlayer(player: Player)
	DataManager.SavePlayer(player)
	dataMap[player] = nil
	overdriveMap[player] = nil
end

return DataManager
