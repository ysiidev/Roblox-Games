--!strict
-- Client/UIController.luau
-- Vibrant HUD for Steal a Meteor: Top Stats, Shield Status, Alert Banner, Action Bar & Cosmic Shop

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Remotes = require(Shared:WaitForChild("Remotes"))

local UIController = {}

local localPlayer = Players.LocalPlayer
local statsLabel: TextLabel
local shieldLabel: TextLabel
local alertLabel: TextLabel
local shopModal: Frame
local shopList: ScrollingFrame

local latestEvent: any = nil

local function makeCorner(parent: Instance, r: number)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, r)
	c.Parent = parent
end

local function makeBtn(text: string, color: Color3, size: UDim2, parent: Instance): TextButton
	local b = Instance.new("TextButton")
	b.Text = text
	b.BackgroundColor3 = color
	b.TextColor3 = Color3.new(1, 1, 1)
	b.Font = Enum.Font.FredokaOne
	b.TextScaled = true
	b.Size = size
	b.Parent = parent
	makeCorner(b, 10)
	return b
end

local function openShop()
	for _, c in ipairs(shopList:GetChildren()) do
		if not c:IsA("UIListLayout") then
			c:Destroy()
		end
	end
	shopModal.Visible = true

	local buyEv = Remotes.GetEvent("BuyShopItem")
	for _, item in ipairs((latestEvent and latestEvent.Shop) or {}) do
		local btn = makeBtn(
			string.format("%s — $%d", item.Name, item.Cost),
			Color3.fromRGB(56, 165, 255),
			UDim2.new(1, -12, 0, 48),
			shopList
		)
		btn.MouseButton1Click:Connect(function()
			buyEv:FireServer(item.Id)
		end)
	end
end

