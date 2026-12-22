--!strict
-- Géométrie du monde en nombres purs (testable hors Roblox). Plan horizontal (x, z).

local Layout = {}

Layout.GroundY = 100 -- dessus de tous les sols
Layout.VoidY = 60

Layout.MineRadius = 64
Layout.SellSize = 14
Layout.ZoneDistance = 42
Layout.ZoneRadius = 15
Layout.ZoneStartAngle = 90

Layout.IslandCount = 6
Layout.IslandDistance = 132
Layout.IslandWidth = 92 -- axe x local
Layout.IslandDepth = 84 -- axe z local (-z vers la mine)
Layout.BridgeWidth = 10
Layout.ArchZ = -40

export type Rect = { x: number, z: number, w: number, d: number }

-- Coordonnées locales à l'île.
Layout.Spawn = { x = 0, z = 24, w = 8, d = 8 } :: Rect
Layout.Collector = { x = 0, z = -8, w = 9, d = 9 } :: Rect
Layout.Button = { x = 11, z = 9, w = 6, d = 6 } :: Rect
Layout.Path = { x = 0, z = 0, w = 10, d = 84 } :: Rect
Layout.PlotSize = 12

-- Décor des îles (repère local) et du bord de la mine (repère du monde). r = emprise au sol.
export type Decor = { model: string, x: number, z: number, yaw: number, r: number }

local DECOR_RADIUS: { [string]: number } = {
	tree_round = 4.4,
	tree_pine = 4.4,
	rock_a = 3.3,
	rock_b = 3.2,
	bush = 2.6,
	flower_patch = 2.7,
}

local function decor(model: string, x: number, z: number, yaw: number): Decor
	return { model = model, x = x, z = z, yaw = yaw, r = DECOR_RADIUS[model] }
end

Layout.IslandDecor = {
	-- fond
	decor("tree_round", -38, 35, 20),
	decor("tree_pine", -26, 33, 0),
	decor("tree_round", -13, 36, 200),
	decor("tree_pine", 13, 35, 45),
	decor("tree_round", 27, 33, 110),
	decor("tree_pine", 39, 35, 80),
	decor("rock_a", -32, 39, 0),
	decor("rock_b", 20, 39, 140),
	decor("flower_patch", -19, 29, 30),
	decor("bush", 9, 29, 180),
	decor("flower_patch", -9, 29, 250),
	-- entrée, de part et d'autre de l'arche
	decor("rock_a", -39, -38, 120),
	decor("bush", -29, -38, 0),
	decor("flower_patch", -18, -38, 70),
	decor("bush", 18, -38, 0),
	decor("flower_patch", 29, -38, 160),
	decor("rock_b", 39, -38, 30),
	-- le long de l'allée
	decor("flower_patch", -11, -24, 0),
	decor("bush", 11, -24, -90),
	decor("flower_patch", 11, -8, 90),
	decor("bush", -11, 8, 90),
	decor("rock_b", -11.5, 17, 200),
	decor("flower_patch", 11, 18, 300),
}

Layout.MineDecorDistance = 60

-- Entre les ponts, au-delà des zones de cristaux.
function Layout.mineDecor(): { Decor }
	local list = {}
	for i = 0, 5 do
		local angle = 30 + i * 60
		for _, item in { { if i % 2 == 0 then "rock_a" else "rock_b", 0 }, { "flower_patch", 8 } } do
			local a = math.rad(angle + (item[2] :: number))
			local distance = Layout.MineDecorDistance
			table.insert(list, decor(item[1] :: string, math.cos(a) * distance, math.sin(a) * distance, angle * 3))
		end
	end
	return list
end

local PLOT_COLUMNS = { -22, 22, -36, 36 }
local PLOT_ROWS = { -28, -12, 4, 20 }

-- Emplacement du bâtiment n° index (1..14).
function Layout.plot(index: number): Rect
	local row = (index - 1) // #PLOT_COLUMNS + 1
	local column = (index - 1) % #PLOT_COLUMNS + 1
	return { x = PLOT_COLUMNS[column], z = PLOT_ROWS[row], w = Layout.PlotSize, d = Layout.PlotSize }
end

local function direction(angleDegrees: number): (number, number)
	local a = math.rad(angleDegrees)
	return math.cos(a), math.sin(a)
end

function Layout.islandCenter(slot: number): (number, number)
	local dx, dz = direction((slot - 1) * 360 / Layout.IslandCount)
	return dx * Layout.IslandDistance, dz * Layout.IslandDistance
end

function Layout.islandToWorld(slot: number, lx: number, lz: number): (number, number)
	local dx, dz = direction((slot - 1) * 360 / Layout.IslandCount)
	local cx, cz = Layout.islandCenter(slot)
	return cx + lx * dz + lz * dx, cz - lx * dx + lz * dz
end

function Layout.zoneCenter(index: number, zoneCount: number): (number, number)
	local dx, dz = direction(Layout.ZoneStartAngle + (index - 1) * 360 / zoneCount)
	return dx * Layout.ZoneDistance, dz * Layout.ZoneDistance
end

-- Positions des cristaux relatives au centre de leur zone (un ou deux anneaux).
function Layout.crystalOffsets(count: number): { { x: number, z: number } }
	local offsets = {}
	local inner = if count > 6 then count // 3 else 0
	local outer = count - inner
	for i = 1, outer do
		local dx, dz = direction((i - 1) * 360 / outer)
		local radius = if inner > 0 then 12 else 10
		table.insert(offsets, { x = dx * radius, z = dz * radius })
	end
	for i = 1, inner do
		local dx, dz = direction((i - 0.5) * 360 / inner)
		table.insert(offsets, { x = dx * 4.8, z = dz * 4.8 })
	end
	return offsets
end

return Layout
