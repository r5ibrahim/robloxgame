--!strict
-- One place to play game sound effects (ids and volumes in Config/Assets Audio.Sfx).
-- Each name has one template Sound; SoundService:PlayLocalSound lets plays overlap.
local SoundService = game:GetService("SoundService")
local Assets = require(game:GetService("ReplicatedStorage").Shared.Config.Assets)

export type Name = string
type Entry = Assets.SfxEntry

local Sfx = {}
local entries: { [string]: Entry } = Assets.Audio.Sfx
local templates: { [string]: Sound } = {}
local lastPlayed: { [string]: number } = {}
local random = Random.new()
local group: SoundGroup? = nil
local folder: Folder? = nil
local enabled = true

local function template(name: string, entry: Entry): Sound
	local existing = templates[name]
	if existing then
		return existing
	end
	if not folder then
		local soundGroup = Instance.new("SoundGroup")
		soundGroup.Name = "GameSfx"
		soundGroup.Volume = 1
		soundGroup.Parent = SoundService
		group = soundGroup
		local created = Instance.new("Folder")
		created.Name = "GameSfxTemplates"
		created.Parent = SoundService
		folder = created
	end
	local sound = Instance.new("Sound")
	sound.Name = name
	sound.SoundId = entry.id
	sound.Volume = entry.volume
	sound.SoundGroup = group
	sound.Parent = folder
	templates[name] = sound
	return sound
end

-- Load every sound up front so the first rare roll isn't silent.
function Sfx.preload()
	for name, entry in entries do
		template(name, entry)
	end
end

function Sfx.setEnabled(value: boolean)
	enabled = value
end

-- volume and pitch scale the configured values; jitter adds random pitch variation.
function Sfx.play(name: Name, volume: number?, pitch: number?, jitter: number?)
	local entry = entries[name]
	if not enabled or not entry then
		return
	end
	local now = os.clock()
	if now - (lastPlayed[name] or -math.huge) < entry.cooldown then
		return
	end
	lastPlayed[name] = now
	local sound = template(name, entry)
	sound.Volume = entry.volume * (volume or 1)
	local spread = jitter or 0
	sound.PlaybackSpeed = (entry.pitch or 1)
		* (pitch or 1)
		* (1 + (if spread > 0 then random:NextNumber(-spread, spread) else 0))
	SoundService:PlayLocalSound(sound)
end

return Sfx
