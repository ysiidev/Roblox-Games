--!strict
-- Server/BaseManager.luau
-- Manages Space Base assignment, 3D Pedestal Meteor visuals, Laser Shield, Energy Core, & AFK Cash

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local Meteors = require(Shared:WaitForChild("Meteors"))

local DataManager = require(script.Parent:WaitForChild("DataManager"))
local MapBuilder = require(script.Parent:WaitForChild("MapBuilder"))

local BaseManager = {}

local plots: { MapBuilder.BasePlot } = {}
local playerPlotMap: { [Player]: MapBuilder.BasePlot } = {}
local shieldState: { [Player]: { Active: boolean, EndsAt: number, CooldownUntil: number } } = {}

function BaseManager.Init(builtPlots: { MapBuilder.BasePlot })
	plots = builtPlots

	for _, plot in ipairs(plots) do
		-- Shield Console Prompt
		plot.ShieldPrompt.Triggered:Connect(function(player: Player)
			if plot.Owner == player then
				BaseManager.TryLockShield(player)
			end
		end)

		-- Energy Core ClickDetector
		plot.CoreClick.MouseClick:Connect(function(player: Player)
			if plot.Owner == player then
				BaseManager.HandleCoreClick(player)
			end
		end)

		-- Cash Collector Pad
		plot.CashPad.Touched:Connect(function(hit)
			local player = Players:GetPlayerFromCharacter(hit.Parent)
			if player and plot.Owner == player then
				local data = DataManager.GetData(player)
				if data and data.PendingCash > 0 then
					data.Cash += data.PendingCash
					data.PendingCash = 0
					plot.CashLabel.Text = "🪙 COLLECT: $0"
					DataManager.SyncToClient(player, BaseManager.GetShieldInfo(player))
				end
			end
		end)
	end

	-- 1-second AFK Income & Shield Loop
	task.spawn(function()
		while true do
			task.wait(1)
			local now = os.clock()
			for player, plot in pairs(playerPlotMap) do
				local data = DataManager.GetData(player)
				if data then
					local inc = DataManager.CalculateIncomePerSecond(player)
					data.PendingCash += inc
					plot.CashLabel.Text = string.format("🪙 COLLECT: $%d", math.floor(data.PendingCash))

					-- Update Laser Shield barrier state
					local st = shieldState[player]
					if st and st.Active and now >= st.EndsAt then
						st.Active = false
						st.CooldownUntil = now + Config.SHIELD_COOLDOWN
						plot.ShieldBarrier.Transparency = 1
						plot.ShieldBarrier.CanCollide = false
					end

					DataManager.SyncToClient(player, BaseManager.GetShieldInfo(player))
				end
			end
		end
	end)
end

function BaseManager.GetPlot(player: Player): MapBuilder.BasePlot?
	return playerPlotMap[player]
end

function BaseManager.GetAllPlots(): { MapBuilder.BasePlot }
	return plots
end

function BaseManager.IsShieldLocked(player: Player): boolean
	local st = shieldState[player]
	return st ~= nil and st.Active and os.clock() < st.EndsAt
end

function BaseManager.GetShieldInfo(player: Player)
	local st = shieldState[player]
	local now = os.clock()
	if not st then
		return { Active = false, TimeLeft = 0, Cooldown = 0 }
	end
	if st.Active and now < st.EndsAt then
		return { Active = true, TimeLeft = math.ceil(st.EndsAt - now), Cooldown = 0 }
	end
	return { Active = false, TimeLeft = 0, Cooldown = math.max(0, math.ceil(st.CooldownUntil - now)) }
end

function BaseManager.TryLockShield(player: Player)
	local plot = playerPlotMap[player]
	if not plot then
		return
	end
	local now = os.clock()
	local st = shieldState[player]
	if st and (st.Active or now < st.CooldownUntil) then
		return
	end
	shieldState[player] = {
		Active = true,
		EndsAt = now + Config.SHIELD_DURATION,
		CooldownUntil = 0,
	}
	plot.ShieldBarrier.Transparency = 0.35
	plot.ShieldBarrier.CanCollide = true
	DataManager.SyncToClient(player, BaseManager.GetShieldInfo(player))
end