function UIController.Init()
	local gui = Instance.new("ScreenGui")
	gui.Name = "StealAMeteorHUD"
	gui.ResetOnSpawn = false
	gui.Parent = localPlayer:WaitForChild("PlayerGui")

	-- Top Stats Bar
	local topBar = Instance.new("Frame")
	topBar.Size = UDim2.new(0, 620, 0, 48)
	topBar.Position = UDim2.new(0.5, -310, 0, 12)
	topBar.BackgroundColor3 = Color3.fromRGB(16, 18, 38)
	topBar.BackgroundTransparency = 0.12
	topBar.Parent = gui
	makeCorner(topBar, 14)

	statsLabel = Instance.new("TextLabel")
	statsLabel.Size = UDim2.new(1, -16, 1, 0)
	statsLabel.Position = UDim2.new(0, 8, 0, 0)
	statsLabel.BackgroundTransparency = 1
	statsLabel.Font = Enum.Font.FredokaOne
	statsLabel.TextColor3 = Color3.new(1, 1, 1)
	statsLabel.TextScaled = true
	statsLabel.Text = "☄️ Loading Steal a Meteor..."
	statsLabel.Parent = topBar

	-- Top-Right Shield Panel
	local shieldFrame = Instance.new("Frame")
	shieldFrame.Size = UDim2.new(0, 195, 0, 74)
	shieldFrame.Position = UDim2.new(1, -210, 0, 12)
	shieldFrame.BackgroundColor3 = Color3.fromRGB(16, 18, 38)
	shieldFrame.BackgroundTransparency = 0.12
	shieldFrame.Parent = gui
	makeCorner(shieldFrame, 14)

	shieldLabel = Instance.new("TextLabel")
	shieldLabel.Size = UDim2.new(1, -10, 0, 28)
	shieldLabel.Position = UDim2.new(0, 5, 0, 4)
	shieldLabel.BackgroundTransparency = 1
	shieldLabel.Font = Enum.Font.FredokaOne
	shieldLabel.TextColor3 = Color3.fromRGB(100, 230, 255)
	shieldLabel.TextScaled = true
	shieldLabel.Text = "🛡️ Shield: READY"
	shieldLabel.Parent = shieldFrame

	local shieldBtn = makeBtn("Lock Shield", Color3.fromRGB(0, 185, 255), UDim2.new(1, -16, 0, 32), shieldFrame)
	shieldBtn.Position = UDim2.new(0, 8, 0, 36)
	shieldBtn.MouseButton1Click:Connect(function()
		Remotes.GetEvent("ToggleShield"):FireServer()
	end)

	-- Center Alert Banner
	alertLabel = Instance.new("TextLabel")
	alertLabel.Size = UDim2.new(0.7, 0, 0, 40)
	alertLabel.Position = UDim2.new(0.15, 0, 0, 68)
	alertLabel.BackgroundColor3 = Color3.fromRGB(255, 55, 100)
	alertLabel.TextColor3 = Color3.new(1, 1, 1)
	alertLabel.Font = Enum.Font.FredokaOne
	alertLabel.TextScaled = true
	alertLabel.Visible = false
	alertLabel.Parent = gui
	makeCorner(alertLabel, 12)

	-- Bottom Action Bar
	local bottomBar = Instance.new("Frame")
	bottomBar.Size = UDim2.new(0, 520, 0, 56)
	bottomBar.Position = UDim2.new(0.5, -260, 1, -68)
	bottomBar.BackgroundColor3 = Color3.fromRGB(16, 18, 38)
	bottomBar.BackgroundTransparency = 0.12
	bottomBar.Parent = gui
	makeCorner(bottomBar, 14)

	local coreBtn = makeBtn("⚡ Click Core", Color3.fromRGB(255, 145, 35), UDim2.new(0, 120, 0, 40), bottomBar)
	coreBtn.Position = UDim2.new(0, 10, 0, 8)
	coreBtn.MouseButton1Click:Connect(function()
		Remotes.GetEvent("ClickCore"):FireServer()
	end)

	local homeBtn = makeBtn("🏠 Base", Color3.fromRGB(60, 185, 255), UDim2.new(0, 110, 0, 40), bottomBar)
	homeBtn.Position = UDim2.new(0, 138, 0, 8)
	homeBtn.MouseButton1Click:Connect(function()
		Remotes.GetEvent("TeleportHome"):FireServer()
	end)

	local shopBtn = makeBtn("🛒 Shop", Color3.fromRGB(46, 196, 182), UDim2.new(0, 115, 0, 40), bottomBar)
	shopBtn.Position = UDim2.new(0, 256, 0, 8)
	shopBtn.MouseButton1Click:Connect(openShop)

	local rebBtn = makeBtn("✨ Rebirth", Color3.fromRGB(205, 70, 235), UDim2.new(0, 130, 0, 40), bottomBar)
	rebBtn.Position = UDim2.new(0, 380, 0, 8)
	rebBtn.MouseButton1Click:Connect(function()
		Remotes.GetEvent("RequestRebirth"):FireServer()
	end)

	-- Cosmic Shop Modal
	shopModal = Instance.new("Frame")
	shopModal.Size = UDim2.new(0, 440, 0, 280)
	shopModal.Position = UDim2.new(0.5, -220, 0.5, -140)
	shopModal.BackgroundColor3 = Color3.fromRGB(20, 24, 48)
	shopModal.Visible = false
	shopModal.Parent = gui
	makeCorner(shopModal, 16)

	local sTitle = Instance.new("TextLabel")
	sTitle.Size = UDim2.new(1, -60, 0, 42)
	sTitle.Position = UDim2.new(0, 14, 0, 8)
	sTitle.BackgroundTransparency = 1
	sTitle.Font = Enum.Font.FredokaOne
	sTitle.TextColor3 = Color3.new(1, 1, 1)
	sTitle.TextScaled = true
	sTitle.TextXAlignment = Enum.TextXAlignment.Left
	sTitle.Text = "🛒 Cosmic Shop"
	sTitle.Parent = shopModal

	local closeBtn = makeBtn("X", Color3.fromRGB(235, 65, 85), UDim2.new(0, 36, 0, 36), shopModal)
	closeBtn.Position = UDim2.new(1, -44, 0, 10)
	closeBtn.MouseButton1Click:Connect(function()
		shopModal.Visible = false
	end)

	shopList = Instance.new("ScrollingFrame")
	shopList.Size = UDim2.new(1, -20, 1, -64)
	shopList.Position = UDim2.new(0, 10, 0, 56)
	shopList.BackgroundTransparency = 1
	shopList.CanvasSize = UDim2.new(0, 0, 2, 0)
	shopList.Parent = shopModal

	local layout = Instance.new("UIListLayout")
	layout.Padding = UDim.new(0, 8)
	layout.Parent = shopList
end

function UIController.UpdateState(st: any)
	statsLabel.Text = string.format(
		"🪙 $%d  |  ⚡ +$%d/s  |  🍀 %.2fx  |  ✨ R%d  |  🔥 %.1fx Core",
		st.Cash or 0,
		st.IncomePerSec or 0,
		st.Luck or 1,
		st.Rebirths or 0,
		st.Overdrive or 1
	)
	if st.Shield then
		if st.Shield.Active then
			shieldLabel.Text = string.format("🛡️ LOCKED: %ds", st.Shield.TimeLeft)
		elseif st.Shield.Cooldown > 0 then
			shieldLabel.Text = string.format("⚠️ OPEN (CD: %ds)", st.Shield.Cooldown)
		else
			shieldLabel.Text = "🛡️ Shield: READY"
		end
	end
end

function UIController.UpdateEvent(ev: any)
	latestEvent = ev
	if ev.IsShowerActive then
		alertLabel.Text = "☄️⚡ METEOR SHOWER ACTIVE! 3x LUCK & MUTATIONS!"
		alertLabel.Visible = true
	end
end

function UIController.ShowAlert(msg: string)
	alertLabel.Text = msg
	alertLabel.Visible = true
	task.delay(4.5, function()
		if not (latestEvent and latestEvent.IsShowerActive) then
			alertLabel.Visible = false
		end
	end)
end

return UIController
