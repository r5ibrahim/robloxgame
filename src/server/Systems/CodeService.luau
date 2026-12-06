--!strict
-- Redeems Shop codes. The client sends only the typed text; the server validates it, checks
-- the once-per-player counter and grants the reward from Config/Codes.
local Players = game:GetService("Players")
local Shared = game:GetService("ReplicatedStorage").Shared
local CodeRedeem = require(Shared.CodeRedeem)
local Codes = require(Shared.Config.Codes)
local Net = require(Shared.Net)
local StateService = require(script.Parent.StateService)

local CodeService = {}
local lastTry: { [Player]: number } = {}
local connections: { RBXScriptConnection } = {}

local messages = {
	invalid = "That code doesn't exist.",
	expired = "That code has expired.",
	used = "You already redeemed that code.",
}

local function reply(player: Player, ok: boolean, text: string)
	Net.event("CodeResult"):FireClient(player, { ok = ok, text = text })
	Net.event("Notify")
		:FireClient(player, { text = text, kind = if ok then "success" else "error" })
end

local function redeem(player: Player, input: unknown, ...: unknown)
	if select("#", ...) ~= 0 or player.Parent ~= Players then
		return
	end
	local now = os.clock()
	if now - (lastTry[player] or -math.huge) < Codes.REDEEM_INTERVAL then
		return
	end
	lastTry[player] = now
	local data = StateService.get(player)
	if not data then
		return
	end
	local outcome, entry = CodeRedeem.check(data, input, os.time())
	if outcome ~= "ok" or not entry then
		reply(player, false, messages[outcome] or messages.invalid)
		return
	end
	local granted = false
	StateService.mutate(player, function(profile)
		-- Re-check inside the transaction so two quick requests cannot both pay out.
		local again = CodeRedeem.check(profile, input, os.time())
		if again == "ok" then
			CodeRedeem.apply(profile, entry)
			granted = true
		end
	end)
	if granted then
		reply(player, true, string.format("Code redeemed! +%d Star Tokens", entry.reward.tokens))
	end
end

function CodeService.init()
	Net.setupServer()
end

function CodeService.start()
	table.insert(connections, Net.event("RedeemCode").OnServerEvent:Connect(redeem))
	table.insert(
		connections,
		Players.PlayerRemoving:Connect(function(player)
			lastTry[player] = nil
		end)
	)
	game:BindToClose(function()
		for _, connection in connections do
			connection:Disconnect()
		end
		table.clear(connections)
	end)
end

return CodeService
