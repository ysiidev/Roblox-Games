--!strict
-- Client/Main.client.luau
-- Entry point for Steal a Meteor client

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Remotes = require(Shared:WaitForChild("Remotes"))

local UIController = require(script.Parent:WaitForChild("UIController"))

UIController.Init()

Remotes.GetEvent("StateSync").OnClientEvent:Connect(function(st)
	UIController.UpdateState(st)
end)

Remotes.GetEvent("EventUpdate").OnClientEvent:Connect(function(ev)
	UIController.UpdateEvent(ev)
end)

Remotes.GetEvent("ServerAlert").OnClientEvent:Connect(function(msg)
	UIController.ShowAlert(msg)
end)

local initial = Remotes.GetFunction("GetInitialState"):InvokeServer()
if initial then
	UIController.UpdateState(initial)
	if initial.Event then
		UIController.UpdateEvent(initial.Event)
	end
end

print("[Steal a Meteor] Client initialized successfully!")
