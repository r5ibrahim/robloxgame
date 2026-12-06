--!strict
local Modules = require("./SharedModules")
local B = Modules.BigNum
local Goals = Modules.GoalTracker
local Schema = Modules.ProfileSchema
local Stats = Modules.Stats

local data = Schema.new(0)
local function pick()
	return Goals.pick(data, Stats.compute(data, 0))
end

-- New player: Runes are unlocked but never opened.
local goal = pick()
assert(goal and goal.key == "new:runes", "fresh profile points at runes")

-- Once tried, the banner moves on to upgrades: nothing affordable -> next Essence upgrade.
data.runesOpenedTotal = 1
goal = pick()
assert(goal and goal.kind == "next", "broke player sees the next upgrade")
assert(goal.progress == 0)

-- Enough Essence -> cheapest affordable upgrade.
data.currencies.essence = B.new(1000)
goal = pick()
assert(goal and goal.kind == "buy" and goal.cost and B.lte(goal.cost, B.new(1000)))

-- Aura Shrine unlocked and never rolled -> NEW UNLOCK wins over buying.
data.zones.aura_shrine = true
goal = pick()
assert(goal and goal.key == "new:aura")
data.titleRolls = 3
goal = pick()
assert(goal and goal.kind == "buy")

-- A second class unlocked but still on the default -> pick a class.
data.classes.demon = true
goal = pick()
assert(goal and goal.key == "new:class" and goal.route == "classes")
data.classId = "demon"
goal = pick()
assert(goal and goal.kind == "buy")

-- Everything maxed -> no goal.
for _, def in Modules.Config.Upgrades do
	data.upgrades[def.id] = def.maxLevel
end
assert(pick() == nil, "maxed profile has no goal")

print("GoalTracker spec passed")
