--!strict
-- Top-right HINT card with a rotating game tip. The X closes it for the session. While it is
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
	HudKit.bubble(
		card,
		{ Color3.fromRGB(64, 156, 255), Color3.fromRGB(118, 82, 255), Color3.fromRGB(176, 72, 240) },
		HudKit.white,
		0.16,
		115
	)
	local pop = Gui.scale(card)
	HudKit.text(card, "HINT!", UDim2.fromScale(0.6, 0.27), UDim2.fromScale(0.2, 0.06), {
		colors = { Color3.fromRGB(255, 250, 190), HudKit.yellow },
		max = 40,
		stroke = 3,
	})
	local body = HudKit.text(card, "", UDim2.fromScale(0.9, 0.56), UDim2.fromScale(0.05, 0.36), {
		max = 26,
		stroke = 2.2,
	})
	local close = Style.button(card, UDim2.fromScale(0.25, 0.25), UDim2.fromScale(0.97, 0.07))
	close.Name = "Close"
	close.AnchorPoint = Vector2.new(1, 0)
	Gui.aspect(close, 1)
	HudKit.bubble(
		close,
		{ Color3.fromRGB(255, 120, 140), Color3.fromRGB(226, 38, 72) },
		HudKit.ink,
		0.3
	)
	HudKit.text(close, "X", UDim2.fromScale(0.8, 0.8), UDim2.fromScale(0.1, 0.08), { max = 30 })

	local index = math.random(1, #list)
	local dismissed = false
	local menuOpen = false
	local function render()
		local view = root.AbsoluteSize
		local compact = view.Y < 600 or view.X < view.Y
		local visible = not dismissed and not menuOpen and not compact
		card.Visible = visible
		local width = math.round(math.clamp(view.X * 0.18, 240, 380))
		local edge = 10
		card.Size = UDim2.fromOffset(width, math.round(width * 0.44))
		card.Position = UDim2.new(1, -edge, 0, edge)
		playerGui:SetAttribute("TopRightInset", if visible then width + edge + 6 else 0)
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
