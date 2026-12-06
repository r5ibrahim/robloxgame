--!strict
-- Banner under the prestige progress that tells the player what to do next (Shared/GoalTracker):
-- "NEW UNLOCK!" for a feature they have not tried yet, "YOU CAN BUY" for an affordable upgrade,
-- or "NEXT UPGRADE" with a progress bar. Hidden while the first-steps guide or a menu is open.
local Shared = game:GetService("ReplicatedStorage").Shared
local GoalTracker = require(Shared.GoalTracker)
local Types = require(Shared.Types)
local BigNum = require(Shared.Util.BigNum)
local Gui = require(script.Parent.Components.Gui)
local HudKit = require(script.Parent.HudKit)
local Navigation = require(script.Parent.Navigation)
local Scope = require(script.Parent.Scope)
local Sfx = require(script.Parent.Sfx)
local Style = require(script.Parent.Kit.Style)
local Theme = require(script.Parent.Theme)

local HudGoal = {}
local TOP = 62 -- clears Roblox's top-left menu buttons (this ScreenGui ignores the top bar)
type Draw = (Types.ClientState) -> ()

-- Opens the menu a goal points at (GoalTracker route keys).
local function openRoute(key: string?)
	if key == "runes" then
		Navigation.open:Fire("runes")
	elseif key == "titles" then
		Navigation.open:Fire("titles")
	elseif key == "classes" then
		Navigation.open:Fire("classes")
	elseif key == "rebirth" then
		Navigation.open:Fire("rebirth")
	elseif key == "ascension" then
		Navigation.open:Fire("ascension")
	elseif key == "rebirthUpgrades" then
		Navigation.open:Fire("rebirthUpgrades")
	end
end

type Look = { header: string, accent: Color3, tile: { Color3 } }
local newLook: Look = {
	header = "NEW UNLOCK!",
	accent = HudKit.yellow,
	tile = { Color3.fromRGB(255, 150, 230), Color3.fromRGB(160, 92, 255) },
}
local looks: { [string]: Look } = {
	new = newLook,
	buy = {
		header = "YOU CAN BUY",
		accent = HudKit.green,
		tile = { Color3.fromRGB(150, 255, 170), Color3.fromRGB(30, 190, 100) },
	},
	next = {
		header = "NEXT UPGRADE",
		accent = HudKit.cyan,
		tile = { Color3.fromRGB(150, 230, 255), Color3.fromRGB(50, 120, 255) },
	},
}

