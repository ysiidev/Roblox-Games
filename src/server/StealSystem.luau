--!strict
-- Server/StealSystem.luau
-- Carrying meteors, stealing from unlocked rival bases, Gravity Bat knockback, & anti-leave protection

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local Meteors = require(Shared:WaitForChild("Meteors"))
local Remotes = require(Shared:WaitForChild("Remotes"))

local DataManager = require(script.Parent:WaitForChild("DataManager"))
local BaseManager = require(script.Parent:WaitForChild("BaseManager"))

local StealSystem = {}

export type CarryState = {
	MeteorId: string,
	Mutation: string,
	StolenFrom: Player?,
	StolenSlot: number?,
	Visual: BasePart?,
}

local carryingMap: { [Player]: CarryState } = {}

function StealSystem.IsCarrying(player: Player): boolean
	return carryingMap[player] ~= nil
end

local function clearCarryVisual(player: Player)
	local st = carryingMap[player]
	if st and st.Visual then
		st.Visual:Destroy()
	end
	local char = player.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	local data = DataManager.GetData(player)
	if hum then
		hum.WalkSpeed = 16 + (if data then data.SpeedBonus else 0)
	end
end

function StealSystem.StartCarry(player: Player, meteorId: string, mutation: string, stolenFrom: Player?, stolenSlot: number?)
	if carryingMap[player] then
		return
	end
	local def = Meteors.GetById(meteorId)
	local char = player.Character
	local head = char and char:FindFirstChild("Head") :: BasePart?
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if not def or not head or not hum then
		return
	end

	-- Slight slow while carrying a meteor
	local data = DataManager.GetData(player)
	hum.WalkSpeed = math.max(12, (16 + (if data then data.SpeedBonus else 0)) - 3)

	-- Attach 3D glowing meteor above player's head
	local mutDef = Config.Mutations[mutation] or Config.Mutations.Normal
	local orb = Instance.new("Part")
	orb.Name = "CarriedMeteor"
	orb.Shape = Enum.PartType.Ball
	orb.Size = Vector3.new(2.6, 2.6, 2.6)
	orb.Material = Enum.Material.Neon
	orb.Color = if mutation ~= "Normal" then mutDef.Color else def.Color
	orb.CanCollide = false
	orb.Massless = true
	orb.CFrame = head.CFrame * CFrame.new(0, 3.2, 0)
	orb.Parent = char

	local weld = Instance.new("WeldConstraint")
	weld.Part0 = head
	weld.Part1 = orb
	weld.Parent = orb

	-- Red steal beacon if stolen from another player!
	if stolenFrom then
		local beamPart = Instance.new("Part")
		beamPart.Name = "StealBeacon"
		beamPart.Size = Vector3.new(0.8, 35, 0.8)
		beamPart.Material = Enum.Material.Neon
		beamPart.Color = Color3.fromRGB(255, 40, 80)
		beamPart.Transparency = 0.35
		beamPart.CanCollide = false
		beamPart.Massless = true
		beamPart.CFrame = orb.CFrame * CFrame.new(0, 18, 0)
		beamPart.Parent = orb

		local bw = Instance.new("WeldConstraint")
		bw.Part0 = orb
		bw.Part1 = beamPart
		bw.Parent = beamPart
	end

	carryingMap[player] = {
		MeteorId = meteorId,
		Mutation = mutation,
		StolenFrom = stolenFrom,
		StolenSlot = stolenSlot,
		Visual = orb,
	}
end

function StealSystem.ReturnStolenMeteor(player: Player)
	local st = carryingMap[player]
	if not st then
		return
	end
	clearCarryVisual(player)
	carryingMap[player] = nil

	if st.StolenFrom and st.StolenSlot then
		local ownerData = DataManager.GetData(st.StolenFrom)
		if ownerData then
			ownerData.Pedestals[st.StolenSlot] = {
				MeteorId = st.MeteorId,
				Mutation = st.Mutation,
			}
			BaseManager.RefreshPedestals(st.StolenFrom)
			Remotes.GetEvent("ServerAlert"):FireClient(st.StolenFrom, "✅ Your stolen Meteor was safely returned!")
		end
	end
end

