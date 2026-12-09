--!strict
-- Server/RebirthSystem.luau
-- Rebirth progression: permanent +50% Cash & +25% Luck

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local Remotes = require(Shared:WaitForChild("Remotes"))

local DataManager = require(script.Parent:WaitForChild("DataManager"))
local BaseManager = require(script.Parent:WaitForChild("BaseManager"))

local RebirthSystem = {}

function RebirthSystem.GetCost(rebirths: number): number
	return Config.REBIRTH_BASE_COST * math.pow(Config.REBIRTH_COST_MULT, rebirths)
end

function RebirthSystem.Init()
	Remotes.GetEvent("RequestRebirth").OnServerEvent:Connect(function(player: Player)
		local data = DataManager.GetData(player)
		if not data then
			return
		end
		local cost = RebirthSystem.GetCost(data.Rebirths)
		if data.Cash < cost then
			return
		end

		data.Rebirths += 1
		data.Cash = 100
		data.PendingCash = 0
		data.Pedestals = {
			[1] = { MeteorId = "crystal_shard", Mutation = "Golden" },
		}

		BaseManager.RefreshPedestals(player)
		DataManager.SyncToClient(player, BaseManager.GetShieldInfo(player))
		Remotes.GetEvent("ServerAlert"):FireAllClients(
			string.format("✨ %s just Rebirthed (Rebirth #%d)! Permanent Cash & Luck boosted!", player.DisplayName, data.Rebirths)
		)
	end)
end

return RebirthSystem
