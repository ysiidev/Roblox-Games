--!strict
-- Shared/Remotes.luau
-- Centralized RemoteEvent and RemoteFunction registry

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Remotes = {}

local REMOTE_EVENTS = {
	"StateSync",          -- Server -> Client: Cash, Income, Luck, Rebirths, Shield, Overdrive
	"ServerAlert",        -- Server -> Client: Steal alarm, Mythic/Secret drop, Meteor Shower
	"EventUpdate",        -- Server -> Client: Cosmic Shop & Meteor Shower state
	"ClickCore",          -- Client -> Server: Click base Energy Core
	"ToggleShield",       -- Client -> Server: Lock base Laser Shield
	"TeleportHome",       -- Client -> Server: Teleport back to own base (blocked while stealing)
	"BuyShopItem",        -- Client -> Server: Purchase item from Cosmic Shop
	"RequestRebirth",     -- Client -> Server: Trigger Rebirth
}

local REMOTE_FUNCTIONS = {
	"GetInitialState",
}

function Remotes.Init(): Folder
	local folder = ReplicatedStorage:FindFirstChild("Remotes") :: Folder?
	if RunService:IsServer() then
		if not folder then
			folder = Instance.new("Folder")
			folder.Name = "Remotes"
			folder.Parent = ReplicatedStorage
		end
		for _, name in ipairs(REMOTE_EVENTS) do
			if not (folder :: Folder):FindFirstChild(name) then
				local ev = Instance.new("RemoteEvent")
				ev.Name = name
				ev.Parent = folder
			end
		end
		for _, name in ipairs(REMOTE_FUNCTIONS) do
			if not (folder :: Folder):FindFirstChild(name) then
				local fn = Instance.new("RemoteFunction")
				fn.Name = name
				fn.Parent = folder
			end
		end
	else
		folder = ReplicatedStorage:WaitForChild("Remotes") :: Folder
	end
	return folder :: Folder
end

function Remotes.GetEvent(name: string): RemoteEvent
	return Remotes.Init():WaitForChild(name) :: RemoteEvent
end

function Remotes.GetFunction(name: string): RemoteFunction
	return Remotes.Init():WaitForChild(name) :: RemoteFunction
end

return Remotes
