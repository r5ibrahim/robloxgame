--!strict
-- Right-side currency stack: each row is just the currency icon and amount on a dark strip that
-- fades in from the left. Essence gets a "+" shop button and a "+X in Ns" income caption. The
-- game pass ad sits above it.
local Shared = game:GetService("ReplicatedStorage").Shared
local Config = require(Shared.Config)
local Net = require(Shared.Net)
local Types = require(Shared.Types)
local BigNum = require(Shared.Util.BigNum)
local UpgradeBoards = require(script.Parent.UpgradeBoards)
local Gui = require(script.Parent.Components.Gui)
local Counter = require(script.Parent.Components.Counter)
local Scope = require(script.Parent.Scope)
local Kit = require(script.Parent.Kit)
local Style = require(script.Parent.Kit.Style)
local Navigation = require(script.Parent.Navigation)
local HudKit = require(script.Parent.HudKit)
local Glyphs = require(script.Parent.Kit.Glyphs)
local HudPassAd = require(script.Parent.HudPassAd)
local HudHint = require(script.Parent.HudHint)

local HudWallet = {}
local VISIBLE_ROWS = 5
local zero = BigNum.zero()
local incomeWindow = 60
local currencyZones: { [Types.CurrencyId]: Types.ZoneId } = {
	runeDust = "rune_sanctum",
	energy = "storm_spire",
	stardust = "starfall_isle",
	moonstone = "lunar_crater",
	nebulaGas = "nebula_drift",
	cometShards = "comet_reach",
	solarFlux = "solar_array",
	voidMatter = "void_singularity",
	starlight = "constellation_peak",
	quasarCores = "starfall_isle",
}
type Render = (Types.ClientState) -> boolean
type Row = { panel: Frame, set: (Types.BigNum, boolean) -> () }
type Sample = { second: number, amount: Types.BigNum }

local function makeRow(parent: GuiObject, def: Types.CurrencyDef): Row
	local essence = def.id == "essence"
	local color = Kit.colors[def.id]
	-- Just the icon and the amount over a dark strip that fades in from the left.
	local panel = Gui.frame(parent, def.id, UDim2.new(1, 0, 0, 52))
	panel.BackgroundColor3 = HudKit.ink
	panel.BackgroundTransparency = 0
	HudKit.round(panel, 0.18)
	local fade = Instance.new("UIGradient")
	fade.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.35, 0.82),
		NumberSequenceKeypoint.new(1, 0.38),
	})
	fade.Parent = panel
	local edge = Gui.frame(panel, "Edge", UDim2.new(0.6, 0, 0, 2), UDim2.fromScale(1, 1))
	edge.AnchorPoint = Vector2.new(1, 1)
	edge.BackgroundColor3 = color
	edge.BackgroundTransparency = 0
	local edgeFade = Instance.new("UIGradient")
	edgeFade.Transparency = NumberSequence.new(1, 0.2)
	edgeFade.Parent = edge
	panel.LayoutOrder = def.order
	panel.Visible = false
	local text = HudKit.text(panel, "", UDim2.fromScale(0.74, 0.8), UDim2.fromScale(0.02, 0.1), {
		align = Enum.TextXAlignment.Right,
		colors = { Style.white, color:Lerp(Style.white, 0.35), color },
		max = 40,
		stroke = 3,
	})
	local icon =
		Glyphs.draw(panel, def.id, UDim2.fromScale(1, 1), UDim2.fromScale(0.99, 0.5), color)
	icon.AnchorPoint = Vector2.new(1, 0.5)
	if essence then
		local plus = Style.button(panel, UDim2.fromScale(0.8, 0.8), UDim2.fromScale(-0.03, 0.5))
		plus.Name = "OpenShop"
		plus.AnchorPoint = Vector2.new(1, 0.5)
		Gui.aspect(plus, 1)
		HudKit.bubble(
			plus,
			{ Color3.fromRGB(255, 150, 250), Color3.fromRGB(176, 64, 236) },
			HudKit.ink,
			0.3
		)
		HudKit.text(
			plus,
			"+",
			UDim2.fromScale(0.9, 0.9),
			UDim2.fromScale(0.05, 0.02),
			{ max = 40, stroke = 2.5 }
		)
		Style.press(plus, function()
			Navigation.open:Fire("shop")
		end)
	end

	local set = Counter.bind(text, zero, function(value)
		return BigNum.format(value)
	end)
	return { panel = panel, set = set }
end

