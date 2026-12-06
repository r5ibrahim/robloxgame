--!strict
-- Glow, sparkles and a light pillar for rare essence drops, plus the pickup celebration.
local Debris = game:GetService("Debris")
local TweenService = game:GetService("TweenService")

local EssenceRarities = require(script.Parent.Parent.Config.EssenceRarities)
local Fx = require(script.Parent.Primitives)
local Textures = require(script.Parent.Textures)

local EssenceRarity = {}

local PILLAR_HEIGHT = 16
local MAX_POPUPS = 6
local popups = 0

-- Adds the rare look to a spawned essence. Everything hangs off attachments on `core`,
-- so it follows the essence's bobbing and is destroyed with it.
function EssenceRarity.decorate(core: BasePart, index: number?, reduced: boolean)
	local rarity = EssenceRarities.get(index)
	if rarity.index <= 1 then
		return
	end
	local tint = ColorSequence.new(Fx.white, rarity.color)
	Fx.light(core, rarity.color, 6 + rarity.index * 3, 1 + rarity.index * 0.5)
	if reduced then
		return
	end

	local center = Fx.attach(core, Vector3.zero)
	center.Name = "RarityGlow"
	local sparkles = Fx.particles(
		center,
		Fx.spark,
		tint,
		4 + rarity.index * 3,
		NumberRange.new(0.6, 1.1),
		NumberRange.new(1.2, 2.6),
		NumberSequence.new(0.35 + rarity.index * 0.08, 0)
	)
	sparkles.SpreadAngle = Vector2.new(180, 180)
	sparkles.Drag = 2
	Textures.bind(sparkles, "star")

	local halo = Fx.particles(
		center,
		Fx.soft,
		ColorSequence.new(rarity.color),
		2,
		NumberRange.new(0.9),
		NumberRange.new(0),
		NumberSequence.new(1.6 + rarity.index * 0.5, 2.4 + rarity.index * 0.6)
	)
	halo.LockedToPart = true
	halo.Transparency = NumberSequence.new(0.84, 1)
	halo.LightEmission = 1

	if rarity.index >= 3 then
		local top = Fx.attach(core, Vector3.new(0, PILLAR_HEIGHT, 0))
		local pillar = Fx.beam(
			center,
			top,
			ColorSequence.new(rarity.color, Fx.white),
			0.9 + rarity.index * 0.25,
			0.1
		)
		pillar.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.25),
			NumberSequenceKeypoint.new(1, 1),
		})
		pillar.Name = "RarityPillar"
		Textures.bind(pillar, "ray")
	end
end

-- Burst plus floating "SHINY x5" text where a rare essence was picked up.
function EssenceRarity.celebrate(
	parent: Instance,
	position: Vector3,
	index: number?,
	reduced: boolean
)
	local rarity = EssenceRarities.get(index)
	if rarity.index <= 1 then
		return
	end
	local pivot = Fx.pivot("RarityCatch", CFrame.new(position), parent)
	local burst = Fx.particles(
		pivot,
		Fx.spark,
		ColorSequence.new(Fx.white, rarity.color),
		0,
		NumberRange.new(0.35, 0.7),
		NumberRange.new(6, 16),
		NumberSequence.new(0.5 + rarity.index * 0.1, 0)
	)
	burst.SpreadAngle = Vector2.new(180, 180)
	burst.Drag = 3
	burst:Emit(if reduced then 6 else 14 + rarity.index * 8)
	Debris:AddItem(pivot, 1.6)

	if popups >= MAX_POPUPS then
		return
	end
	popups += 1
	local board = Instance.new("BillboardGui")
	board.Name = "RarityPopup"
	board.Size = UDim2.fromScale(4 + rarity.index, 1.4 + rarity.index * 0.25)
	board.StudsOffsetWorldSpace = Vector3.new(0, 2.5, 0)
	board.AlwaysOnTop = true
	board.LightInfluence = 0
	board.Adornee = pivot
	local label = Instance.new("TextLabel")
	label.BackgroundTransparency = 1
	label.Size = UDim2.fromScale(1, 1)
	label.Font = Enum.Font.FredokaOne
	label.TextScaled = true
	label.Text = string.format("%s x%d", string.upper(rarity.name), rarity.valueMult)
	label.TextColor3 = rarity.color
	label.TextStrokeTransparency = 0.15
	label.TextStrokeColor3 = Color3.fromRGB(20, 10, 35)
	label.Parent = board
	board.Parent = pivot
	board.Destroying:Once(function()
		popups -= 1
	end)
	local info = TweenInfo.new(1.4, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	TweenService:Create(board, info, { StudsOffsetWorldSpace = Vector3.new(0, 7, 0) }):Play()
	TweenService:Create(label, info, { TextTransparency = 1, TextStrokeTransparency = 1 }):Play()
end

return EssenceRarity
