--!strict
-- Arbres, rochers, buissons et fleurs : uniquement quand les modèles sont importés.

local Build = require(script.Parent.Build)
local Meshes = require(script.Parent.Meshes)
local Layout = require(script.Parent.Logic.Layout)

local TRUNKS: { [string]: { height: number, diameter: number } } = {
	tree_round = { height = 5, diameter = 1.6 },
	tree_pine = { height = 5, diameter = 1.4 },
}

local Decor = {}

-- frame : repère des positions de `items`, au niveau du sol.
function Decor.place(parent: Instance, frame: CFrame, items: { Layout.Decor })
	for _, item in items do
		if not Meshes.has(item.model) then
			continue
		end
		local origin = frame * CFrame.new(item.x, 0, item.z) * CFrame.Angles(0, math.rad(item.yaw), 0)
		local small = item.model == "flower_patch" or item.model == "bush"
		Meshes.place(parent, item.model, origin, { castShadow = not small })
		local trunk = TRUNKS[item.model]
		if trunk then
			local cf = origin * CFrame.new(0, trunk.height / 2, 0)
			Build.invisible(Build.cylinder(parent, cf, trunk.height, trunk.diameter, Color3.new()))
		end
	end
end

return Decor