function BaseManager.HandleCoreClick(player: Player)
	local data = DataManager.GetData(player)
	if not data then
		return
	end
	local gain = math.max(5, math.floor(DataManager.CalculateIncomePerSecond(player) * 0.35) + 5)
	data.Cash += gain
	DataManager.BoostOverdrive(player)

	-- Shave shield cooldown
	local st = shieldState[player]
	if st and not st.Active and st.CooldownUntil > os.clock() then
		st.CooldownUntil = math.max(os.clock(), st.CooldownUntil - Config.CORE_SHIELD_REDUCE)
	end

	DataManager.SyncToClient(player, BaseManager.GetShieldInfo(player))
end

function BaseManager.RefreshPedestals(player: Player)
	local plot = playerPlotMap[player]
	local data = DataManager.GetData(player)
	if not plot or not data then
		return
	end

	for slot, pedInfo in ipairs(plot.Pedestals) do
		if pedInfo.Orb then
			pedInfo.Orb:Destroy()
			pedInfo.Orb = nil
		end

		local entry = data.Pedestals[slot]
		if entry then
			local def = Meteors.GetById(entry.MeteorId)
			if def then
				local mutDef = Config.Mutations[entry.Mutation] or Config.Mutations.Normal
				local orb = Instance.new("Part")
				orb.Name = "MeteorOrb_" .. slot
				orb.Shape = Enum.PartType.Ball
				orb.Size = Vector3.new(def.Size, def.Size, def.Size)
				orb.Position = pedInfo.Part.Position + Vector3.new(0, 2 + def.Size * 0.5, 0)
				orb.Anchored = true
				orb.CanCollide = false
				orb.Material = Enum.Material.Neon
				orb.Color = if entry.Mutation ~= "Normal" then mutDef.Color else def.Color
				orb.Parent = plot.Folder

				local bb = Instance.new("BillboardGui")
				bb.Size = UDim2.new(0, 180, 0, 50)
				bb.StudsOffset = Vector3.new(0, def.Size * 0.7 + 1.5, 0)
				bb.AlwaysOnTop = true
				bb.Parent = orb

				local lbl = Instance.new("TextLabel")
				lbl.Size = UDim2.new(1, 0, 1, 0)
				lbl.BackgroundTransparency = 1
				lbl.Font = Enum.Font.FredokaOne
				lbl.TextScaled = true
				lbl.TextStrokeTransparency = 0.2
				lbl.TextColor3 = Config.Rarities[def.Rarity].Color
				local inc = DataManager.GetMeteorIncome(entry.MeteorId, entry.Mutation)
				local mutTag = if entry.Mutation ~= "Normal" then ("[" .. entry.Mutation .. "] ") else ""
				lbl.Text = string.format("%s%s\n+$%d/s", mutTag, def.Name, inc)
				lbl.Parent = bb

				pedInfo.Orb = orb
				pedInfo.Prompt.ObjectText = mutTag .. def.Name
				pedInfo.Prompt.Enabled = true
			end
		else
			pedInfo.Prompt.Enabled = false
		end
	end
end

function BaseManager.AssignPlot(player: Player): MapBuilder.BasePlot?
	for _, plot in ipairs(plots) do
		if plot.Owner == nil then
			plot.Owner = player
			playerPlotMap[player] = plot
			plot.SignLabel.Text = player.DisplayName .. "'s SPACE BASE"
			shieldState[player] = { Active = false, EndsAt = 0, CooldownUntil = 0 }
			BaseManager.RefreshPedestals(player)
			return plot
		end
	end
	return nil
end

function BaseManager.ReleasePlot(player: Player)
	local plot = playerPlotMap[player]
	if plot then
		plot.Owner = nil
		plot.SignLabel.Text = "EMPTY SPACE BASE #" .. plot.Index
		plot.CashLabel.Text = "🪙 COLLECT: $0"
		plot.ShieldBarrier.Transparency = 1
		plot.ShieldBarrier.CanCollide = false
		for _, ped in ipairs(plot.Pedestals) do
			if ped.Orb then
				ped.Orb:Destroy()
				ped.Orb = nil
			end
			ped.Prompt.Enabled = false
		end
		playerPlotMap[player] = nil
		shieldState[player] = nil
	end
end

return BaseManager