function HudWallet.mount(root: Frame, scope: Scope.Scope, player: Player): Render
	-- Pass ad sits under the hint; the currencies fill the middle third of the screen as a
	-- scrolling list that shows up to VISIBLE_ROWS at once.
	local adFrame = Gui.frame(root, "AdSlot", UDim2.fromOffset(0, 0))
	adFrame.AnchorPoint = Vector2.new(1, 0)
	local ad = HudPassAd.mount(adFrame, player, scope)
	local wallet = Instance.new("ScrollingFrame")
	wallet.Name = "CurrencyStack"
	wallet.AnchorPoint = Vector2.new(1, 0)
	wallet.BackgroundTransparency = 1
	wallet.BorderSizePixel = 0
	wallet.CanvasSize = UDim2.new()
	wallet.AutomaticCanvasSize = Enum.AutomaticSize.Y
	wallet.ScrollingDirection = Enum.ScrollingDirection.Y
	wallet.ScrollBarThickness = 4
	wallet.ScrollBarImageColor3 = HudKit.white
	wallet.ScrollBarImageTransparency = 0.5
	wallet.VerticalScrollBarInset = Enum.ScrollBarInset.ScrollBar
	wallet.Parent = root
	local layout = Gui.list(wallet, 0)
	layout.VerticalAlignment = Enum.VerticalAlignment.Top
	local inset = Instance.new("UIPadding")
	inset.Parent = wallet
	local rowHeight = 52
	local function fit()
		local view = root.AbsoluteSize
		if view.Y <= 0 then
			return
		end
		local portrait = view.X < view.Y
		local compact = view.Y < 600
		local edge = if compact then 6 else 12
		local width = math.round(
			math.clamp(view.X * (if portrait then 0.42 elseif compact then 0.2 else 0.15), 150, 320)
		)
		-- Middle third of the screen holds the list.
		local band = math.round(view.Y / 3)
		local gap = math.max(3, math.round(band * 0.02))
		rowHeight = math.floor((band - gap * (VISIBLE_ROWS - 1)) / VISIBLE_ROWS)
		wallet.Position = UDim2.new(1, -edge, 0, band)
		wallet.Size = UDim2.fromOffset(width + rowHeight, band)
		inset.PaddingLeft = UDim.new(0, rowHeight)
		inset.PaddingRight = UDim.new(0, 6)
		layout.Padding = UDim.new(0, gap)
		for _, child in wallet:GetChildren() do
			if child:IsA("Frame") then
				child.Size = UDim2.new(1, 0, 0, rowHeight)
			end
		end
		-- Ad between the hint (under the PLAYERS button) and the currency list.
		local _, hintHeight = HudHint.size(view)
		local hintBottom = HudHint.TOP + hintHeight
		local adTop = hintBottom + 6
		local adHeight = math.max(0, band - adTop - gap)
		adFrame.Visible = ad.Visible and not compact and adHeight > 60
		adFrame.Position = UDim2.new(1, -edge, 0, adTop)
		adFrame.Size = UDim2.fromOffset(width, adHeight)
	end
	scope.add(root:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit))
	scope.add(ad:GetPropertyChangedSignal("Visible"):Connect(fit))

	local rows: { [string]: Row } = {}
	for _, def in Config.Currencies do
		rows[def.id] = makeRow(wallet, def)
	end
	fit()
	local first = rows.essence.panel
	first.ZIndex = 2
	local gainLabel =
		HudKit.text(first, "", UDim2.fromScale(0.9, 0.34), UDim2.fromScale(0.02, 1.0), {
			align = Enum.TextXAlignment.Right,
			colors = { Color3.fromRGB(200, 255, 200), HudKit.green },
			max = 16,
			stroke = 1.8,
		})
	gainLabel.Visible = false
	local samples: { [number]: Sample } = {}
	local since = math.floor(os.clock())
	local function drawGain()
		local now = math.floor(os.clock())
		local total = zero
		for index, sample in samples do
			if now - sample.second < incomeWindow then
				total = BigNum.add(total, sample.amount)
			else
				samples[index] = nil
			end
		end
		gainLabel.Visible = BigNum.gt(total, zero)
		if gainLabel.Visible then
			local seconds = math.clamp(now - since, 1, incomeWindow)
			local caption = "+" .. BigNum.format(total) .. " in " .. tostring(seconds) .. "s"
			if caption ~= gainLabel.Text then
				gainLabel.Text = caption
			end
		end
	end
	scope.add(
		Net.event("EssenceCollected").OnClientEvent
			:Connect(function(_ids: { number }, amount: Types.BigNum)
				local second = math.floor(os.clock())
				local index = second % incomeWindow
				local sample = samples[index]
				if sample and sample.second == second then
					sample.amount = BigNum.add(sample.amount, amount)
				else
					samples[index] = { second = second, amount = amount }
				end
			end)
	)
	local timer = task.spawn(function()
		while true do
			task.wait(1)
			drawGain()
		end
	end)
	scope.onDestroy(function()
		task.cancel(timer)
	end)

	return function(state)
		local data = state.data
		local changed = false
		for _, def in Config.Currencies do
			local id: Types.CurrencyId = def.id
			local row = rows[id]
			local amount = data.currencies[id]
			local zone = currencyZones[id]
			local pinned = data.pinnedCurrencies[id]
			local show = if id == "essence"
				then true
				elseif pinned ~= nil then pinned
				else BigNum.gt(amount, zero)
					or (zone ~= nil and data.zones[zone] == true)
					or (id == "shards" and UpgradeBoards.rebirthUnlocked(data))
					or (id == "aether" and data.transcendences > 0)
			if show then
				row.set(amount, not row.panel.Visible or data.settings.reducedEffects)
			end
			changed = changed or row.panel.Visible ~= show
			row.panel.Visible = show
		end
		return changed
	end
end

return HudWallet
