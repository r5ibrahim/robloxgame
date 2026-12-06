--!strict
-- Left-side round buttons: Settings and Teleport (the rest of the menus live in the bottom dock).
local Gui = require(script.Parent.Components.Gui)
local HudKit = require(script.Parent.HudKit)
local Navigation = require(script.Parent.Navigation)
local Scope = require(script.Parent.Scope)

local HudSide = {}

function HudSide.mount(root: Frame, scope: Scope.Scope)
	local column = Gui.frame(root, "SideButtons", UDim2.fromOffset(0, 0))
	column.AnchorPoint = Vector2.new(0, 0.5)
	HudKit.roundButton(column, "Settings", "settings", "Settings", {
		Color3.fromRGB(226, 233, 248),
		Color3.fromRGB(128, 146, 186),
		Color3.fromRGB(86, 98, 140),
	}, function()
		Navigation.open:Fire("settings")
	end).root.Position =
		UDim2.fromScale(0, 0)
	HudKit.roundButton(column, "Teleport", "teleport", "Teleport", {
		Color3.fromRGB(150, 255, 214),
		Color3.fromRGB(46, 196, 255),
		Color3.fromRGB(40, 104, 232),
	}, function()
		Navigation.open:Fire("teleport")
	end).root.Position =
		UDim2.fromScale(0, 0.5)

	local function fit()
		local view = root.AbsoluteSize
		if view.Y <= 0 then
			return
		end
		local portrait = view.X < view.Y
		local size = math.round(math.clamp(view.Y * (if portrait then 0.07 else 0.095), 46, 112))
		column.Size = UDim2.fromOffset(math.round(size * 1.05), math.round(size * 2.9))
		column.Position =
			UDim2.new(0, if view.Y < 600 then 6 else 14, if portrait then 0.42 else 0.52, 0)
	end
	scope.add(root:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit))
	fit()
end

return HudSide
