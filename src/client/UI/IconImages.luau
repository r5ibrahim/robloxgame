--!strict
-- Full-colour HUD icons. The art lives in scripts/icons/art.mjs; scripts/icons/build.mjs bakes
-- it into UI/IconData (zstd + base64 RGBA). Each icon is decoded once into an EditableImage
-- (needs "Allow Mesh / Image APIs" on live servers). When that is unavailable, Glyphs falls back
-- to its vector silhouettes.
local AssetService = game:GetService("AssetService")
local EncodingService = game:GetService("EncodingService")

local IconImages = {}
local folder = script.Parent:WaitForChild("IconData")
local MAX_BYTES = 512 * 512 * 4

-- Glyph key -> baked icon module name.
local names: { [string]: string } = {
	shop = "shop",
	runes = "runes",
	titles = "auras",
	auras = "auras",
	stats = "stats",
	tree = "tree",
	teleport = "teleport",
	settings = "settings",
	rays = "fx_rays",
}
for _, id in
	{
		"essence",
		"shards",
		"runeDust",
		"energy",
		"aether",
		"stardust",
		"moonstone",
		"nebulaGas",
		"cometShards",
		"solarFlux",
		"voidMatter",
		"starlight",
		"quasarCores",
	}
do
	names[id] = "currency_" .. id
end

local cache: { [string]: EditableImage } = {}
local failed: { [string]: boolean } = {}

local function decode(moduleName: string): EditableImage?
	local module = folder:FindFirstChild(moduleName)
	if not module or not module:IsA("ModuleScript") then
		return nil
	end
	local ok, image = pcall(function(): EditableImage?
		local loaded, packed = pcall(require, module)
		assert(loaded and type(packed) == "table", "Missing icon data")
		local width, height, data = packed.width, packed.height, packed.data
		assert(
			typeof(width) == "number" and typeof(height) == "number" and typeof(data) == "string",
			"Invalid icon data"
		)
		local zipped = EncodingService:Base64Decode(buffer.fromstring(data))
		local compression = Enum.CompressionAlgorithm.Zstd
		local length = EncodingService:GetDecompressedBufferSize(zipped, compression)
		assert(length == width * height * 4 and length <= MAX_BYTES, "Icon size mismatch")
		local pixels = EncodingService:DecompressBuffer(zipped, compression)
		local size = Vector2.new(width, height)
		local editable = AssetService:CreateEditableImage({ Size = size })
		if not editable then
			return nil
		end
		editable:WritePixelsBuffer(Vector2.zero, size, pixels)
		return editable
	end)
	return if ok then image else nil
end

-- The decoded image for a glyph key, or nil when there is no baked art (or no EditableImage).
function IconImages.get(key: string): EditableImage?
	local moduleName = names[key]
	if not moduleName then
		return nil
	end
	local cached = cache[moduleName]
	if cached or failed[moduleName] then
		return cached
	end
	local decoded = decode(moduleName)
	if decoded then
		cache[moduleName] = decoded
	else
		failed[moduleName] = true
	end
	return decoded
end

function IconImages.has(key: string): boolean
	return names[key] ~= nil
end

-- Fills a parent with the icon; returns the label, or nil if it could not be drawn.
function IconImages.label(parent: Instance, key: string): ImageLabel?
	local image = IconImages.get(key)
	if not image then
		return nil
	end
	local label = Instance.new("ImageLabel")
	label.Name = "BakedIcon"
	label.BackgroundTransparency = 1
	label.Size = UDim2.fromScale(1, 1)
	label.ScaleType = Enum.ScaleType.Fit
	label.ImageContent = Content.fromObject(image)
	label.Parent = parent
	return label
end

return IconImages
