--!strict
-- Essence drop rarities. Rolled by the server per drop; the client only draws them.
-- odds = 1 in N chance per drop (checked rarest first). valueMult multiplies that drop's payout.
-- scale multiplies the essence model size (Common is already enlarged for readability).

export type Rarity = {
	index: number,
	name: string,
	odds: number,
	valueMult: number,
	scale: number,
	color: Color3,
}

local list: { Rarity } = {
	{
		index = 1,
		name = "Common",
		odds = 1,
		valueMult = 1,
		scale = 1.3,
		color = Color3.fromRGB(255, 255, 255),
	},
	{
		index = 2,
		name = "Shiny",
		odds = 25,
		valueMult = 5,
		scale = 1.65,
		color = Color3.fromRGB(110, 235, 255),
	},
	{
		index = 3,
		name = "Radiant",
		odds = 250,
		valueMult = 25,
		scale = 2,
		color = Color3.fromRGB(255, 205, 70),
	},
	{
		index = 4,
		name = "Mythic",
		odds = 2500,
		valueMult = 150,
		scale = 2.5,
		color = Color3.fromRGB(235, 90, 255),
	},
}

local EssenceRarities = { list = table.freeze(list) }

-- `roll` is a uniform number in [0, 1).
function EssenceRarities.pick(roll: number): number
	local cumulative = 0
	for index = #list, 2, -1 do
		cumulative += 1 / list[index].odds
		if roll < cumulative then
			return index
		end
	end
	return 1
end

function EssenceRarities.get(index: number?): Rarity
	return list[index or 1] or list[1]
end

return table.freeze(EssenceRarities)
