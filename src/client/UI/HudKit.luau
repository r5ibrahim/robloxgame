--!strict
-- Building blocks for the main HUD: rounded "bubble" panels with a bright gradient, a light
-- rim and a top gloss, rounded outlined text, and round icon buttons with a caption.
local Gui = require(script.Parent.Components.Gui)
local Glyphs = require(script.Parent.Kit.Glyphs)
local Style = require(script.Parent.Kit.Style)
local Motion = require(script.Parent.Kit.Motion)

local HudKit = {}
HudKit.ink = Color3.fromRGB(28, 14, 48)
HudKit.white = Color3.new(1, 1, 1)
HudKit.font = Font.fromEnum(Enum.Font.FredokaOne)
HudKit.yellow = Color3.fromRGB(255, 226, 92)
HudKit.green = Color3.fromRGB(88, 232, 120)
HudKit.cyan = Color3.fromRGB(110, 236, 255)
HudKit.pink = Color3.fromRGB(255, 110, 200)
HudKit.violet = Color3.fromRGB(176, 120, 255)

function HudKit.round(object: GuiObject, scale: number): UICorner
	local corner = object:FindFirstChildOfClass("UICorner") or Instance.new("UICorner")
	corner.CornerRadius = UDim.new(scale, 0)
	corner.Parent = object
	return corner
end

function HudKit.sequence(colors: { Color3 }): ColorSequence
	return Style.gradient(colors)
end

-- Paints a frame/button as a glossy rounded panel. Returns its gradient and rim.
function HudKit.bubble(
	object: GuiObject,
	colors: { Color3 },
	rim: Color3?,
	radius: number?,
	rotation: number?
): (UIGradient, UIStroke)
	object.BackgroundColor3 = HudKit.white
	object.BackgroundTransparency = 0
	HudKit.round(object, radius or 0.28)
	local gradient = Instance.new("UIGradient")
	gradient.Color = Style.gradient(colors)
	gradient.Rotation = rotation or 90
	gradient.Parent = object
	local stroke = Gui.stroke(object, rim or HudKit.white, 3)
	stroke.BorderStrokePosition = Enum.BorderStrokePosition.Inner
	local gloss =
		Gui.frame(object, "Gloss", UDim2.fromScale(0.94, 0.42), UDim2.fromScale(0.03, 0.06))
	gloss.BackgroundColor3 = HudKit.white
	gloss.BackgroundTransparency = 0.72
	gloss.ZIndex = object.ZIndex
	HudKit.round(gloss, 0.5)
	local fade = Instance.new("UIGradient")
	fade.Rotation = 90
	fade.Transparency = NumberSequence.new(0.35, 1)
	fade.Parent = gloss
	return gradient, stroke
end

export type TextOptions = {
	colors: { Color3 }?,
	align: Enum.TextXAlignment?,
	max: number?,
	stroke: number?,
	rotation: number?,
}

-- Rounded display text with a dark outline; colors (if given) become a gradient fill.
function HudKit.text(
	parent: GuiObject,
	value: string,
	size: UDim2,
	position: UDim2,
	options: TextOptions?
): TextLabel
	local opts: TextOptions = options or {}
	local label = Instance.new("TextLabel")
	label.Name = "Label"
	label.BackgroundTransparency = 1
	label.Size = size
	label.Position = position
	label.FontFace = HudKit.font
	label.Text = value
	label.TextColor3 = HudKit.white
	label.TextXAlignment = opts.align or Enum.TextXAlignment.Center
	label.TextWrapped = true
	label.TextScaled = true
	label.ZIndex = parent.ZIndex + 1
	local limit = Instance.new("UITextSizeConstraint")
	limit.MaxTextSize = opts.max or 60
	limit.Parent = label
	local outline = Instance.new("UIStroke")
	outline.Color = HudKit.ink
	outline.Thickness = opts.stroke or 2.5
	outline.LineJoinMode = Enum.LineJoinMode.Round
	outline.Parent = label
	local colors = opts.colors
	if colors then
		local gradient = Instance.new("UIGradient")
		gradient.Color = Style.gradient(colors)
		gradient.Rotation = opts.rotation or 90
		gradient.Parent = label
	end
	label.Parent = parent
	return label
end

-- Square glyph centered inside a parent, sized as a fraction of the parent's height.
function HudKit.glyph(parent: GuiObject, name: string, fraction: number, tint: Color3?): Frame
	local icon = Glyphs.draw(
		parent,
		name,
		UDim2.fromScale(fraction, fraction),
		UDim2.fromScale(0.5, 0.5),
		tint
	)
	icon.AnchorPoint = Vector2.new(0.5, 0.5)
	return icon
end

-- Hover/press shine sweep, rounded to match a bubble's corners.
function HudKit.shine(object: GuiObject, radius: number)
	Motion.shine(object)
	local wash = object:FindFirstChild("Shine")
	if wash and wash:IsA("Frame") then
		HudKit.round(wash, radius)
	end
end

export type IconButton = { root: Frame, button: TextButton, caption: TextLabel }

-- A big full-colour icon (no plate) with a caption underneath, e.g. Settings and Teleport.
-- Hover/press pops it.
function HudKit.iconButton(
	parent: GuiObject,
	name: string,
	icon: string,
	caption: string,
	onClick: () -> ()
): IconButton
	local root = Gui.frame(parent, name, UDim2.fromScale(1, 0.5))
	local button = Style.button(root, UDim2.fromScale(1, 0.8), UDim2.fromScale(0.5, 0))
	button.Name = "Button"
	button.AnchorPoint = Vector2.new(0.5, 0)
	button.BackgroundTransparency = 1
	local art = Glyphs.draw(button, icon, UDim2.fromScale(1, 1), UDim2.fromScale(0.5, 0.5))
	art.AnchorPoint = Vector2.new(0.5, 0.5)
	Style.press(button, onClick)
	local label = HudKit.text(
		root,
		caption,
		UDim2.fromScale(1.3, 0.24),
		UDim2.fromScale(-0.15, 0.74),
		{ max = 30, stroke = 3 }
	)
	return { root = root, button = button, caption = label }
end

return HudKit
