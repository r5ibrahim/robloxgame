--!strict
-- Top of the HUD: a thin gold strip across the screen plus a big rainbow "Progress For
-- Ascension N" heading with a chunky rounded bar. Also the live event pill (top-left) and the
-- combo boost timers (bottom-left).
local Workspace = game:GetService("Workspace")
local Shared = game:GetService("ReplicatedStorage").Shared
local Shop = require(Shared.Config.Shop)
local Types = require(Shared.Types)
local BigNum = require(Shared.Util.BigNum)
local ProgressFraction = require(Shared.Util.ProgressFraction)
local Gui = require(script.Parent.Components.Gui)
local Scope = require(script.Parent.Scope)
local Theme = require(script.Parent.Theme)
local Kit = require(script.Parent.Kit)
local Style = require(script.Parent.Kit.Style)
local ComboMeter = require(script.Parent.ComboMeter)
local HudKit = require(script.Parent.HudKit)
local Navigation = require(script.Parent.Navigation)

local HudStatus = {}
type Draw = (Types.ClientState) -> ()
local gold = Color3.fromRGB(255, 212, 50)
local surgeNames = { runeLuck = "RUNE LUCK", essenceMult = "ESSENCE" } :: { [string]: string }

function HudStatus.progress(root: Frame, fill: Frame, player: Player): Draw
	local area =
		Gui.frame(root, "AscensionProgress", UDim2.fromScale(0.4, 0.14), UDim2.fromScale(0.5, 0.03))
	area.AnchorPoint = Vector2.new(0.5, 0)
	local heading = HudKit.text(area, "", UDim2.fromScale(1, 0.42), UDim2.fromScale(0, 0), {
		colors = {
			Color3.fromRGB(124, 243, 255),
			Color3.fromRGB(181, 140, 255),
			Color3.fromRGB(255, 122, 217),
		},
		rotation = 0,
		max = 64,
		stroke = 4,
	})
	local track = Gui.frame(area, "Bar", UDim2.fromScale(0.78, 0.22), UDim2.fromScale(0.11, 0.46))
	track.BackgroundColor3 = HudKit.ink
	track.BackgroundTransparency = 0.1
	HudKit.round(track, 0.5)
	Gui.stroke(track, HudKit.white, 3).BorderStrokePosition = Enum.BorderStrokePosition.Inner
	local bar = Gui.frame(track, "Fill", UDim2.fromScale(0, 1))
	bar.BackgroundColor3 = HudKit.white
	bar.BackgroundTransparency = 0
	HudKit.round(bar, 0.5)
	local barGradient = Instance.new("UIGradient")
	barGradient.Color = HudKit.sequence({
		Color3.fromRGB(255, 236, 110),
		Color3.fromRGB(255, 176, 60),
		Color3.fromRGB(255, 120, 190),
	})
	barGradient.Parent = bar
	local sub = HudKit.text(track, "", UDim2.fromScale(0.94, 0.8), UDim2.fromScale(0.03, 0.1), {
		max = 26,
		stroke = 2.4,
	})
	sub.ZIndex = bar.ZIndex + 2
	-- Below the goal banner / guide card that sits under the bar.
	local combo = Gui.frame(area, "ComboDisplay", UDim2.fromScale(1, 0.8), UDim2.fromScale(0, 1.12))
	ComboMeter.new(combo, player)
	local scope = Scope.new(area)
	local menuOpen = false
	local function fit()
		local view = root.AbsoluteSize
		local compact = view.Y > 0 and view.Y < 600 and view.X > view.Y
		local portrait = view.X < view.Y
		area.Size = if compact
			then UDim2.fromScale(0.46, 0.2)
			elseif portrait then UDim2.fromScale(0.94, 0.1)
			else UDim2.fromScale(0.4, 0.15)
		area.Position = UDim2.fromScale(0.5, if compact then 0.045 else 0.03)
		combo.Visible = not compact or not menuOpen
	end
	scope.add(root:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit))
	scope.add(Navigation.changed:Connect(function(page)
		menuOpen = page ~= nil
		fit()
	end))
	fit()
	local motions: { Tween } = {}
	local lastFraction = -1
	local function cancel()
		for _, motion in motions do
			motion:Cancel()
		end
		table.clear(motions)
	end
	scope.onDestroy(cancel)
	return function(state)
		local progress = state.data.essenceThisAscension
		local requirement = state.stats.ascendRequirement
		local fraction = ProgressFraction.ascension(progress, requirement)
		local percent = if BigNum.gte(progress, requirement)
			then 100
			else math.min(fraction * 100, 99.99)
		heading.Text = string.format("Progress For Ascension %d", state.data.ascensions + 1)
		sub.Text = string.format(
			"%.2f%%  ·  %s / %s Essence",
			percent,
			BigNum.format(progress),
			BigNum.format(requirement)
		)
		if fraction ~= lastFraction or state.data.settings.reducedEffects then
			cancel()
			local size = UDim2.fromScale(fraction, 1)
			if lastFraction < 0 or state.data.settings.reducedEffects then
				fill.Size = size
				bar.Size = size
			else
				table.insert(motions, Theme.tween(fill, Theme.soft, { Size = size }))
				table.insert(motions, Theme.tween(bar, Theme.soft, { Size = size }))
			end
			lastFraction = fraction
		end
	end
end

