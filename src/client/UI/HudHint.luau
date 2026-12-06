--!strict
-- Top-right HINT with a rotating game tip on a faint see-through backing. The X closes it for the session. While it is
-- showing it publishes its width as the PlayerGui "TopRightInset" attribute so toasts and the
-- rune feed line up beside it instead of underneath.
local Shared = game:GetService("ReplicatedStorage").Shared
local Config = require(Shared.Config)
local EssenceRarities = require(Shared.Config.EssenceRarities)
local Gui = require(script.Parent.Components.Gui)
local HudKit = require(script.Parent.HudKit)
local Navigation = require(script.Parent.Navigation)
local Scope = require(script.Parent.Scope)
local Style = require(script.Parent.Kit.Style)
local Theme = require(script.Parent.Theme)

local HudHint = {}
-- The hint sits under the PLAYERS button at the top right.
HudHint.TOP = 60

function HudHint.size(view: Vector2): (number, number)
	local width = math.round(math.clamp(view.X * 0.15, 210, 300))
	return width, math.round(width * 0.36)
end
local ROTATE_SECONDS = 40

local function rarity(index: number): EssenceRarities.Rarity
	return EssenceRarities.get(index)
end

local function tips(): { string }
	local shiny, mythic = rarity(2), rarity(#EssenceRarities.list)
	return {
		string.format(
			"%s Essence shows up 1 in %d drops and is worth x%d!",
			shiny.name,
			shiny.odds,
			shiny.valueMult
		),
		string.format(
			"Spot a %s Essence? It's 1 in %d and worth x%d!",
			mythic.name,
			mythic.odds,
			mythic.valueMult
		),
		string.format(
			"You keep earning Essence while offline, for up to %d hours.",
			Config.OFFLINE_CAP_SECONDS // 3600
		),
		string.format(
			"Collect Essence quickly to build a combo for up to x%d Essence!",
			Config.COMBO_MAX_MULT
		),
		"Rebirth resets your Essence but pays Rebirth Points for permanent upgrades.",
		"Every Ascension gives a permanent multiplier that stacks forever.",
		"Rune Luck makes the rare runes show up more often.",
		"Classes change your aura's style and give a bonus. Ascend to unlock more!",
		"Pin any currency to this side of the screen from the Stats menu.",
		"You earn a free Star Token just for playing. Spend them in the Shop!",
		"Use Teleport to jump straight to any zone.",
		"Ultra-rare aura rolls get announced to the whole server!",
		"The upgrade trees on Starfall Isle and Lunar Crater give big space boosts.",
		"Game running slow? Turn on Reduced Effects in Settings.",
		"Press Tab to show or hide the player list.",
	}
end

function HudHint.mount(root: Frame, playerGui: PlayerGui, scope: Scope.Scope)
	local list = tips()
	local card = Gui.frame(root, "HintCard", UDim2.fromOffset(0, 0))
	card.AnchorPoint = Vector2.new(1, 0)
	-- Barely-there backing: dark, fading out toward the left and bottom edges.
	card.BackgroundColor3 = HudKit.ink
	card.BackgroundTransparency = 0
	HudKit.round(card, 0.2)
	local shade = Instance.new("UIGradient")
	shade.Rotation = 20
	shade.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.45, 0.72),
		NumberSequenceKeypoint.new(1, 0.55),
	})
	shade.Parent = card
	local pop = Gui.scale(card)
	HudKit.text(card, "HINT!", UDim2.fromScale(0.5, 0.3), UDim2.fromScale(0.25, 0.04), {
		colors = { Color3.fromRGB(255, 250, 190), HudKit.yellow },
		max = 30,
		stroke = 2.5,
	})
	local body = HudKit.text(card, "", UDim2.fromScale(0.92, 0.6), UDim2.fromScale(0.04, 0.36), {
		max = 20,
		stroke = 2,
	})
	local close = Style.button(card, UDim2.fromScale(0.3, 0.3), UDim2.fromScale(0.98, 0.04))
	close.Name = "Close"
	close.AnchorPoint = Vector2.new(1, 0)
	close.BackgroundTransparency = 1
	Gui.aspect(close, 1)
	HudKit.text(close, "X", UDim2.fromScale(1, 1), UDim2.fromScale(0, 0), {
		colors = { Color3.fromRGB(255, 200, 200), Color3.fromRGB(255, 70, 90) },
		max = 28,
		stroke = 2.5,
	})

	local index = math.random(1, #list)
	local dismissed = false
	local menuOpen = false
	local function render()
		local view = root.AbsoluteSize
		local compact = view.Y < 600 or view.X < view.Y
		local visible = not dismissed
			and not menuOpen
			and not compact
			and playerGui:GetAttribute("PlayerListOpen") ~= true
		card.Visible = visible
		local width, height = HudHint.size(view)
		local edge = 10
		card.Size = UDim2.fromOffset(width, height)
		card.Position = UDim2.new(1, -edge, 0, HudHint.TOP)
		local listInset = playerGui:GetAttribute("PlayerListInset")
		playerGui:SetAttribute(
			"TopRightInset",
			math.max(
				if visible then width + edge + 6 else 0,
				if typeof(listInset) == "number" then listInset else 0
			)
		)
	end
	local function show(next: number)
		index = next
		body.Text = list[index]
		if not Theme.reduced() then
			pop.Scale = 0.85
			Theme.tween(pop, Theme.pop, { Scale = 1 })
		end
	end
	Style.press(close, function()
		dismissed = true
		render()
	end)
	scope.add(root:GetPropertyChangedSignal("AbsoluteSize"):Connect(render))
	scope.add(playerGui:GetAttributeChangedSignal("PlayerListOpen"):Connect(render))
	scope.add(playerGui:GetAttributeChangedSignal("PlayerListInset"):Connect(render))
	scope.add(Navigation.changed:Connect(function(page)
		menuOpen = page ~= nil
		render()
	end))
	local timer = task.spawn(function()
		while not dismissed do
			task.wait(ROTATE_SECONDS)
			if not dismissed then
				show(index % #list + 1)
			end
		end
	end)
	scope.onDestroy(function()
		task.cancel(timer)
		playerGui:SetAttribute("TopRightInset", 0)
	end)
	show(index)
	render()
end

return HudHint
