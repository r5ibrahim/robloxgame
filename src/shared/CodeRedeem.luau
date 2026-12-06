--!strict
-- Pure code-redemption rules shared by CodeService (server) and its tests.
local Codes = require(script.Parent.Config.Codes)
local Types = require(script.Parent.Types)

export type Outcome = "ok" | "invalid" | "expired" | "used"

local CodeRedeem = {}
local byCode: { [string]: Codes.Code } = {}
for _, entry in Codes.list do
	byCode[string.upper(entry.code)] = entry
end

-- Trimmed, upper-case code text, or nil for anything that is not a short plain string.
function CodeRedeem.normalize(input: unknown): string?
	if type(input) ~= "string" or #input > Codes.MAX_LENGTH * 2 then
		return nil
	end
	local text = string.upper((string.gsub(input, "^%s+", ""):gsub("%s+$", "")))
	if text == "" or #text > Codes.MAX_LENGTH or not string.match(text, "^[%w_]+$") then
		return nil
	end
	return text
end

function CodeRedeem.counterKey(code: string): string
	return "code_" .. code
end

-- Decides what redeeming `input` would do; does not change data.
function CodeRedeem.check(
	data: Types.PlayerData,
	input: unknown,
	now: number
): (Outcome, Codes.Code?)
	local text = CodeRedeem.normalize(input)
	local entry = if text then byCode[text] else nil
	if not text or not entry then
		return "invalid", nil
	end
	local expiresAt = entry.expiresAt
	if expiresAt and now >= expiresAt then
		return "expired", entry
	end
	if data.counters[CodeRedeem.counterKey(text)] == 1 then
		return "used", entry
	end
	return "ok", entry
end

-- Grants the reward and marks the code used. Call only after check() returned "ok".
function CodeRedeem.apply(data: Types.PlayerData, entry: Codes.Code)
	data.tokens += entry.reward.tokens
	data.counters[CodeRedeem.counterKey(string.upper(entry.code))] = 1
end

return CodeRedeem