function StealSystem.DepositAtHome(player: Player)
	local st = carryingMap[player]
	local data = DataManager.GetData(player)
	if not st or not data then
		return
	end

	-- Find first empty pedestal slot, or replace lowest income meteor
	local targetSlot = 1
	local foundEmpty = false
	for slot = 1, data.BaseSlots do
		if not data.Pedestals[slot] then
			targetSlot = slot
			foundEmpty = true
			break
		end
	end
	if not foundEmpty then
		local lowestInc = math.huge
		for slot = 1, data.BaseSlots do
			local entry = data.Pedestals[slot]
			if entry then
				local inc = DataManager.GetMeteorIncome(entry.MeteorId, entry.Mutation)
				if inc < lowestInc then
					lowestInc = inc
					targetSlot = slot
				end
			end
		end
	end

	data.Pedestals[targetSlot] = {
		MeteorId = st.MeteorId,
		Mutation = st.Mutation,
	}
	data.Index[st.MeteorId] = true

	clearCarryVisual(player)
	carryingMap[player] = nil

	BaseManager.RefreshPedestals(player)
	DataManager.SyncToClient(player, BaseManager.GetShieldInfo(player))
end

function StealSystem.GiveGravityBat(player: Player)
	local backpack = player:FindFirstChildOfClass("Backpack")
	if not backpack or backpack:FindFirstChild("GravityBat") then
		return
	end

	local tool = Instance.new("Tool")
	tool.Name = "GravityBat"
	tool.ToolTip = "Swing to knock back thieves & recover stolen meteors!"
	tool.RequiresHandle = true

	local handle = Instance.new("Part")
	handle.Name = "Handle"
	handle.Size = Vector3.new(0.8, 4.5, 0.8)
	handle.Color = Color3.fromRGB(190, 95, 255)
	handle.Material = Enum.Material.Neon
	handle.Parent = tool

	local lastSwing = 0
	tool.Activated:Connect(function()
		local now = os.clock()
		if now - lastSwing < 0.7 then
			return
		end
		lastSwing = now

		local char = player.Character
		local root = char and char:FindFirstChild("HumanoidRootPart") :: BasePart?
		if not root then
			return
		end
		local data = DataManager.GetData(player)
		local kb = if data then data.BatKnockback else 65

		for _, other in ipairs(Players:GetPlayers()) do
			if other ~= player and other.Character then
				local oRoot = other.Character:FindFirstChild("HumanoidRootPart") :: BasePart?
				local oHum = other.Character:FindFirstChildOfClass("Humanoid")
				if oRoot and oHum and (oRoot.Position - root.Position).Magnitude <= 12 then
					local pushDir = (oRoot.Position - root.Position).Unit
					oRoot.AssemblyLinearVelocity = pushDir * kb + Vector3.new(0, 32, 0)
					oHum.Sit = true
					task.delay(1.2, function()
						if oHum and oHum.Parent then
							oHum.Sit = false
						end
					end)
					-- If they were carrying a stolen meteor, return it!
					if StealSystem.IsCarrying(other) then
						StealSystem.ReturnStolenMeteor(other)
					end
				end
			end
		end
	end)

	tool.Parent = backpack
end

function StealSystem.Init()
	-- Hook Steal Prompts on all Base Pedestals
	for _, plot in ipairs(BaseManager.GetAllPlots()) do
		for slot, pedInfo in ipairs(plot.Pedestals) do
			pedInfo.Prompt.Triggered:Connect(function(thief: Player)
				local owner = plot.Owner
				if not owner or owner == thief then
					return
				end
				if BaseManager.IsShieldLocked(owner) then
					return
				end
				if StealSystem.IsCarrying(thief) then
					return
				end
				local ownerData = DataManager.GetData(owner)
				if not ownerData then
					return
				end
				local entry = ownerData.Pedestals[slot]
				if not entry then
					return
				end

				-- Remove from owner pedestal & start steal!
				ownerData.Pedestals[slot] = nil
				BaseManager.RefreshPedestals(owner)
				StealSystem.StartCarry(thief, entry.MeteorId, entry.Mutation, owner, slot)

				local def = Meteors.GetById(entry.MeteorId)
				local mName = if def then def.Name else "Meteor"
				Remotes.GetEvent("ServerAlert"):FireClient(
					owner,
					string.format("🚨 %s IS STEALING YOUR %s! BONK THEM WITH YOUR BAT!", thief.DisplayName, mName)
				)
			end)
		end

		-- Deposit carried meteor when touching own base CashPad or Floor
		plot.CashPad.Touched:Connect(function(hit)
			local player = Players:GetPlayerFromCharacter(hit.Parent)
			if player and plot.Owner == player and StealSystem.IsCarrying(player) then
				StealSystem.DepositAtHome(player)
			end
		end)
	end

	-- Anti-leave protection: if thief disconnects, return stolen meteor
	Players.PlayerRemoving:Connect(function(player: Player)
		if StealSystem.IsCarrying(player) then
			StealSystem.ReturnStolenMeteor(player)
		end
	end)
end

return StealSystem
