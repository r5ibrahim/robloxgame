--!strict
-- A small game pass ad above the currencies: cycles through the cheaper passes the player does
-- not own yet. Clicking asks the server to prompt the purchase (ShopPurchase sends only the key).
local Shared = game:GetService("ReplicatedStorage").Shared
local Net = require(Shared.Net)
local Shop = require(Shared.Config.Shop)
local Gui = require(script.Parent.Components.Gui)
local HudKit = require(script.Parent.HudKit)
local Scope = require(script.Parent.Scope)
local Style = require(script.Parent.Kit.Style)
local Theme = require(script.Parent.Theme)

local HudPassAd = {}
local MAX_PRICE = 199
local ROTATE_SECONDS = 9

local candidates: { Shop.Pass } = {}
for _, pass in Shop.Passes do
	if pass.price <= MAX_PRICE and pass.id ~= nil and not pass.changesRuneOdds then
		table.insert(candidates, pass)
	end
end
table.sort(candidates, function(a, b)
	return a.price < b.price
end)

-- Returns the ad frame; the caller sizes and places it.
function HudPassAd.mount(parent: GuiObject, player: Player, scope: Scope.Scope): Frame
	local ad = Gui.frame(parent, "PassAd", UDim2.fromScale(1, 1))
	local button = Style.button(ad, UDim2.fromScale(1, 1), UDim2.fromScale(0, 0))
	button.Name = "Buy"
	HudKit.bubble(button, {
		Color3.fromRGB(255, 186, 236),
		Color3.fromRGB(255, 92, 168),
		Color3.fromRGB(255, 150, 60),
	}, HudKit.white, 0.22, 120)
	HudKit.shine(button, 0.22)
	local badge =
		Gui.frame(button, "Icon", UDim2.fromScale(0.82, 0.82), UDim2.fromScale(0.04, 0.09))
	Gui.aspect(badge, 1)
	HudKit.bubble(
		badge,
		{ Color3.fromRGB(255, 248, 170), Color3.fromRGB(255, 186, 20) },
		HudKit.white,
		0.5,
		135
	)
	local iconHolder = Gui.frame(badge, "Glyph", UDim2.fromScale(1, 1))
	local name = HudKit.text(button, "", UDim2.fromScale(0.6, 0.4), UDim2.fromScale(0.37, 0.08), {
		align = Enum.TextXAlignment.Left,
		max = 30,
		stroke = 2.5,
	})
	local tag = Gui.frame(button, "Price", UDim2.fromScale(0.5, 0.36), UDim2.fromScale(0.37, 0.54))
	HudKit.bubble(
		tag,
		{ Color3.fromRGB(120, 245, 140), Color3.fromRGB(24, 186, 88) },
		HudKit.ink,
		0.5
	)
	local price =
		HudKit.text(tag, "", UDim2.fromScale(0.9, 0.8), UDim2.fromScale(0.05, 0.1), { max = 26 })
	local pop = Gui.scale(ad)

	local shown: Shop.Pass? = nil
	local cursor = 0
	local function available(): { Shop.Pass }
		local list: { Shop.Pass } = {}
		for _, pass in candidates do
			if player:GetAttribute("ShopPass_" .. pass.key) ~= true then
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
		HudKit.glyph(iconHolder, pass.icon, 0.66)
		name.Text = pass.name
		price.Text = "R$ " .. tostring(pass.price)
		if not Theme.reduced() then
			pop.Scale = 0.9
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
