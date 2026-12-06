--!strict
-- First-steps guide for new players: a step card at the top of the screen, a glowing beam
-- from the character to the next goal, and a bouncing arrow over it. Progress is read from
-- the replicated profile (nothing new is saved); it hides for good after the first Rebirth
-- or any Ascension, and the player can close it for the session.
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local Shared = game:GetService("ReplicatedStorage").Shared
local BigNum = require(Shared.Util.BigNum)
local Motion = require(Shared.Effects.Motion)
local Textures = require(Shared.Effects.Textures)
local Types = require(Shared.Types)

local StateController = require(script.Parent.StateController)
local UI = script.Parent.Parent.UI
local Gui = require(UI.Components.Gui)
local Scope = require(UI.Scope)
local Sfx = require(UI.Sfx)
local WorldContext = require(UI.WorldContext)

type Step = {
	title: string,
	text: string,
	folder: string,
	target: string,
	done: (Types.PlayerData) -> boolean,
	progress: ((Types.PlayerData) -> string)?,
}

local PURPLE = Color3.fromRGB(176, 104, 255)
local CYAN = Color3.fromRGB(84, 228, 255)
local INK = Color3.fromRGB(16, 10, 30)
local FIRST_ESSENCE = BigNum.new(40)

local function upgradeLevels(data: Types.PlayerData): number
	local total = 0
	for _, level in data.upgrades do
		total += level
	end
	return total
end

local steps: { Step } = {
	{
		title = "Collect Essence",
		text = "Walk through the glowing field to scoop up Essence.",
		folder = "Fields",
		target = "pale_field",
		done = function(data)
			return BigNum.gte(data.essenceLifetime, FIRST_ESSENCE)
		end,
	},
	{
		title = "Buy an Upgrade",
		text = "Spend Essence on the Essence Upgrades board.",
		folder = "Boards",
		target = "EssenceUpgrades",
		done = function(data)
			return upgradeLevels(data) >= 3
		end,
		progress = function(data)
			return string.format("%d/3 upgrades", math.min(3, upgradeLevels(data)))
		end,
	},
	{
		title = "Open Runes",
		text = "Stand in the Rune Sanctum circle to roll Runes for boosts.",
		folder = "RuneAltars",
		target = "starter",
		done = function(data)
			return data.runesOpenedTotal >= 10
		end,
		progress = function(data)
			return string.format("%d/10 runes", math.min(10, data.runesOpenedTotal))
		end,
	},
	{
		title = "Rebirth",
		text = "Grow your Essence, then Rebirth at the board for a permanent boost.",
		folder = "Boards",
		target = "Rebirth",
		done = function(data)
			return data.rebirthsLifetime > 0
		end,
	},
}

local Guide = {}

local function finished(data: Types.PlayerData): boolean
	return data.ascensions > 0 or data.rebirthsLifetime > 0
end

local function currentStep(data: Types.PlayerData): number?
	for index, step in steps do
		if not step.done(data) then
			return index
		end
	end
	return nil
end

local function buildCard(root: Frame, close: () -> ())
	local card = Gui.frame(root, "GuideCard", UDim2.fromScale(0.26, 0.1), UDim2.fromOffset(10, 10))
	-- Top left, where the HUD is empty.
	card.AnchorPoint = Vector2.new(0, 0)
	card.BackgroundColor3 = INK
	card.BackgroundTransparency = 0.12
	Gui.aspect(card, 4.6)
	Gui.corner(card, 14)
	local stroke = Gui.stroke(card, CYAN, 2)
	local gradient = Instance.new("UIGradient")
	gradient.Color = ColorSequence.new(PURPLE, CYAN)
	gradient.Parent = stroke

	local function label(name: string, size: UDim2, position: UDim2, color: Color3): TextLabel
		local text = Instance.new("TextLabel")
		text.Name = name
		text.BackgroundTransparency = 1
		text.Size = size
		text.Position = position
		text.Font = Enum.Font.FredokaOne
		text.TextColor3 = color
		text.TextXAlignment = Enum.TextXAlignment.Left
		text.TextWrapped = true
		text.TextScaled = true
		text.Parent = card
		return text
	end
	local header = label("Header", UDim2.fromScale(0.78, 0.36), UDim2.fromScale(0.05, 0.08), CYAN)
	local body = label(
		"Body",
		UDim2.fromScale(0.9, 0.3),
		UDim2.fromScale(0.05, 0.46),
		Color3.fromRGB(235, 228, 255)
	)
	local progress =
		label("Progress", UDim2.fromScale(0.4, 0.2), UDim2.fromScale(0.05, 0.77), PURPLE)

	local closeButton = Instance.new("TextButton")
	closeButton.Name = "Close"
	closeButton.Size = UDim2.fromScale(0.09, 0.32)
	closeButton.Position = UDim2.fromScale(0.89, 0.08)
	closeButton.BackgroundColor3 = Color3.fromRGB(60, 40, 90)
	closeButton.Font = Enum.Font.FredokaOne
	closeButton.Text = "X"
	closeButton.TextScaled = true
	closeButton.TextColor3 = Color3.new(1, 1, 1)
	closeButton.Parent = card
	Gui.corner(closeButton, 8)
	closeButton.Activated:Connect(close)
	return card, header, body, progress, gradient