function HudStatus.strip(playerGui: PlayerGui, lifetime: Scope.Scope): (Frame, ScreenGui)
	local screen, root = Gui.screen(playerGui, "EssenceProgressStrip", 9)
	screen.ScreenInsets = Enum.ScreenInsets.None
	screen.ClipToDeviceSafeArea = false
	local track = Gui.frame(root, "GoldProgress", UDim2.fromScale(1, 23 / 1080))
	Gui.panelFace(track, gold, Color3.fromRGB(36, 25, 7))
	track.ClipsDescendants = true
	local fill = Gui.frame(track, "Fill", UDim2.fromScale(0, 1))
	Style.ribbon(fill, gold, 90)
	lifetime.onDestroy(function()
		screen:Destroy()
	end)
	return fill, screen
end

function HudStatus.eventPill(playerGui: PlayerGui, player: Player, lifetime: Scope.Scope): ScreenGui
	local screen, root = Gui.screen(playerGui, "EssenceLiveEvent", 11)
	screen.ScreenInsets = Enum.ScreenInsets.TopbarSafeInsets
	local pill =
		Gui.frame(root, "EventPill", UDim2.fromScale(0.7, 0.9), UDim2.fromScale(0.008, 0.5))
	pill.AnchorPoint = Vector2.new(0, 0.5)
	Gui.panelFace(pill, gold, Style.fill)
	local aspect = Gui.aspect(pill, 6.5)
	local label = Kit.text(pill, "", {
		size = UDim2.fromScale(0.91, 0.83),
		position = UDim2.fromScale(0.045, 0.085),
		textSize = 13,
	})
	label.FontFace = Kit.font("Bold")

	local hideAtEnd: thread? = nil
	local function refresh()
		if hideAtEnd then
			task.cancel(hideAtEnd)
			hideAtEnd = nil
		end
		local text = player:GetAttribute("EventBannerText")
		local endsAt = player:GetAttribute("EventEndsAt")
		local remaining = if typeof(endsAt) == "number"
			then endsAt - Workspace:GetServerTimeNow()
			else nil
		if typeof(text) ~= "string" or text == "" or remaining == nil or not (remaining > 0) then
			pill.Visible = false
			return
		end
		label.Text = text
		aspect.AspectRatio = math.clamp(#text / 5.9, 3.5, 11)
		pill.Visible = true
		hideAtEnd = task.delay(remaining, function()
			hideAtEnd = nil
			pill.Visible = false
		end)
	end
	lifetime.add(player:GetAttributeChangedSignal("EventBannerText"):Connect(refresh))
	lifetime.add(player:GetAttributeChangedSignal("EventEndsAt"):Connect(refresh))
	lifetime.onDestroy(function()
		if hideAtEnd then
			task.cancel(hideAtEnd)
		end
		screen:Destroy()
	end)
	refresh()
	return screen
end

function HudStatus.boosts(root: Frame, player: Player, scope: Scope.Scope)
	local scale = 248 / 1920
	local list = Gui.frame(
		root,
		"ComboBoosts",
		UDim2.fromScale(scale, 110 / 1080),
		UDim2.fromScale(0.006, 0.97)
	)
	list.AnchorPoint = Vector2.new(0, 1)
	Gui.aspect(list, 248 / 110)
	local arrangement = Gui.list(list, 0)
	arrangement.HorizontalAlignment = Enum.HorizontalAlignment.Left
	arrangement.VerticalAlignment = Enum.VerticalAlignment.Bottom
	local function line(value: string, color: Color3, height: number, size: number): TextLabel
		return Kit.text(list, value, {
			size = UDim2.fromScale(1, height / 110),
			position = UDim2.fromScale(0, 0),
			colors = { color:Lerp(Style.white, 0.45), color },
			textSize = size,
			align = Enum.TextXAlignment.Left,
			stroke = 1.8,
		})
	end
	local title = line("COMBO BOOSTS", Style.white, 27, 24)
	title.LayoutOrder = 1
	local time = line("", Color3.fromRGB(207, 235, 196), 24, 21)
	time.LayoutOrder = 2
	local labels: { TextLabel } = {}
	for index, surge in Shop.Surges do
		local key = if surge.stat == "essenceMult" then "essence" else surge.stat
		local label = line("", Kit.colors[key] or Style.white, 22, 20)
		label.LayoutOrder = index + 2
		labels[index] = label
	end

	local function refresh()
		local now = Workspace:GetServerTimeNow()
		local remaining = 0
		for index, surge in Shop.Surges do
			local endTime = player:GetAttribute(surge.untilAttribute)
			local multiplier = player:GetAttribute(surge.multiplierAttribute)
			local seconds = if typeof(endTime) == "number" then math.ceil(endTime - now) else 0
			local label = labels[index]
			label.Visible = seconds > 0 and typeof(multiplier) == "number" and multiplier > 1
			if label.Visible and typeof(multiplier) == "number" then
				remaining = math.max(remaining, seconds)
				label.Text = "x"
					.. BigNum.format(multiplier)
					.. " "
					.. (surgeNames[surge.stat] or string.upper(surge.stat))
			end
		end
		list.Visible = remaining > 0
		if list.Visible then
			time.Text =
				string.format("%dm %02ds TIME LEFT", math.floor(remaining / 60), remaining % 60)
		end
	end
	for _, surge in Shop.Surges do
		scope.add(player:GetAttributeChangedSignal(surge.untilAttribute):Connect(refresh))
		scope.add(player:GetAttributeChangedSignal(surge.multiplierAttribute):Connect(refresh))
	end
	local timer = task.spawn(function()
		while true do
			task.wait(1)
			refresh()
		end
	end)
	scope.onDestroy(function()
		task.cancel(timer)
	end)
	refresh()
end

return HudStatus
