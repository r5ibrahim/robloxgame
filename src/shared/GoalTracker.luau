--!strict
-- Picks the one goal the HUD banner shows under the prestige progress: a newly unlocked
-- feature the player has not tried yet, else an upgrade they can afford right now, else the
-- next upgrade to save for. Pure (no Roblox services) so it can be unit-tested.
local Config = require(script.Parent.Config)
local Formulas = require(script.Parent.Formulas)
local Types = require(script.Parent.Types)
local BigNum = require(script.Parent.Util.BigNum)

export type Kind = "new" | "buy" | "next"
export type Goal = {
	key: string, -- stable id; the banner pops when it changes
	kind: Kind,
	text: string,
	icon: string, -- Kit glyph name
	route: string?, -- Navigation route opened when the banner is clicked
	currency: Types.CurrencyId?,
	cost: Types.BigNum?,
	progress: number?, -- 0..1 toward cost, for "next"
}

local GoalTracker = {}

local DEFAULT_CLASS = Config.Classes[1].id
local SHARDS: Types.CurrencyId = "shards"
-- Boards that also need their zone (the others are gated by owning their currency).
local boardZones: { [string]: string } = {
	rune = "rune_sanctum",
	energy = "storm_spire",
	transcend = "rift",
}

local freeZones: { [string]: boolean } = {}
for _, zone in Config.Zones do
	if zone.requirement.kind == "free" then
		freeZones[zone.id] = true
	end
end

local function zoneOpen(data: Types.PlayerData, id: string): boolean
	return data.zones[id] == true or freeZones[id] == true
end

local function boughtOnBoard(data: Types.PlayerData, board: Types.UpgradeBoardId): boolean
	for _, def in Config.Upgrades do
		if def.board == board and (data.upgrades[def.id] or 0) > 0 then
			return true
		end
	end
	return false
end

local function otherClassUnlocked(data: Types.PlayerData): boolean
	for id, unlocked in data.classes do
		if unlocked and id ~= DEFAULT_CLASS then
			return true
		end
	end
	return false
end

-- Features that stay pinned as "NEW UNLOCK" until the player uses them once.
local function newUnlock(data: Types.PlayerData, stats: Types.DerivedStats): Goal?
	if stats.canTranscend and data.transcendences == 0 then
		return {
			key = "new:transcend",
			kind = "new",
			text = "You can Transcend at the Rift!",
			icon = "sparkle",
		}
	elseif stats.canAscend and data.ascensions == 0 then
		return {
			key = "new:ascend",
			kind = "new",
			text = "You can Ascend for a permanent boost!",
			icon = "sparkle",
			route = "ascension",
		}
	elseif stats.rebirthCount > 0 and data.rebirthsLifetime == 0 then
		return {
			key = "new:rebirth",
			kind = "new",
			text = "You can Rebirth for Rebirth Points!",
			icon = "sparkle",
			route = "rebirth",
		}
	elseif zoneOpen(data, "aura_shrine") and data.titleRolls == 0 then
		return {
			key = "new:aura",
			kind = "new",
			text = "Roll for an Aura at the Aura Shrine!",
			icon = "titles",
			route = "titles",
		}
	elseif otherClassUnlocked(data) and data.classId == DEFAULT_CLASS then
		return {
			key = "new:class",
			kind = "new",
			text = "New Class unlocked! Pick your Class!",
			icon = "classes",
			route = "classes",
		}
	elseif
		BigNum.gt(data.currencies[SHARDS], BigNum.zero()) and not boughtOnBoard(data, "ascension")
	then
		return {
			key = "new:rebirthUpgrades",
			kind = "new",
			text = "Spend Rebirth Points on Rebirth Upgrades!",
			icon = "tree",
			route = "rebirthUpgrades",
		}
	elseif zoneOpen(data, "rune_sanctum") and data.runesOpenedTotal == 0 then
		return {
			key = "new:runes",
			kind = "new",
			text = "Open Runes at the Rune Sanctum!",
			icon = "runes",
			route = "runes",
		}
	end
	return nil
end

local function boardOpen(data: Types.PlayerData, def: Types.UpgradeDef): boolean
	local zone = boardZones[def.board]
	return zone == nil or zoneOpen(data, zone)
end

function GoalTracker.pick(data: Types.PlayerData, stats: Types.DerivedStats): Goal?
	local unlock = newUnlock(data, stats)
	if unlock then
		return unlock
	end

	-- Cheapest upgrade the player can afford now; otherwise the cheapest Essence upgrade left.
	local best: Types.UpgradeDef? = nil
	local bestCost: Types.BigNum? = nil
	local next: Types.UpgradeDef? = nil
	local nextCost: Types.BigNum? = nil
	for _, def in Config.Upgrades do
		local level = data.upgrades[def.id] or 0
		if level >= def.maxLevel or not boardOpen(data, def) then
			continue
		end
		local cost = Formulas.upgradeCost(def, level)
		local balance = data.currencies[def.currency]
		if BigNum.gte(balance, cost) then
			if bestCost == nil or BigNum.lt(cost, bestCost) then
				best, bestCost = def, cost
			end
		elseif def.board == "essence" and (nextCost == nil or BigNum.lt(cost, nextCost)) then
			next, nextCost = def, cost
		end
	end
	if best and bestCost then
		return {
			key = "buy:" .. best.id,
			kind = "buy",
			text = best.name,
			icon = best.currency :: string,
			route = if best.board == "ascension" then "rebirthUpgrades" else nil,
			currency = best.currency,
			cost = bestCost,
		}
	elseif next and nextCost then
		local balance = data.currencies[next.currency]
		local ratio = BigNum.toNumber(BigNum.div(balance, nextCost))
		return {
			key = "next:" .. next.id,
			kind = "next",
			text = next.name,
			icon = next.currency :: string,
			currency = next.currency,
			cost = nextCost,
			progress = math.clamp(if ratio == ratio then ratio else 0, 0, 1),
		}
	end
	return nil
end

return GoalTracker
