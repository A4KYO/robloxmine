--!nocheck
-- Tests des modules purs : `lune run tests/run.luau`
local fs = require("@lune/fs")
local luau = require("@lune/luau")
local process = require("@lune/process")
local roblox = require("@lune/roblox")

-- Faux arbre Roblox à partir des dossiers de src/
local function node(name, parent, path)
	local self = { Name = name, Parent = parent, path = path, children = {} }
	return setmetatable(self, {
		__index = function(_, key)
			return rawget(self, "children")[key]
		end,
	})
end

local function scan(folder, path)
	for _, entry in fs.readDir(path) do
		local full = path .. "/" .. entry
		if fs.isDir(full) then
			local child = node(entry, folder, nil)
			rawget(folder, "children")[entry] = child
			scan(child, full)
		else
			local name = string.match(entry, "^(.-)%.luau$")
			if name then
				rawget(folder, "children")[name] = node(name, folder, full)
			end
		end
	end
end

local root = process.cwd:gsub("/$", "")
local replicated = node("ReplicatedStorage", nil, nil)
local server = node("ServerScriptService", nil, nil)
scan(replicated, root .. "/src/ReplicatedStorage")
scan(server, root .. "/src/ServerScriptService")

local cache = {}
local function load(module)
	local path = rawget(module, "path")
	if not cache[path] then
		cache[path] = luau.load(fs.readFile(path), {
			debugName = path,
			environment = {
				script = module,
				require = load,
				game = {
					GetService = function(_, service)
						assert(service == "ReplicatedStorage", "service interdit dans un module pur : " .. service)
						return replicated
					end,
				},
				Vector3 = roblox.Vector3,
				CFrame = roblox.CFrame,
				Color3 = roblox.Color3,
				Enum = roblox.Enum,
				Instance = roblox.Instance,
			},
		})()
	end
	return cache[path]
end

local Vector3 = roblox.Vector3
local Animals = load(replicated.Config.Animals)
local Balance = load(replicated.Config.Balance)
local Zones = load(replicated.Config.Zones)
local Motion = load(replicated.Shared.Motion)
local Logic = server.Game.Logic
local Gain = load(Logic.Gain)
local Chain = load(Logic.Chain)
local Wander = load(Logic.Wander)
local Layout = load(Logic.Layout)
local Flight = load(Logic.Flight)
local SaveData = load(server.Game.SaveData)

local failures, total = 0, 0
local function test(name, fn)
	total += 1
	local ok, message = pcall(fn)
	if not ok then
		failures += 1
		print("ÉCHEC " .. name .. " : " .. tostring(message))
	end
end
local function eq(a, b, label)
	if a ~= b then
		error(`{label or "valeur"} : attendu {b}, obtenu {a}`, 2)
	end
end
local function near(a, b, label)
	if math.abs(a - b) > 1e-3 then
		error(`{label or "valeur"} : attendu {b}, obtenu {a}`, 2)
	end
end

local function seeded(seed)
	local state = seed
	return function()
		state = (state * 48271) % 2147483647
		return state / 2147483647
	end
end

test("Aim : horloge réelle, recharge et valeurs truquées", function()
	local Aim = load(Logic.Aim)
	local now = 1798030000.25 -- GetServerTimeNow dépasse le milliard
	local context = { now = now, rootPosition = Vector3.zero, lastFiredAt = now - 1, cooldown = 0.5 }
	local origin, way = Vector3.new(0, 1.5, 0), Vector3.new(0, 0, 1)
	assert(Aim.check(origin, way, now - 0.05, context), "un tir normal doit passer")
	eq(Aim.check(origin, way, 0 / 0, context), nil)
	eq(Aim.check(origin, way, math.huge, context), nil)
	eq(Aim.check(origin, way * 3, now, context), nil)
	eq(Aim.check(Vector3.new(500, 0, 0), way, now, context), nil)
	context.lastFiredAt = now - 0.1
	eq(Aim.check(origin, way, now, context), nil)
end)

