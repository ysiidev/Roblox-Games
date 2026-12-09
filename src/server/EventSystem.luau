--!strict
-- Server/EventSystem.luau
-- 5-Minute Rotating Cosmic Shop + 15-Minute Meteor Shower Events

local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local Meteors = require(Shared:WaitForChild("Meteors"))
local Remotes = require(Shared:WaitForChild("Remotes"))

local DataManager = require(script.Parent:WaitForChild("DataManager"))
local BaseManager = require(script.Parent:WaitForChild("BaseManager"))
local MeteorSpawner = require(script.Parent:WaitForChild("MeteorSpawner"))

local EventSystem = {}

EventSystem.ShopItems = {
	{ Id = "speed_coil", Name = "⚡ Speed Coil (+8 WalkSpeed)", Cost = 1500 },
	{ Id = "plasma_bat", Name = "🏏 Plasma Bat (2x Knockback)", Cost = 4500 },
	{ Id = "epic_crate", Name = "📦 Cosmic Crate (Instant Epic+ Meteor)", Cost = 12000 },
}

function EventSystem.Broadcast()
	Remotes.GetEvent("EventUpdate"):FireAllClients({
		IsShowerActive = MeteorSpawner.IsShowerActive,
		Shop = EventSystem.ShopItems,
	})
end

function EventSystem.TriggerMeteorShower(duration: number?)
	if MeteorSpawner.IsShowerActive then
		return
	end
	local dur = duration or Config.SHOWER_DURATION
	MeteorSpawner.IsShowerActive = true
	Lighting.Ambient = Color3.fromRGB(115, 45, 130)

	Remotes.GetEvent("ServerAlert"):FireAllClients("☄️⚡ METEOR SHOWER ACTIVE! 3x Spawn Rate & Boosted Golden/Glitched/Rainbow Mutations!")
	EventSystem.Broadcast()

	task.delay(dur, function()
		MeteorSpawner.IsShowerActive = false
		Lighting.Ambient = Color3.fromRGB(55, 55, 95)
		EventSystem.Broadcast()
	end)
end

function EventSystem.Init()
	Remotes.GetEvent("BuyShopItem").OnServerEvent:Connect(function(player: Player, itemId: string)
		local data = DataManager.GetData(player)
		if not data then
			return
		end
		for _, item in ipairs(EventSystem.ShopItems) do
			if item.Id == itemId and data.Cash >= item.Cost then
				data.Cash -= item.Cost
				if itemId == "speed_coil" then
					data.SpeedBonus += 8
					local hum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
					if hum then
						hum.WalkSpeed = 16 + data.SpeedBonus
					end
				elseif itemId == "plasma_bat" then
					data.BatKnockback = 120
				elseif itemId == "epic_crate" then
					local pool = Meteors.GetByRarity("Epic")
					local chosen = pool[math.random(1, #pool)]
					for slot = 1, data.BaseSlots do
						if not data.Pedestals[slot] then
							data.Pedestals[slot] = { MeteorId = chosen.Id, Mutation = "Golden" }
							break
						end
					end
					BaseManager.RefreshPedestals(player)
				end
				DataManager.SyncToClient(player, BaseManager.GetShieldInfo(player))
				break
			end
		end
	end)

	-- Scheduled Meteor Shower Loop
	task.spawn(function()
		while true do
			task.wait(Config.SHOWER_INTERVAL)
			EventSystem.TriggerMeteorShower(Config.SHOWER_DURATION)
		end
	end)
end

return EventSystem
