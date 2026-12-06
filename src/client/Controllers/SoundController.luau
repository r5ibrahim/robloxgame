--!strict
-- Sound effects for game events: title roll reels and reveals (huge for rare ones), rune
-- opens, purchases, prestige resets, unlocks, toasts and errors. Ids live in Config/Assets.
local Players = game:GetService("Players")
local Shared = game:GetService("ReplicatedStorage").Shared
local Config = require(Shared.Config)
local Net = require(Shared.Net)

local UI = script.Parent.Parent.UI
local Scope = require(UI.Scope)
local Session = require(UI.RollSession)
local Sfx = require(UI.Sfx)
local Theme = require(UI.Theme)

type Notification = { text: string, kind: string, titleAnnouncement: unknown? }
type Opened = { altar: string, counts: { [string]: number } }

-- Titles at or above these odds (1 in N) get the bigger reveal sounds.
local TITLE_BIG_ODDS = 10_000
local RUNE_RARE_ODDS = 500
local RUNE_HUGE_ODDS = 5_000

local runeChance: { [string]: number } = {}
for _, rune in Config.Runes do
	runeChance[rune.id] = rune.chance
end

local SoundController = {}

local function huge()
	Sfx.play("rollBig")
	Sfx.play("rollBigTail")
end

function SoundController.init() end

function SoundController.start()
	local player = Players.LocalPlayer
	local scope = Scope.new(player:WaitForChild("PlayerGui"))
	Sfx.preload()

	-- Title rolls: a tick per reel step, a riser while a cinematic builds, then the reveal.
	scope.add(Session.ticked:Connect(function(auto: boolean)
		Sfx.play("rollTick", if auto then 0.6 else 1, nil, 0.08)
	end))
	scope.add(Session.cinematic:Connect(function(_result: Session.Result, build: number)
		-- Slow the 1.1 s riser down so it fills most of the build-up.
		Sfx.play("rollBuild", 1, math.clamp(1.1 / math.max(build, 0.1), 0.45, 1))
	end))
	scope.add(Session.revealed:Connect(function(result: Session.Result)
		local def = Theme.titles[result.titleId]
		local odds = if def then def.chance else 1
		if odds >= Theme.titleCinematicOdds then
			huge()
		elseif odds >= TITLE_BIG_ODDS then
			Sfx.play("rareMythic")
			Sfx.play("rollReveal")
		else
			Sfx.play("rollReveal", 1, nil, 0.05)
		end
	end))

	scope.add(Net.event("RunesOpened").OnClientEvent:Connect(function(batch: Opened)
		local rarest = 0
		for id, amount in batch.counts do
			if amount > 0 then
				rarest = math.max(rarest, runeChance[id] or 0)
			end
		end
		if rarest >= RUNE_HUGE_ODDS then
			huge()
		elseif rarest >= RUNE_RARE_ODDS then
			-- Rarer runes ring a little higher.
			Sfx.play("runeRare", 1, 1 + math.min(0.3, math.log10(rarest / RUNE_RARE_ODDS) * 0.3))
		end
	end))

	scope.add(Net.event("UpgradeBought").OnClientEvent:Connect(function()
		Sfx.play("upgrade", 1, nil, 0.06)
	end))
	scope.add(Net.event("TreeNodeBought").OnClientEvent:Connect(function()
		Sfx.play("treeBuy", 1, nil, 0.05)
	end))
	scope.add(Net.event("Rebirthed").OnClientEvent:Connect(function()
		Sfx.play("rebirth")
	end))
	scope.add(Net.event("Ascended").OnClientEvent:Connect(function()
		Sfx.play("ascend")
		Sfx.play("ascendTail")
	end))
	scope.add(Net.event("Transcended").OnClientEvent:Connect(function()
		Sfx.play("ascend", 1, 0.85)
		huge()
	end))
	scope.add(Net.event("ZoneUnlocked").OnClientEvent:Connect(function()
		Sfx.play("zone")
	end))
	scope.add(
		Net.event("ClassChanged").OnClientEvent:Connect(function(_id: string, unlockedNew: boolean)
			if unlockedNew then
				huge()
			else
				Sfx.play("whoosh")
			end
		end)
	)
	scope.add(Net.event("Notify").OnClientEvent:Connect(function(payload: Notification)
		if payload.titleAnnouncement then
			-- Someone else in the server rolled something huge.
			Sfx.play("rareRadiant", 0.8)
		elseif payload.kind == "error" then
			Sfx.play("deny")
		elseif payload.kind == "success" or payload.kind == "rare" then
			Sfx.play("success")
		end
	end))
	scope.add(Net.event("EssenceCollected").OnClientEvent:Connect(function(ids: { number })
		Sfx.play("pickup", math.min(1.5, 0.8 + #ids * 0.1), nil, 0.12)
	end))
	scope.add(Net.event("ActivityGain").OnClientEvent:Connect(function()
		Sfx.play("pickup", 0.8, 1.15, 0.1)
	end))
end

return SoundController
