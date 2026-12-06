--!strict
-- Game pass ad above the currencies: the pass icon over two counter-spinning ray bursts, the
-- pass name overlapping its top and the Robux price overlapping its bottom, with a gentle
-- pulse and sway. Cycles through the cheaper passes the player does not own yet. Clicking asks
-- the server to prompt the purchase (ShopPurchase sends only the key).
local Shared = game:GetService("ReplicatedStorage").Shared
local Net = require(Shared.Net)
local Shop = require(Shared.Config.Shop)
local Gui = require(script.Parent.Components.Gui)
local Glyphs = require(script.Parent.Kit.Glyphs)
local HudKit = require(script.Parent.HudKit)
local IconImages = require(script.Parent.IconImages)
local Scope = require(script.Parent.Scope)
local Style = require(script.Parent.Kit.Style)
local Theme = require(script.Parent.Theme)

local HudPassAd = {}
local MAX_PRICE = 199
local ROTATE_SECONDS = 9
local SPIN = TweenInfo.new(9, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut, -1)
local SPIN_BACK = TweenInfo.new(14, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut, -1)
local PULSE = TweenInfo.new(0.9, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true)
local SWAY = TweenInfo.new(1.3, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true)
local ROBUX = utf8.char(0xE002)
local preview = game:GetService("RunService"):IsStudio()

local candidates: { Shop.Pass } = {}
for _, pass in Shop.Passes do
	if pass.price <= MAX_PRICE and pass.id ~= nil and not pass.changesRuneOdds then
		table.insert(candidates, pass)
	end
end
table.sort(candidates, function(a, b)
	return a.price < b.price
end)

local function rays(parent: GuiObject, scale: number, color: Color3, fade: number): Frame
	local holder =
		Gui.frame(parent, "Rays", UDim2.fromScale(scale, scale), UDim2.fromScale(0.5, 0.5))
	holder.AnchorPoint = Vector2.new(0.5, 0.5)
	local label = IconImages.label(holder, "rays")
	if label then
		label.ImageColor3 = color
		label.ImageTransparency = fade
	end
	return holder
end

-- Returns the ad frame; the caller sizes and places it.
function HudPassAd.mount(parent: GuiObject, player: Player, scope: Scope.Scope): Frame
	local ad = Gui.frame(parent, "PassAd", UDim2.fromScale(1, 1))
	local button = Style.button(ad, UDim2.fromScale(1, 1), UDim2.fromScale(0, 0))
	button.Name = "Buy"
	button.BackgroundTransparency = 1
	local stage = Gui.frame(button, "Stage", UDim2.fromScale(0.8, 0.8), UDim2.fromScale(0.5, 0.5))
	stage.AnchorPoint = Vector2.new(0.5, 0.5)
	Gui.aspect(stage, 1)
	local glowBack = rays(stage, 1.35, Color3.fromRGB(255, 120, 220), 0.35)
	local glowFront = rays(stage, 1.15, Color3.fromRGB(255, 230, 120), 0.2)
	local iconHolder =
		Gui.frame(stage, "Icon", UDim2.fromScale(0.72, 0.72), UDim2.fromScale(0.5, 0.5))
	iconHolder.AnchorPoint = Vector2.new(0.5, 0.5)
	local pulse = Gui.scale(iconHolder)
	local name = HudKit.text(button, "", UDim2.fromScale(1, 0.26), UDim2.fromScale(0, 0.02), {
		colors = { Color3.fromRGB(255, 255, 255), Color3.fromRGB(255, 226, 120) },
		max = 34,
		stroke = 3,
	})
	name.ZIndex = 5
	local price = HudKit.text(button, "", UDim2.fromScale(1, 0.24), UDim2.fromScale(0, 0.74), {
		colors = { Color3.fromRGB(190, 255, 190), Color3.fromRGB(60, 220, 100) },
		max = 32,
		stroke = 3,
	})
	price.ZIndex = 5
	local pop = Gui.scale(ad)

	local loops: { Tween } = {}
	local function loop(object: Instance, info: TweenInfo, goal: { [string]: unknown })
		table.insert(loops, Theme.tween(object, info, goal))
	end
	if not Theme.reduced() then
		loop(glowFront, SPIN, { Rotation = 360 })
		glowBack.Rotation = 360
		loop(glowBack, SPIN_BACK, { Rotation = 0 })
		pulse.Scale = 0.94
		loop(pulse, PULSE, { Scale = 1.06 })
		iconHolder.Rotation = -6
		loop(iconHolder, SWAY, { Rotation = 6 })
	end
	scope.onDestroy(function()
		for _, tween in loops do
			tween:Cancel()
		end
	end)

	local shown: Shop.Pass? = nil
	local cursor = 0
	local function available(): { Shop.Pass }
		local list: { Shop.Pass } = {}
		for _, pass in candidates do
			-- Studio shows every pass so the ad can be checked on accounts that own them all.
			if preview or player:GetAttribute("ShopPass_" .. pass.key) ~= true then
				table.insert(list, pass)
			end
		end
		return list
	end
	local function show(advance: boolean)
		local list = available()
		if #list == 0 then
			shown = nil
			ad.Visible = false
			return
		end
		if advance then
			cursor += 1
		end
		local pass = list[(cursor % #list) + 1]
		ad.Visible = true
		if pass == shown then
			return
		end
		shown = pass
		iconHolder:ClearAllChildren()
		local icon =
			Glyphs.draw(iconHolder, pass.icon, UDim2.fromScale(1, 1), UDim2.fromScale(0.5, 0.5))
		icon.AnchorPoint = Vector2.new(0.5, 0.5)
		name.Text = pass.name
		price.Text = ROBUX .. " " .. tostring(pass.price)
		if not Theme.reduced() then
			pop.Scale = 0.85
			Theme.tween(pop, Theme.pop, { Scale = 1 })
		end
	end
	Style.press(button, function()
		if shown then
			Net.event("ShopPurchase"):FireServer(shown.key)
		end
	end)
	for _, pass in candidates do
		scope.add(player:GetAttributeChangedSignal("ShopPass_" .. pass.key):Connect(function()
			show(false)
		end))
	end
	local timer = task.spawn(function()
		while true do
			task.wait(ROTATE_SECONDS)
			show(true)
		end
	end)
	scope.onDestroy(function()
		task.cancel(timer)
	end)
	show(false)
	return ad
end

return HudPassAd