function HudGoal.mount(root: Frame, playerGui: PlayerGui, scope: Scope.Scope): Draw
	local banner = Style.button(root, UDim2.fromOffset(0, 0), UDim2.fromOffset(10, TOP))
	banner.Name = "GoalBanner"
	local _, rim = HudKit.bubble(
		banner,
		{ Color3.fromRGB(62, 34, 132), Color3.fromRGB(38, 20, 86) },
		HudKit.yellow,
		0.24
	)
	rim.Thickness = 4
	local pop = Gui.scale(banner)
	local tile = Gui.frame(banner, "Tile", UDim2.fromScale(0.78, 0.78), UDim2.fromScale(0.02, 0.11))
	Gui.aspect(tile, 1)
	local tileGradient = HudKit.bubble(tile, newLook.tile, HudKit.white, 0.26, 135)
	local glyph = Gui.frame(tile, "Glyph", UDim2.fromScale(1, 1))
	local header =
		HudKit.text(banner, "", UDim2.fromScale(0.44, 0.32), UDim2.fromScale(0.19, 0.08), {
			align = Enum.TextXAlignment.Left,
			max = 26,
			stroke = 2.5,
		})
	local body = HudKit.text(banner, "", UDim2.fromScale(0.78, 0.46), UDim2.fromScale(0.19, 0.42), {
		align = Enum.TextXAlignment.Left,
		max = 34,
		stroke = 2.8,
	})
	local costBox =
		Gui.frame(banner, "Cost", UDim2.fromScale(0.34, 0.32), UDim2.fromScale(0.97, 0.08))
	costBox.AnchorPoint = Vector2.new(1, 0)
	local costText = HudKit.text(costBox, "", UDim2.fromScale(0.78, 1), UDim2.fromScale(0, 0), {
		align = Enum.TextXAlignment.Right,
		max = 26,
		stroke = 2.4,
	})
	local costIcon = Gui.frame(costBox, "Icon", UDim2.fromScale(0.2, 1), UDim2.fromScale(0.8, 0))
	local track =
		Gui.frame(banner, "Track", UDim2.fromScale(0.78, 0.1), UDim2.fromScale(0.19, 0.84))
	track.BackgroundColor3 = HudKit.ink
	track.BackgroundTransparency = 0.2
	HudKit.round(track, 0.5)
	local fill = Gui.frame(track, "Fill", UDim2.fromScale(0, 1))
	fill.BackgroundColor3 = HudKit.white
	fill.BackgroundTransparency = 0
	HudKit.round(fill, 0.5)
	local fillGradient = Instance.new("UIGradient")
	fillGradient.Color = HudKit.sequence({ HudKit.cyan, Color3.fromRGB(80, 140, 255) })
	fillGradient.Parent = fill

	local menuOpen = false
	local current: GoalTracker.Goal? = nil
	local shownKey: string? = nil
	local function visible(): boolean
		return current ~= nil and not menuOpen and playerGui:GetAttribute("GuideVisible") ~= true
	end
	local function fit()
		local view = root.AbsoluteSize
		local portrait = view.X < view.Y
		local compact = view.Y < 600
		local width = math.round(
			math.clamp(
				view.X * (if portrait then 0.86 elseif compact then 0.36 else 0.24),
				240,
				480
			)
		)
		banner.Size = UDim2.fromOffset(width, math.round(width / 5.6))
		-- Top left (below Roblox's top bar buttons), where the HUD is empty.
		banner.Position = UDim2.fromOffset(10, if portrait then TOP + 40 else TOP)
		banner.Visible = visible()
	end
	scope.add(root:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit))
	scope.add(playerGui:GetAttributeChangedSignal("GuideVisible"):Connect(fit))
	scope.add(Navigation.changed:Connect(function(page)
		menuOpen = page ~= nil
		fit()
	end))
	Style.press(banner, function()
		openRoute(if current then current.route else nil)
	end)

	-- Pulse the rim while a NEW UNLOCK is waiting.
	local pulse = task.spawn(function()
		while true do
			task.wait(0.05)
			if current and current.kind == "new" and banner.Visible and not Theme.reduced() then
				rim.Transparency = 0.25 + 0.25 * math.sin(os.clock() * 5)
			elseif rim.Transparency ~= 0 then
				rim.Transparency = 0
			end
		end
	end)
	scope.onDestroy(function()
		task.cancel(pulse)
	end)

	fit()
	return function(state)
		local goal = GoalTracker.pick(state.data, state.stats)
		current = goal
		banner.Visible = visible()
		if not goal then
			shownKey = nil
			return
		end
		local look = looks[goal.kind] or newLook
		local cost = goal.cost
		costBox.Visible = cost ~= nil
		if cost then
			local text = BigNum.format(cost)
			if costText.Text ~= text then
				costText.Text = text
			end
		end
		track.Visible = goal.kind == "next"
		if goal.progress then
			fill.Size = UDim2.fromScale(goal.progress, 1)
		end
		if goal.key == shownKey then
			return
		end
		local first = shownKey == nil
		shownKey = goal.key
		header.Text = look.header
		header.TextColor3 = look.accent
		rim.Color = look.accent
		tileGradient.Color = HudKit.sequence(look.tile)
		body.Text = if goal.kind == "new" then goal.text else goal.text .. "!"
		glyph:ClearAllChildren()
		HudKit.glyph(glyph, goal.icon, 0.66)
		costIcon:ClearAllChildren()
		if goal.currency then
			HudKit.glyph(costIcon, goal.currency, 1)
		end
		if not Theme.reduced() then
			pop.Scale = 0.8
			Theme.tween(pop, Theme.pop, { Scale = 1 })
		end
		if goal.kind == "new" and not first and banner.Visible then
			Sfx.play("success")
		end
	end
end

return HudGoal
