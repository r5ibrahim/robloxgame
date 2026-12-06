--!strict
-- Runs Effects/SkySwirls: rebuilt when Reduced Effects changes, stepped at 30 Hz.
local Workspace = game:GetService("Workspace")
local Shared = game:GetService("ReplicatedStorage").Shared
local Motion = require(Shared.Effects.Motion)
local SkySwirls = require(Shared.Effects.SkySwirls)

local StateController = require(script.Parent.StateController)

local SkyFx = {}

function SkyFx.init() end

function SkyFx.start()
	local owner = Instance.new("Folder")
	owner.Name = "SkySwirlsFx"
	owner.Parent = Workspace
	local scene: SkySwirls.Scene? = nil
	local builtReduced: boolean? = nil
	local last = os.clock()

	Motion.watch(owner, 30, function(now)
		local state = StateController.get()
		local reduced = state ~= nil and state.data.settings.reducedEffects
		if builtReduced ~= reduced then
			if scene then
				scene.anchor:Destroy()
			end
			scene = SkySwirls.build(owner, reduced)
			builtReduced = reduced
		end
		local camera = Workspace.CurrentCamera
		local active = scene
		if active and camera then
			SkySwirls.step(active, now, now - last, camera.CFrame.Position)
		end
		last = now
	end)
end

return SkyFx