test("Motion", function()
	local leg = { from = Vector3.new(0, 0, 0), to = Vector3.new(10, 0, 0), t0 = 0, t1 = 2 }
	near(Motion.position(leg, 1).X, 5)
	near(Motion.position(leg, 9).X, 10)
	near(Motion.position(leg, -1).X, 0)
	near(Motion.segmentSphere(Vector3.zero, Vector3.new(10, 0, 0), Vector3.new(5, 0, 0), 1), 0.4)
	eq(Motion.segmentSphere(Vector3.zero, Vector3.new(10, 0, 0), Vector3.new(5, 3, 0), 1), nil)
	eq(#Motion.directions("triple", Vector3.zAxis, 9), 3)
	eq(#Motion.directions("simple", Vector3.zAxis, 9), 1)
	eq(Motion.canPossess(0, 1), true)
	eq(Motion.canPossess(1, 3), false)
end)

test("Formules", function()
	local F = Balance.Formulas
	eq(F.upgradeCost("portee", 0), 40)
	eq(F.upgradeCost("portee", 1), 68)
	eq(F.upgradeCost("coeur", 3), nil)
	eq(F.upgradeCost("inconnu", 0), nil)
	near(F.ghostRange(0, 2), 190)
	near(F.ghostSpeed(10), 216)
	near(F.bodyTime("souris", 1, 0, 0, 0), 12)
	near(F.bodyTime("souris", 100, 0, 0, 0), 5)
	near(F.bodyTime("ours", 1, 0, 1, 0), 8.4)
	near(F.bodyTime("ours", 1, 0, 20, 5), 1.5)
	near(F.bodyTime("dragon", 9, 1, 3, 9), 20.6)
	near(F.chainMultiplier(3), 1.24)
end)

test("Gain", function()
	local base = { value = 100, variant = "normal", chain = 1, repeated = false, albumBonus = 1, crownBonus = 1 }
	local function with(changes)
		local input = table.clone(base)
		for key, value in changes do
			input[key] = value
		end
		return Gain.possession(input)
	end
	eq(with({}), 100)
	eq(with({ variant = "dore" }), 300)
	eq(with({ chain = 2 }), 112)
	eq(with({ repeated = true }), 35)
	eq(with({ crownBonus = 1.5 }), 150)
	eq(with({ albumBonus = 1.1 }), 110)
	eq(with({ value = 0 }), 1, "minimum")
	eq(Gain.swap(3), 45)
	near(Gain.albumBonus({ ["souris:normal"] = 4, ["lapin:dore"] = 1 }), 1.04)
end)

test("Règles de série", function()
	eq(Chain.onMiss(1, false), "coeur")
	eq(Chain.onMiss(0, false), "rate")
	eq(Chain.onMiss(3, true), "temps", "le temps ne consomme pas de cœur")
	eq(Chain.canSwap(true, true, false), true)
	eq(Chain.canSwap(true, true, true), false)
	eq(Chain.canSwap(false, true, false), false)
	eq(Chain.canSwap(true, false, false), false)
	near(Chain.luck({}, false), 1)
	near(Chain.luck({ 2, 4 }, false), 1.45)
	near(Chain.luck({ 0 }, true), Balance.Values.MOON_LUCK)
end)

test("SaveData avec des déchets", function()
	for _, garbage in { false, 12, "abc", { souls = "x", upgrades = 4, album = "y" } } do
		local p = SaveData.sanitize(garbage)
		eq(p.souls, 0)
		eq(p.upgrades.coeur, 0)
		eq(next(p.album), nil)
	end
	local p = SaveData.sanitize({
		souls = 0 / 0,
		bestChain = -5,
		runs = math.huge,
		upgrades = { coeur = 99, portee = 2.9, pirate = 5 },
		album = { ["souris:dore"] = 2, ["licorne:normal"] = 1, ["souris:x"] = 1, [3] = 1, ["lapin:normal"] = -1 },
		Lock = {},
	})
	eq(p.souls, 0)
	eq(p.bestChain, 0)
	eq(p.runs, 1e12)
	eq(p.upgrades.coeur, 3)
	eq(p.upgrades.portee, 2)
	eq(p.upgrades.pirate, nil)
	eq(p.album["souris:dore"], 2)
	local keys = 0
	for _ in p.album do
		keys += 1
	end
	eq(keys, 1)
	eq(SaveData.sanitize(SaveData.serialize(p)).album["souris:dore"], 2)
	eq(SaveData.sanitize(nil).souls, 0)
end)

local function obstaclesList(spots)
	local list = {}
	for _, spot in spots do
		table.insert(list, { x = spot.x, z = spot.z, radius = spot.radius })
	end
	return list
end

test("Décor", function()
	local spots = Layout.obstacles(seeded(4207))
	eq(#spots, Layout.PER_ZONE * #Zones.List)
	for _, spot in spots do
		assert(math.abs(spot.x) - spot.radius >= Layout.LANE - 1e-6, "couloir central occupé")
		assert(math.abs(spot.x) < Zones.HALF_WIDTH)
	end
end)

test("Trajets continus et dans la zone", function()
	local rng = seeded(7)
	local obstacles = obstaclesList(Layout.obstacles(seeded(4207)))
	for _, zone in Zones.List do
		local from = Wander.spawnPoint(rng, zone, 0, obstacles)
		local now = 0
		local leg = { from = from, to = from, t0 = 0, t1 = 0 }
		for i = 1, 300 do
			-- parfois un trajet est interrompu (gel) au milieu
			now = if i % 7 == 0 then (leg.t0 + leg.t1) / 2 else leg.t1 + 0.5
			local here = Motion.position(leg, now)
			if i % 7 == 0 then
				leg = Wander.stopLeg(leg, now)
				assert((leg.from - here).Magnitude < 1e-3 and leg.from == leg.to, "gel discontinu")
			end
			leg = Wander.nextLeg(rng, zone, here, 10, now, obstacles)
			assert((Motion.position(leg, now) - here).Magnitude < 1e-3, "saut entre deux trajets")
			assert(leg.to.Z >= zone.z0 and leg.to.Z <= zone.z1, "hors zone")
			assert(math.abs(leg.to.X) <= Zones.HALF_WIDTH, "hors couloir")
		end
	end
end)

test("Variantes", function()
	local rng = seeded(3)
	local rare = 0
	for _ = 1, 20000 do
		if Wander.rollVariant(rng, 1) ~= "normal" then
			rare += 1
		end
		assert(Wander.rollRare(rng) ~= "normal")
	end
	assert(rare > 1100 and rare < 1800, "taux de rares : " .. rare)
end)

test("Vol du fantôme", function()
	local function fly(kind, raycast, spheres, direction)
		local ghost = { position = Vector3.zero, direction = direction or Vector3.zAxis, travelled = 0, bounced = false, alive = true }
		local params = { kind = kind, speed = 100, range = 60, radius = 1, raycast = raycast }
		while ghost.alive do
			local hit = Flight.step(ghost, 1 / 60, params, spheres)
			if hit then
				return hit, ghost
			end
		end
		return nil, ghost
	end
	local function none()
		return nil, nil
	end
	-- mur à Z = 10.5 (hors des multiples du pas)
	local function wall(a, delta)
		if a.Z < 10.5 and a.Z + delta.Z >= 10.5 then
			return (10.5 - a.Z) / delta.Z, -Vector3.zAxis
		end
		return nil, nil
	end
	local behind = { { center = Vector3.new(0, 0, 30), radius = 3, allowed = true } }
	assert(fly("simple", none, behind))
	eq((fly("simple", wall, behind)), nil, "le décor arrête")
	assert(fly("perce", wall, behind), "perce ignore le décor")
	local back = { { center = Vector3.new(0, 0, -20), radius = 3, allowed = true } }
	assert(fly("rebond", wall, back), "rebond revient")
	local side = { { center = Vector3.new(12, 0, 40), radius = 2, allowed = true } }
	eq((fly("simple", none, side)), nil)
	assert(fly("guide", none, side), "guide tourne vers la cible")
	local _, ghost = fly("simple", none, {})
	near(ghost.travelled, 60)
end)

-- Monte-Carlo : depuis un animal de rang t, un animal de rang t + 1 est-il à portée
-- (marche pendant la moitié du temps restant + portée du tir) ?
test("Chaque rang mène au suivant", function()
	local rng = seeded(11)
	local obstacles = obstaclesList(Layout.obstacles(seeded(4207)))
	local hits, tries = {}, {}
	for _ = 1, 400 do
		local herd = {}
		for _, zone in Zones.List do
			for _, species in Animals.List do
				for _ = 1, zone.herd[species.id] or 0 do
					table.insert(herd, { species = species, position = Wander.spawnPoint(rng, zone, species.altitude, obstacles) })
				end
			end
		end
		for tier = 0, 6 do
			local starts = {}
			if tier == 0 then
				starts = { { position = Zones.SPAWN, speed = 20, range = 1, time = 12 } }
			else
				for _, animal in herd do
					if animal.species.tier == tier then
						local s = animal.species
						table.insert(starts, {
							position = animal.position,
							speed = s.walkSpeed,
							range = s.range,
							time = Balance.Formulas.bodyTime(s.id, tier, 0, 0, 0),
						})
					end
				end
			end
			assert(#starts > 0, "aucun animal de rang " .. tier)
			local start = starts[math.floor(rng() * #starts) + 1]
			local reach = start.speed * start.time * 0.5 + Balance.Formulas.ghostRange(0, start.range)
			tries[tier] = (tries[tier] or 0) + 1
			for _, animal in herd do
				local offset = animal.position - start.position
				if animal.species.tier == tier + 1 and Vector3.new(offset.X, 0, offset.Z).Magnitude <= reach then
					hits[tier] = (hits[tier] or 0) + 1
					break
				end
			end
		end
	end
	local rates = {}
	for tier = 0, 6 do
		rates[tier] = (hits[tier] or 0) / tries[tier]
		print(`  rang {tier} -> {tier + 1} : {math.floor(rates[tier] * 100)} %`)
	end
	for tier = 0, 6 do
		assert(rates[tier] >= 0.6, `rang {tier} -> {tier + 1} trop rarement possible`)
	end
end)

test("Petits décors et nuages", function()
	local Dressing = load(Logic.Dressing)
	local spots = Layout.obstacles(seeded(4207))
	local items = Dressing.place(seeded(911), spots)
	eq(#items, Dressing.PER_ZONE * #Zones.List, "nombre de décors")
	local zones = {}
	for _, zone in Zones.List do
		zones[zone.id] = zone
	end
	for i, item in items do
		local zone = zones[item.zone]
		assert(math.abs(item.x) - item.radius >= 10, "trop près de l'axe")
		assert(math.abs(item.x) + item.radius <= Zones.HALF_WIDTH, "hors couloir")
		assert(item.z - item.radius >= zone.z0 and item.z + item.radius <= zone.z1, "hors zone")
		for _, spot in spots do
			local d = math.sqrt((spot.x - item.x) ^ 2 + (spot.z - item.z) ^ 2)
			assert(d >= spot.radius + item.radius, "dans un obstacle")
		end
		for j = 1, i - 1 do
			local d = math.sqrt((items[j].x - item.x) ^ 2 + (items[j].z - item.z) ^ 2)
			assert(d >= items[j].radius + item.radius, "décors superposés")
		end
	end
	local again = Dressing.place(seeded(911), spots)
	eq(again[20].x, items[20].x, "placement déterministe")
	local clouds = Dressing.clouds(seeded(5), -80, 1020)
	eq(#clouds, Dressing.CLOUDS)
	for _, cloud in clouds do
		assert(cloud.y >= 80 and cloud.z >= -80 and cloud.z <= 1020, "nuage hors limites")
	end
end)

test("MeshModels avec un faux manifeste", function()
	local MeshModels = load(replicated.Shared.MeshModels)
	local folder = roblox.Instance.new("Folder")
	local function spec(name, size, offset)
		return { name = name, bone = "body", size = size, offset = offset, color = roblox.Color3.new(1, 0, 0), material = roblox.Enum.Material.Wood }
	end
	local manifest = {
		caisse = {
			bones = { body = { pivot = Vector3.zero } },
			parts = {
				spec("caisse__body__bois", Vector3.new(2, 4, 2), Vector3.new(0, 2, 0)),
				spec("caisse__body__lueur", Vector3.new(1, 1, 1), Vector3.new(1, 3, -1)),
			},
		},
	}
	MeshModels.setSource(manifest, folder)
	eq(MeshModels.has("caisse"), false, "maillages absents")
	eq(MeshModels.has("inconnu"), false)
	for _, part in manifest.caisse.parts do
		local mesh = roblox.Instance.new("MeshPart")
		mesh.Name = part.name
		mesh.Parent = folder
	end
	eq(MeshModels.has("caisse"), true)
	eq(MeshModels.isEye("caisse__body__lueur"), true)
	eq(MeshModels.isEye("caisse__head__eclat"), true)
	eq(MeshModels.blinks("souris__head__lueur", "head"), true)
	eq(MeshModels.blinks("fantome__body__eclat", "body"), true)
	eq(MeshModels.blinks("dragon__legFL__lueur", "legFL"), false)
	eq(MeshModels.blinks("dragon__body__lueur", "body"), false)
	eq(MeshModels.blinks("souris__head__peint", "head"), false)
	eq(MeshModels.isEye("caisse__body__bois"), false)
	local copy = MeshModels.clone(manifest.caisse.parts[1], Vector3.new(2, 1, 3))
	eq(copy.Size, Vector3.new(4, 4, 6))
	eq(copy.CanCollide, false)
	eq(copy.CanQuery, false)
	eq(copy.CanTouch, false)
	eq(copy.Material, roblox.Enum.Material.Wood)
	local placed = MeshModels.placement(manifest.caisse.parts[2], Vector3.one * 2)
	eq(placed.Position, Vector3.new(2, 6, -2))
	near(placed.LookVector.Z, -1) -- l'import ne tourne pas les maillages
	local low, high = MeshModels.bounds("caisse")
	eq(low, Vector3.new(-1, 0, -1.5))
	eq(high, Vector3.new(1.5, 4, 1))
end)

test("Cadrage des vignettes 3D : la boîte tient dans la vue", function()
	local Framing = load(node("Framing", nil, root .. "/src/StarterPlayerScripts/Ui/Framing.luau"))
	local points = {}
	Framing.corners(Vector3.new(1, 5, -2), Vector3.new(2, 8, 3), points)
	local target, distance = Framing.fit(points, 28, 12, 25)
	local right, up, forward = Framing.basis(28, 12)
	local slope = math.tan(math.rad(25) / 2)
	local widest = 0
	for _, point in points do
		local rel = point - target
		local depth = distance + rel:Dot(forward)
		widest = math.max(widest, math.abs(rel:Dot(right)) / (depth * slope), math.abs(rel:Dot(up)) / (depth * slope))
	end
	near(widest, 1) -- ni coupé, ni trop loin
	assert(forward.Z > 0, "la caméra regarde la façade (-Z)")
end)

print(`{total - failures}/{total} tests réussis`)
process.exit(if failures > 0 then 1 else 0)
