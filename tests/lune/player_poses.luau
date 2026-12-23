-- L'angle final du bras est celui demandé, quel que soit le type d'articulation.
-- Lancer depuis la racine du dépôt : lune run tests/lune/player_poses.luau
local roblox = require("@lune/roblox")
local fs = require("@lune/fs")
local luau = require("@lune/luau")
local CFrame, Vector3 = roblox.CFrame, roblox.Vector3

local path = "src/StarterPlayerScripts/AbyssModules/PlayerPoses.luau"
local listeners = {}
local function signal()
	return {
		Connect = function(_, callback)
			table.insert(listeners, callback)
			return { Disconnect = function() table.remove(listeners, table.find(listeners, callback)) end }
		end,
	}
end
local quiet = { Connect = function() return { Disconnect = function() end } end }
local env = {
	CFrame = CFrame, Vector3 = Vector3,
	game = { GetService = function() return { PreSimulation = signal() } end },
	workspace = { UseFixedSimulation = false },
}
local PlayerPoses = luau.load(luau.compile(fs.readFile(path)), { environment = env, injectGlobals = true, codegenEnabled = false })()
local function step(dt)
	for _, callback in table.clone(listeners) do
		callback(dt)
	end
end

local function joint(class, c0, c1)
	local j = { C0 = c0, C1 = c1, Attachment0 = { CFrame = c0 }, Transform = CFrame.identity, IsKinematic = false }
	function j:IsA(name) return name == class end
	return j
end

-- Personnage avec une seule épaule : `holder` porte l'articulation `name`.
local function character(holder, name, j)
	local humanoid = { Health = 100, Died = quiet }
	local part = { FindFirstChild = function(_, n) return if n == name then j else nil end }
	return {
		Parent = true, AncestryChanged = quiet,
		FindFirstChild = function(_, n) return if n == holder then part else nil end,
		FindFirstChildOfClass = function() return humanoid end,
	}
end

local function near(a, b, label)
	for _, axis in { "XVector", "YVector", "ZVector" } do
		assert((a[axis] - b[axis]).Magnitude < 1e-4, `{label} : {axis} {a[axis]} au lieu de {b[axis]}`)
	end
end

local R6_C0 = CFrame.new(1, 0.5, 0) * CFrame.Angles(0, math.pi / 2, 0) -- « Right Shoulder »
local R6_C1 = CFrame.new(-0.5, 0.5, 0) * CFrame.Angles(0, math.pi / 2, 0)
local R15_C0, R15_C1 = CFrame.new(1, 0.5, 0), CFrame.new(-0.5, 0.5, 0)
local TURNED = CFrame.new(1, 0.5, 0) * CFrame.Angles(0.3, -0.7, 0.2) -- attache orientée quelconque

local rigs = {
	{ "R15 Motor6D", "RightUpperArm", "RightShoulder", "Motor6D", R15_C0, R15_C1 },
	{ "R15 AnimationConstraint", "RightUpperArm", "RightShoulder", "AnimationConstraint", R15_C0, R15_C1 },
	{ "AnimationConstraint orientée", "RightUpperArm", "RightShoulder", "AnimationConstraint", TURNED, TURNED - TURNED.Position },
	{ "R6 Motor6D", "Torso", "Right Shoulder", "Motor6D", R6_C0, R6_C1 },
}

local asked = { { 150, -30, 40 }, { 172, 0, 0 }, { 162, 0, 8 }, { 45, 55, -20 } }
for _, rig in rigs do
	local label, holder, name, class, c0, c1 = table.unpack(rig)
	-- Repos : orientation du bras par rapport au torse quand Transform est l'identité.
	local rest = (c0 * c1:Inverse()).Rotation
	local function arm(j)
		return (c0 * j.Transform * c1:Inverse()).Rotation
	end
	for _, angles in asked do
		local turn = CFrame.fromEulerAnglesYXZ(math.rad(angles[1]), math.rad(angles[2]), math.rad(angles[3]))
		local j = joint(class, c0, c1)
		local body = character(holder, name, j)
		local pose = { rShoulder = angles }
		PlayerPoses.play(body, { { at = 0.5, ease = "linear", pose = pose }, { at = 1, pose = pose } }, 1)
		step(0.6)
		near(arm(j), turn * rest, `{label}, repos`)
		if class == "AnimationConstraint" then
			assert(j.IsKinematic, label .. " : doit suivre Transform exactement")
		end
		-- Image sans Animator (ou ralenti) : le décalage ne s'empile pas.
		step(0.05)
		near(arm(j), turn * rest, `{label}, sans réécriture`)
		-- L'Animator réécrit la marche : on se compose avec, sans la remplacer.
		local walk = CFrame.Angles(0.4, 0.1, -0.2)
		j.Transform = walk
		step(0.05)
		near(j.Transform, PlayerPoses.offset(c0.Rotation, angles) * walk, `{label}, marche`)
		near(arm(j), (c0 * PlayerPoses.offset(c0.Rotation, angles) * walk * c1:Inverse()).Rotation, `{label}, marche (bras)`)
		-- Arrêt à l'impact : la pose tient alors que l'Animator continue d'écrire.
		PlayerPoses.freeze(body, 0.1)
		j.Transform = CFrame.identity
		step(0.05)
		near(arm(j), turn * rest, `{label}, figé`)
		PlayerPoses.stop(body)
		near(j.Transform, CFrame.identity, `{label}, arrêt`)
		assert(j.IsKinematic == false and #listeners == 0, label .. " : état non rendu")
		assert(j.C0 == c0 and j.Attachment0.CFrame == c0, label .. " : C0 ou attache modifié")
	end
	-- Lisible : bras levé de 172° autour de X, mesuré entre le bras au repos et le bras posé.
	local j = joint(class, c0, c1)
	local body = character(holder, name, j)
	PlayerPoses.play(body, { { at = 1, pose = { rShoulder = { 172, 0, 0 } } } }, 1)
	step(0.999999)
	local down = rest:Inverse() * Vector3.new(0, -1, 0)
	local measured = math.deg(math.acos(math.clamp((arm(j) * down):Dot(Vector3.new(0, -1, 0)), -1, 1)))
	assert(math.abs(measured - 172) < 0.1, `{label} : {measured}°`)
	print(`{label} : {math.floor(measured + 0.5)}°`)
	PlayerPoses.stop(body)
end
print("poses du joueur ok")
