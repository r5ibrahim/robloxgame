--!strict
-- The Shop's CODES tab: a text box, a REDEEM button and a status line. Only the typed text is
-- sent (RedeemCode); the server decides the result and replies on CodeResult.
local Shared = game:GetService("ReplicatedStorage").Shared
local Net = require(Shared.Net)
local Codes = require(Shared.Config.Codes)
local Gui = require(script.Parent.Components.Gui)
local Cards = require(script.Parent.ShopCards)
local Art = require(script.Parent.ShopArt)
local Scope = require(script.Parent.Scope)
local Theme = require(script.Parent.Theme)

local ShopCodes = {}
local GREEN = Color3.fromRGB(110, 249, 89)
local RED = Color3.fromRGB(255, 110, 120)

function ShopCodes.build(content: Frame): (ScrollingFrame, nil, (number, boolean) -> ())
	local scroll = Gui.scroll(content, UDim2.fromScale(1, 1), UDim2.fromScale(0, 0))
	scroll.Name = "Codes"
	scroll.AutomaticCanvasSize = Enum.AutomaticSize.None
	local card =
		Gui.frame(scroll, "CodeCard", UDim2.fromScale(0.62, 0.62), UDim2.fromScale(0.5, 0.08))
	card.AnchorPoint = Vector2.new(0.5, 0)
	Cards.round(card, 22)
	Cards.fill(card, Color3.fromRGB(58, 36, 112), Color3.fromRGB(28, 16, 60))
	Gui.stroke(card, Color3.fromRGB(176, 128, 255), 3, 0.1)

	local mark = Art.mark(card, "token", UDim2.fromScale(0.12, 0.2))
	mark.Position = UDim2.fromScale(0.44, 0.06)
	Gui.aspect(mark, 1)
	Cards.label(card, "CODES", UDim2.fromScale(0.8, 0.13), UDim2.fromScale(0.1, 0.27), 44, true)
	Cards.label(
		card,
		"Type a code to claim free rewards!",
		UDim2.fromScale(0.8, 0.08),
		UDim2.fromScale(0.1, 0.41),
		22
	)

	local field = Gui.frame(card, "Field", UDim2.fromScale(0.6, 0.15), UDim2.fromScale(0.07, 0.56))
	Cards.round(field, 14)
	Cards.fill(field, Color3.fromRGB(18, 10, 40), Color3.fromRGB(30, 18, 62))
	local fieldEdge = Gui.stroke(field, Color3.fromRGB(150, 110, 240), 2, 0.2)
	local box = Instance.new("TextBox")
	box.Name = "CodeInput"
	box.BackgroundTransparency = 1
	box.Size = UDim2.fromScale(0.92, 0.8)
	box.Position = UDim2.fromScale(0.04, 0.1)
	box.FontFace = Font.fromEnum(Enum.Font.FredokaOne)
	box.PlaceholderText = "Enter code..."
	box.PlaceholderColor3 = Color3.fromRGB(150, 130, 200)
	box.Text = ""
	box.TextColor3 = Cards.white
	box.TextScaled = true
	box.ClearTextOnFocus = false
	box.TextXAlignment = Enum.TextXAlignment.Left
	local limit = Instance.new("UITextSizeConstraint")
	limit.MaxTextSize = 30
	limit.Parent = box
	box.Parent = field

	local status =
		Cards.label(card, "", UDim2.fromScale(0.86, 0.09), UDim2.fromScale(0.07, 0.78), 22)
	local scope = Scope.new(scroll)
	-- One request at a time (the server rate-limits and may drop extras); if no answer
	-- comes back, the status resets so the player can try again.
	local waiting: thread? = nil
	local function redeem()
		local text = box.Text
		if text == "" or waiting then
			return
		end
		Net.event("RedeemCode"):FireServer(string.sub(text, 1, Codes.MAX_LENGTH * 2))
		status.Text = "Checking..."
		status.TextColor3 = Cards.mute
		waiting = task.delay(Codes.REDEEM_INTERVAL + 1.5, function()
			waiting = nil
			status.Text = "No answer, try again."
			status.TextColor3 = RED
		end)
	end
	scope.onDestroy(function()
		if waiting then
			task.cancel(waiting)
		end
	end)
	local button =
		Cards.button(card, UDim2.fromScale(0.23, 0.15), UDim2.fromScale(0.7, 0.56), redeem)
	button.Name = "Redeem"
	Cards.fill(button, Color3.fromRGB(150, 255, 120), Color3.fromRGB(40, 190, 70))
	Gui.stroke(button, Color3.fromRGB(20, 80, 30), 2, 0.1)
	Cards.label(button, "REDEEM", UDim2.fromScale(0.9, 0.7), UDim2.fromScale(0.05, 0.15), 26, true)
	scope.add(box.FocusLost:Connect(function(enter)
		if enter then
			redeem()
		end
	end))
	scope.add(box.Focused:Connect(function()
		fieldEdge.Color = Color3.fromRGB(255, 220, 120)
	end))
	scope.add(box.FocusLost:Connect(function()
		fieldEdge.Color = Color3.fromRGB(150, 110, 240)
	end))
	scope.add(
		Net.event("CodeResult").OnClientEvent
			:Connect(function(result: { ok: boolean, text: string })
				status.Text = result.text
				status.TextColor3 = if result.ok then GREEN else RED
				if result.ok then
					box.Text = ""
				end
				if not Theme.reduced() then
					local pop = card:FindFirstChildOfClass("UIScale") or Gui.scale(card)
					pop.Scale = 1.04
					Theme.tween(pop, Theme.pop, { Scale = 1 })
				end
			end)
	)

	return scroll,
		nil,
		function(width: number, compact: boolean)
			card.Size = UDim2.fromOffset(
				math.round(math.min(width * (if compact then 0.98 else 0.62), 620)),
				math.round(math.min(width * (if compact then 0.98 else 0.62), 620) * 0.55)
			)
		end
end

return ShopCodes
