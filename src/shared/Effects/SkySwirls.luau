--!strict
-- Big slow-spinning galaxies, vortices and nebula glows overhead. They ride on one anchor
-- that follows the camera, so they always read as distant sky. Client-only.
local Textures = require(script.Parent.Textures)

local SkySwirls = {}

type Swirl = { image: ImageLabel, spin: number, pulse: number, base: number }
export type Scene = { anchor: Part, swirls: { Swirl } }

-- direction (unit-ish, normalised below), size in studs, texture, colour, spin deg/s
type Spec = {
	direction: Vector3,
	size: number,
	texture: Textures.Key,
	color: Color3,
	spin: number,
	transparency: number,
}

local DISTANCE = 520
local PURPLE = Color3.fromRGB(190, 110, 255)
local CYAN = Color3.fromRGB(90, 230, 255)
local PINK = Color3.fromRGB(255, 120, 215)
local GOLD = Color3.fromRGB(255, 215, 130)

local specs: { Spec } = {
	{
		direction = Vector3.new(0.2, 1, 0.1),
		size = 420,
		texture = "galaxy",
		color = PURPLE,
		spin = 2.2,
		transparency = 0.25,
	},
	{
		direction = Vector3.new(-0.9, 0.75, 0.4),
		size = 300,
		texture = "galaxy",
		color = CYAN,
		spin = -3,
		transparency = 0.3,
	},
	{
		direction = Vector3.new(0.8, 0.65, -0.7),
		size = 260,
		texture = "vortex",
		color = PINK,
		spin = 5,
		transparency = 0.35,
	},
	{
		direction = Vector3.new(0.6, 0.9, 0.9),
		size = 230,
		texture = "galaxy",
		color = GOLD,
		spin = 3.5,
		transparency = 0.35,
	},
	{
		direction = Vector3.new(-0.5, 0.8, -1),
		size = 340,
		texture = "nebula",
		color = PURPLE,
		spin = 0.8,
		transparency = 0.45,
	},
	{
		direction = Vector3.new(1, 0.55, 0.2),
		size = 360,
		texture = "nebula",
		color = CYAN,
		spin = -0.6,
		transparency = 0.5,
	},
	{
		direction = Vector3.new(-1, 0.6, -0.2),
		size = 200,
		texture = "vortex",
		color = CYAN,
		spin = -6,
		transparency = 0.35,
	},
	{
		direction = Vector3.new(0.1, 0.7, -1),
		size = 240,
		texture = "galaxy",
		color = PINK,
		spin = -2.5,
		transparency = 0.3,
	},
	{
		direction = Vector3.new(-0.3, 0.6, 1),
		size = 280,
		texture = "nebula",
		color = PINK,
		spin = 0.7,
		transparency = 0.5,
	},
	{
		direction = Vector3.new(0.5, 1, -0.4),
		size = 170,
		texture = "vortex",
		color = PURPLE,
		spin = 7,
		transparency = 0.4,
	},
}

function SkySwirls.build(parent: Instance, reduced: boolean): Scene
	local anchor = Instance.new("Part")
	anchor.Name = "SkySwirls"
	anchor.Anchored = true
	anchor.CanCollide = false
	anchor.CanQuery = false
	anchor.CanTouch = false
	anchor.CastShadow = false
	anchor.Transparency = 1
	anchor.Size = Vector3.one
	anchor.Parent = parent

	local scene: Scene = { anchor = anchor, swirls = {} }
	for index, spec in specs do
		if reduced and index % 2 == 0 then
			continue
		end
		local attachment = Instance.new("Attachment")
		attachment.Position = spec.direction.Unit * DISTANCE
		attachment.Parent = anchor
		local board = Instance.new("BillboardGui")
		board.Size = UDim2.fromScale(spec.size, spec.size)
		board.LightInfluence = 0
		board.MaxDistance = math.huge
		board.Adornee = attachment
		board.ResetOnSpawn = false
		local image = Instance.new("ImageLabel")
		image.BackgroundTransparency = 1
		image.Size = UDim2.fromScale(1, 1)
		image.ImageColor3 = spec.color
		image.ImageTransparency = spec.transparency
		image.Rotation = index * 37
		Textures.bind(image, spec.texture)
		image.Parent = board
		board.Parent = attachment
		table.insert(
			scene.swirls,
			{ image = image, spin = spec.spin, pulse = index * 1.7, base = spec.transparency }
		)
	end
	return scene
end

-- Follow the camera and turn the swirls. No allocations besides the one CFrame.
function SkySwirls.step(scene: Scene, time: number, dt: number, cameraPosition: Vector3)
	scene.anchor.CFrame = CFrame.new(cameraPosition)
	for _, swirl in scene.swirls do
		swirl.image.Rotation = (swirl.image.Rotation + swirl.spin * dt) % 360
		swirl.image.ImageTransparency =
			math.clamp(swirl.base + math.sin(time * 0.35 + swirl.pulse) * 0.08, 0, 1)
	end
end

return SkySwirls
