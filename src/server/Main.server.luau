--!strict
-- Server/Main.server.luau
-- Entry point for Steal a Meteor

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Remotes = require(Shared:WaitForChild("Remotes"))

local DataManager = require(script.Parent:WaitForChild("DataManager"))
local MapBuilder = require(script.Parent:WaitForChild("MapBuilder"))
local BaseManager = require(script.Parent:WaitForChild("BaseManager"))
local StealSystem = require(script.Parent:WaitForChild("StealSystem"))
local MeteorSpawner = require(script.Parent:WaitForChild("MeteorSpawner"))
local EventSystem = require(script.Parent:WaitForChild("EventSystem"))
local RebirthSystem = require(script.Parent:WaitForChild("RebirthSystem"))

-- 1. Init Remotes
Remotes.Init()

-- 2. Build 3D Space Arena & Bases
local plots = MapBuilder.Build()

-- 3. Init Systems
BaseManager.Init(plots)
StealSystem.Init()
EventSystem.Init()
RebirthSystem.Init()
MeteorSpawner.Start()

-- 4. Player Lifecycle
Players.PlayerAdded:Connect(function(player: Player)
	DataManager.LoadPlayer(player)
	local plot = BaseManager.AssignPlot(player)

	player.CharacterAdded:Connect(function(char: Model)
		task.wait(0.2)
		StealSystem.GiveGravityBat(player)
		local root = char:FindFirstChild("HumanoidRootPart") :: BasePart?
		if root and plot then
			root.CFrame = plot.SpawnCFrame
		end
	end)

	EventSystem.Broadcast()
end)

Players.PlayerRemoving:Connect(function(player: Player)
	BaseManager.ReleasePlot(player)
	DataManager.RemovePlayer(player)
end)

-- 5. Client Action Remotes
Remotes.GetEvent("ClickCore").OnServerEvent:Connect(function(player: Player)
	BaseManager.HandleCoreClick(player)
end)

Remotes.GetEvent("ToggleShield").OnServerEvent:Connect(function(player: Player)
	BaseManager.TryLockShield(player)
end)

Remotes.GetEvent("TeleportHome").OnServerEvent:Connect(function(player: Player)
	if StealSystem.IsCarrying(player) then
		return -- Cannot teleport while stealing/carrying!
	end
	local plot = BaseManager.GetPlot(player)
	local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart") :: BasePart?
	if plot and root then
		root.CFrame = plot.SpawnCFrame
	end
end)

Remotes.GetFunction("GetInitialState").OnServerInvoke = function(player: Player)
	local data = DataManager.GetData(player) or DataManager.LoadPlayer(player)
	return {
		Cash = math.floor(data.Cash),
		PendingCash = math.floor(data.PendingCash),
		IncomePerSec = DataManager.CalculateIncomePerSecond(player),
		Luck = DataManager.GetLuckMultiplier(player),
		Rebirths = data.Rebirths,
		Overdrive = DataManager.GetOverdrive(player),
		BaseSlots = data.BaseSlots,
		Shield = BaseManager.GetShieldInfo(player),
		Event = {
			IsShowerActive = MeteorSpawner.IsShowerActive,
			Shop = EventSystem.ShopItems,
		},
	}
end

print("[Steal a Meteor] 3D Server initialized successfully!")
