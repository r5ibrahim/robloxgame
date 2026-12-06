--!strict
local Gui = require(script.Parent.Components.Gui)
local Style = require(script.Parent.Kit.Style)
local Glyphs = require(script.Parent.Kit.Glyphs)
local ClassStyle = require(script.Parent.ClassStyle)
local Theme = require(script.Parent.Theme)

export type Entry = {
	userId: number,
	name: string,
	classId: unknown,
	essence: string,
	ascensions: number?,
	playtime: number?, -- whole minutes
	isLocal: boolean,
}

local function playtimeText(minutes: number?): string
	if not minutes then
		return "-"
	elseif minutes < 60 then
		return string.format("%dm", minutes)
	elseif minutes < 24 * 60 then
		return string.format("%dh %dm", minutes // 60, minutes % 60)
	end
	return string.format("%dd %dh", minutes // (24 * 60), (minutes // 60) % 24)
end

local LeaderboardRows = {}
-- Panels stay coloured but let the world show through.
LeaderboardRows.FADE = 0.35

local function text(
	parent: Frame,
	value: string,
	x: number,
	width: number,
	align: Enum.TextXAlignment,
	size: number
): TextLabel
	return Style.text(parent, value, {
		size = UDim2.fromScale(width, 0.88),
		position = UDim2.fromScale(x, 0.06),
		align = align,
		textSize = size,
	})
end

function LeaderboardRows.headings(parent: Frame): TextLabel
	text(parent, "PLAYER", 0.12, 0.29, Enum.TextXAlignment.Left, 16)
	text(parent, "ESSENCE", 0.42, 0.18, Enum.TextXAlignment.Right, 16)
	text(parent, "PLAYTIME", 0.8, 0.18, Enum.TextXAlignment.Right, 16)
	return text(parent, "ASCENSIONS", 0.61, 0.18, Enum.TextXAlignment.Right, 16)
end

function LeaderboardRows.new(parent: Frame, order: number): (Frame, (Entry?) -> ())
	local root = Gui.frame(parent, "PlayerRow", UDim2.fromScale(1, 1))
	root.LayoutOrder = order
	root.Visible = false
	local fill, stroke = Gui.panelFace(root, Theme.line)
	root.BackgroundTransparency = LeaderboardRows.FADE
	local iconSlot =
		Gui.frame(root, "ClassIcon", UDim2.fromScale(0.092, 0.78), UDim2.fromScale(0.018, 0.11))
	local name = text(root, "", 0.12, 0.29, Enum.TextXAlignment.Left, 19)
	name.TextTruncate = Enum.TextTruncate.AtEnd
	local essence = text(root, "-", 0.42, 0.18, Enum.TextXAlignment.Right, 19)
	local ascensions = text(root, "-", 0.61, 0.18, Enum.TextXAlignment.Right, 19)
	local playtime = text(root, "-", 0.8, 0.18, Enum.TextXAlignment.Right, 19)
	local marker =
		Gui.frame(root, "LocalHighlight", UDim2.new(0, 3, 0.64, 0), UDim2.fromScale(0.009, 0.18))
	marker.BackgroundTransparency = 0
	local classId: string? = nil
	local highlighted: boolean? = nil
	return root,
		function(entry)
			root.Visible = entry ~= nil
			if not entry then
				return
			end
			name.Text = entry.name .. (if entry.isLocal then " (YOU)" else "")
			essence.Text = entry.essence
			ascensions.Text = if entry.ascensions then tostring(entry.ascensions) else "-"
			playtime.Text = playtimeText(entry.playtime)
			local class = ClassStyle.get(entry.classId)
			local changedClass = classId ~= class.id
			if changedClass then
				classId = class.id
				iconSlot:ClearAllChildren()
				Glyphs.draw(
					iconSlot,
					ClassStyle.motifs[class.id],
					UDim2.fromScale(1, 1),
					UDim2.fromScale(0, 0),
					Theme.readable(class.primary)
				)
			end
			if changedClass or highlighted ~= entry.isLocal then
				highlighted = entry.isLocal
				local tint = if entry.isLocal then 0.51 else 0.33
				fill.Color = ColorSequence.new(
					Theme.raised:Lerp(class.primary, tint),
					Theme.ink:Lerp(class.secondary, tint * 0.65)
				)
				stroke.Color = Theme.ink:Lerp(class.secondary, if entry.isLocal then 0.73 else 0.34)
				name.TextColor3 = Theme.readable(class.primary)
				marker.BackgroundColor3 = class.primary
				marker.Visible = entry.isLocal
			end
		end
end

return LeaderboardRows