end

local function buildPointer(owner: Folder)
	local arrow = Instance.new("Part")
	arrow.Name = "GuideArrow"
	arrow.Anchored = true
	arrow.CanCollide = false
	arrow.CanQuery = false
	arrow.CanTouch = false
	arrow.Transparency = 1
	arrow.Size = Vector3.one
	arrow.Parent = owner

	local board = Instance.new("BillboardGui")
	board.Size = UDim2.fromScale(5, 5)
	board.AlwaysOnTop = true
	board.LightInfluence = 0
	board.MaxDistance = math.huge
	board.Parent = arrow
	local glyph = Instance.new("TextLabel")
	glyph.BackgroundTransparency = 1
	glyph.Size = UDim2.fromScale(1, 1)
	glyph.Font = Enum.Font.FredokaOne
	glyph.Text = "▼"
	glyph.TextScaled = true
	glyph.TextColor3 = CYAN
	glyph.TextStrokeColor3 = INK
	glyph.TextStrokeTransparency = 0
	glyph.Parent = board

	local finish = Instance.new("Attachment")
	finish.Parent = arrow
	local start = Instance.new("Attachment")
	local beam = Instance.new("Beam")
	beam.Attachment0 = start
	beam.Attachment1 = finish
	beam.Color = ColorSequence.new(CYAN, PURPLE)
	beam.Width0 = 1.2
	beam.Width1 = 1.2
	beam.FaceCamera = true
	beam.LightEmission = 1
	beam.LightInfluence = 0
	beam.TextureMode = Enum.TextureMode.Static
	beam.TextureLength = 4
	beam.TextureSpeed = 1.6
	beam.Segments = 20
	beam.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.1, 0.35),
		NumberSequenceKeypoint.new(0.9, 0.35),
		NumberSequenceKeypoint.new(1, 1),
	})
	Textures.bind(beam, "ray")
	beam.Parent = arrow
	return arrow, start, beam, glyph
end

function Guide.init() end

function Guide.start()
	local player = Players.LocalPlayer
	local playerGui = player:WaitForChild("PlayerGui") :: PlayerGui
	local screen, root = Gui.screen(playerGui, "FirstStepsGuide", 9)
	local scope = Scope.new(screen)
	local owner = Instance.new("Folder")
	owner.Name = "GuideWorld"
	owner.Parent = workspace
	local dismissed = false
	local card, header, body, progress, gradient = buildCard(root, function()
		dismissed = true
	end)
	local arrow, start, beam, glyph = buildPointer(owner)
	local shown: number? = nil
	scope.onDestroy(function()
		Motion.unwatch(owner)
		owner:Destroy()
		start:Destroy()
	end)

	Motion.watch(owner, 30, function(now)
		local state = StateController.get()
		local index = if state
				and not dismissed
				and not finished(state.data)
			then currentStep(state.data)
			else nil
		local step = if index then steps[index] else nil
		local folder = if step then WorldContext.folder(step.folder) else nil
		local anchor = if step and folder then folder:FindFirstChild(step.target) else nil
		local character = player.Character
		local rootPart = if character then character:FindFirstChild("HumanoidRootPart") else nil

		screen.Enabled = step ~= nil
		-- The HUD goal banner shares this spot and hides while the guide shows.
		if playerGui:GetAttribute("GuideVisible") ~= screen.Enabled then
			playerGui:SetAttribute("GuideVisible", screen.Enabled)
		end
		if index ~= shown then
			if shown ~= nil and (index == nil or index > shown) and not dismissed then
				Sfx.play("success")
			end
			shown = index
			if step and index and state then
				header.Text =
					string.format("STEP %d/%d  ·  %s", index, #steps, string.upper(step.title))
				body.Text = step.text
				-- Pop the card on each new step.
				card.Position = UDim2.fromOffset(-40, 10)
				TweenService:Create(
					card,
					TweenInfo.new(0.45, Enum.EasingStyle.Back),
					{ Position = UDim2.fromOffset(10, 10) }
				):Play()
			end
		end
		if step and state then
			local text = if step.progress then step.progress(state.data) else ""
			if progress.Text ~= text then
				progress.Text = text
			end
		end
		gradient.Rotation = (now * 60) % 360

		local goal: Vector3? = nil
		if anchor and anchor:IsA("BasePart") then
			goal = anchor.Position + Vector3.yAxis * (anchor.Size.Y * 0.5)
		elseif anchor and anchor:IsA("Model") then
			local pivot, size = anchor:GetBoundingBox()
			goal = pivot.Position + Vector3.yAxis * (size.Y * 0.5)
		end
		local visible = goal ~= nil and rootPart ~= nil and rootPart:IsA("BasePart")
		beam.Enabled = visible and not Motion.isReduced()
		glyph.Visible = visible
		if goal and visible then
			arrow.CFrame = CFrame.new(goal + Vector3.yAxis * (6 + math.sin(now * 4) * 1.2))
			if start.Parent ~= rootPart then
				start.Parent = rootPart
			end
		end
	end)
end

return Guide
