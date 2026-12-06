--!strict
-- Redeemable codes (typed in the Shop's CODES tab). Codes are matched case-insensitively and
-- each can be redeemed once per player (saved as counters["code_<CODE>"] = 1). Add new codes
-- here; set expiresAt (Unix seconds) to retire one.
export type Reward = { tokens: number }
export type Code = { code: string, reward: Reward, expiresAt: number? }

local list: { Code } = {
	{ code = "RELEASE", reward = { tokens = 25 } },
}

return {
	list = list,
	MAX_LENGTH = 24,
	REDEEM_INTERVAL = 1.5, -- seconds between attempts per player
}
