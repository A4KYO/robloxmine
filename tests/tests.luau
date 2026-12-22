local passed, failed = 0, 0
local function test(name, fn)
	local ok, err = pcall(fn)
	if ok then passed += 1 else failed += 1; print("ECHEC " .. name .. " : " .. tostring(err)) end
end
local function eq(a, b, msg)
	if a ~= b then error(`{msg or ""} attendu {b}, obtenu {a}`, 2) end
end
local function near(a, b) if math.abs(a - b) > 1e-6 then error(`attendu {b}, obtenu {a}`, 2) end end
local function profile() return SaveData.default() end

test("format", function()
	eq(EconomyRules.format(0), "0"); eq(EconomyRules.format(1500.9), "1 500"); eq(EconomyRules.format(1234567), "1 234 567")
end)
test("vente avec multiplicateur et plafond social", function()
	local p = profile(); p.bag = { quartz = 2, saphir = 1 }
	near(EconomyRules.sell(p, 0), 31); eq(EconomyRules.bagCount(p), 0)
	p.rebirths = 1; p.bag = { quartz = 10 }
	near(EconomyRules.sell(p, 9), 30 * 1.8)
end)
test("batiments dans l'ordre", function()
	local p = profile(); eq((EconomyRules.buyBuilding(p)), false)
	p.coins = 20; eq((EconomyRules.buyBuilding(p)), true); eq(p.buildings, 1); eq(p.coins, 0)
	p.coins = 1e9; for _ = 1, 13 do EconomyRules.buyBuilding(p) end
	eq(p.buildings, 14); eq((EconomyRules.buyBuilding(p)), false)
	near(EconomyRules.income(p, 0), 71.5)
end)
test("boutique", function()
	local p = profile(); p.coins = 270
	eq((EconomyRules.buyPickaxe(p)), true); eq((EconomyRules.buyBackpack(p)), true); eq(p.coins, 0)
	eq(EconomyRules.capacity(p), 25)
	p.coins = 1e9; for _ = 1, 10 do EconomyRules.buyPickaxe(p); EconomyRules.buyBackpack(p) end
	eq(p.pickaxe, 6); eq(p.backpack, 6)
end)
test("renaissance", function()
	local p = profile(); p.coins = 49999; eq((EconomyRules.rebirth(p)), false)
	p.coins = 70000; p.pickaxe = 4; p.buildings = 9; p.bag = { quartz = 3 }; p.collector = 50; p.streak = 3
	eq((EconomyRules.rebirth(p)), true)
	eq(p.coins, 0); eq(p.pickaxe, 1); eq(p.buildings, 0); eq(p.collector, 0); eq(EconomyRules.bagCount(p), 0)
	eq(p.rebirths, 1); eq(p.streak, 3); eq(Economy.rebirthCost(p.rebirths), 100000)
end)
test("collecteur plafonne a 10 min sans rien retirer", function()
	local p = profile(); p.buildings = 1
	EconomyRules.accumulate(p, 0, 10); near(p.collector, 5)
	EconomyRules.accumulate(p, 0, 1e6); near(p.collector, 300)
	p.collector = 390; EconomyRules.accumulate(p, 0, 1); near(p.collector, 390)
	eq(EconomyRules.collect(p), 390); eq(p.coins, 390); near(p.collector, 0)
end)

test("donnees invalides", function()
	for _, raw in { false, 12, "x", {} } do eq(SaveData.sanitize(raw).pickaxe, 1) end
	local p = SaveData.sanitize({
		Pieces = 0 / 0, Renaissances = -4, Pioche = 99, Sac = "3", Serie = 1e99, DernierJour = math.huge,
		Collecteur = -1, Contenu = { quartz = 50, faux = 3, saphir = -2 }, Batiments = "non",
	})
	eq(p.coins, 0); eq(p.rebirths, 0); eq(p.pickaxe, 6); eq(p.backpack, 1); eq(p.streak, 7); eq(p.collector, 0)
	eq(p.bag.quartz, 10); eq(p.bag.faux, nil); eq(p.bag.saphir, nil); eq(p.buildings, 0)
end)
test("batiments : plus long debut valide", function()
	local p = SaveData.sanitize({ Batiments = { "foreuse_manivelle", "chemin_planches", "cabane_mineur", "inconnu" } })
	eq(p.buildings, 2)
end)
test("aller-retour sauvegarde", function()
	local p = profile()
	p.coins, p.rebirths, p.pickaxe, p.backpack, p.buildings, p.collector, p.streak, p.lastDay = 12.5, 2, 3, 2, 5, 7.5, 4, 20000
	p.bag = { quartz = 4, amethyste = 2 }
	local q = SaveData.sanitize(SaveData.serialize(p))
	for k, v in p do if k ~= "bag" then eq((q :: any)[k], v, k) end end
	eq(q.bag.quartz, 4); eq(q.bag.amethyste, 2)
end)

test("serie quotidienne", function()
	local a, d = Daily.status(0, 0, 100, 7); eq(a, true); eq(d, 1)
	a, d = Daily.status(1, 100, 100, 7); eq(a, false); eq(d, 2)
	a, d = Daily.status(1, 100, 101, 7); eq(a, true); eq(d, 2)
	a, d = Daily.status(5, 100, 102, 7); eq(a, true); eq(d, 1)
	a, d = Daily.status(7, 100, 101, 7); eq(a, true); eq(d, 7)
	a = Daily.status(3, 105, 101, 7); eq(a, false)
	eq(Daily.day(86399), 0); eq(Daily.day(86400), 1)
end)

test("partage des degats", function()
	local r = MiningRules.rewarded({ [1] = 75, [2] = 25 }); eq(#r, 2)
	r = MiningRules.rewarded({ [1] = 76, [2] = 24 }); eq(#r, 1); eq(r[1], 1)
	r = MiningRules.rewarded({ [1] = 14, [2] = 14, [3] = 14, [4] = 14, [5] = 13, [6] = 11 }); eq(#r, 1)
	eq(#MiningRules.rewarded({}), 0)
end)
test("cadence : tolerance mais moyenne bornee", function()
	local ok, nextAllowed = MiningRules.cooldown(0, 10, 1); eq(ok, true)
	eq((MiningRules.cooldown(nextAllowed, 10.5, 1)), false)
	ok = MiningRules.cooldown(nextAllowed, 10.85, 1); eq(ok, true)
	local allowed, count, t = 0, 0, 0
	while t < 100 do
		local accepted; accepted, allowed = MiningRules.cooldown(allowed, t, 1)
		if accepted then count += 1 end
		t += 0.01
	end
	assert(count <= 101, "trop de coups : " .. count)
end)

-- Rectangles orientes dans le monde (theoreme des axes separateurs).
local function corners(slot, r)
	local c = {}
	for _, s in { { -1, -1 }, { 1, -1 }, { 1, 1 }, { -1, 1 } } do
		local x, z = Layout.islandToWorld(slot, r.x + s[1] * r.w / 2, r.z + s[2] * r.d / 2)
		table.insert(c, { x, z })
	end
	return c
end
local function overlap(a, b)
	for _, poly in { a, b } do
		for i = 1, 4 do
			local p, q = poly[i], poly[i % 4 + 1]
			local nx, nz = q[2] - p[2], p[1] - q[1]
			local function span(s)
				local lo, hi = math.huge, -math.huge
				for _, v in s do local k = v[1] * nx + v[2] * nz; lo = math.min(lo, k); hi = math.max(hi, k) end
				return lo, hi
			end
			local a0, a1 = span(a); local b0, b1 = span(b)
			if a1 <= b0 + 1e-6 or b1 <= a0 + 1e-6 then return false end
		end
	end
	return true
end
local island = { x = 0, z = 0, w = Layout.IslandWidth, d = Layout.IslandDepth }

test("iles separees entre elles et de la mine", function()
	for a = 1, 6 do
		for b = a + 1, 6 do assert(not overlap(corners(a, island), corners(b, island)), `iles {a} {b}`) end
		assert(Layout.IslandDistance - Layout.IslandDepth / 2 > Layout.MineRadius)
		local x, z = Layout.islandToWorld(a, 0, -Layout.IslandDepth / 2)
		near(math.sqrt(x * x + z * z), Layout.IslandDistance - Layout.IslandDepth / 2)
	end
end)
test("emplacements sans chevauchement", function()
	local rects = { Layout.Spawn, Layout.Collector, Layout.Button, Layout.Path }
	for i = 1, #Economy.Buildings do table.insert(rects, Layout.plot(i)) end
	for i, a in rects do
		assert(math.abs(a.x) + a.w / 2 <= Layout.IslandWidth / 2 and math.abs(a.z) + a.d / 2 <= Layout.IslandDepth / 2, "hors ile " .. i)
		for j = i + 1, #rects do
			local b = rects[j]
			-- L'apparition et le collecteur sont volontairement sur l'allee.
			if not ((i <= 2 and j == 4)) then
				assert(not (math.abs(a.x - b.x) < (a.w + b.w) / 2 and math.abs(a.z - b.z) < (a.d + b.d) / 2), `rectangles {i} {j}`)
			end
		end
	end
end)
test("zones et cristaux", function()
	local n = #Economy.Crystals
	for i = 1, n do
		local x, z = Layout.zoneCenter(i, n)
		assert(math.sqrt(x * x + z * z) + Layout.ZoneRadius <= Layout.MineRadius)
		assert(math.sqrt(x * x + z * z) - Layout.ZoneRadius > Layout.SellSize)
		for j = i + 1, n do
			local u, v = Layout.zoneCenter(j, n)
			assert(math.sqrt((x - u) ^ 2 + (z - v) ^ 2) > 2 * Layout.ZoneRadius)
		end
		local o = Layout.crystalOffsets(Economy.Crystals[i].count)
		eq(#o, Economy.Crystals[i].count)
		for a = 1, #o do
			assert(math.sqrt(o[a].x ^ 2 + o[a].z ^ 2) + 2.3 <= Layout.ZoneRadius)
			for b = a + 1, #o do
				assert(math.sqrt((o[a].x - o[b].x) ^ 2 + (o[a].z - o[b].z) ^ 2) >= 6, `cristaux {i} {a} {b}`)
			end
		end
	end
end)
test("trajet ile -> mine sous 10 s", function()
	local walk = Layout.IslandDistance + Layout.Spawn.z - (Layout.ZoneDistance + Layout.ZoneRadius)
	assert(walk / 16 <= 10, "trajet " .. walk / 16)
end)

test("decor des iles : ni plots, ni allee, ni plateformes, ni arche", function()
	local blocked = { Layout.Path, Layout.Spawn, Layout.Collector, Layout.Button,
		{ x = 0, z = Layout.ArchZ, w = 23, d = 3 } }
	for i = 1, 14 do table.insert(blocked, Layout.plot(i)) end
	for n, item in Layout.IslandDecor do
		assert(item.r, `rayon {item.model}`)
		for _, rect in blocked do
			local dx = math.max(math.abs(item.x - rect.x) - rect.w / 2, 0)
			local dz = math.max(math.abs(item.z - rect.z) - rect.d / 2, 0)
			assert(math.sqrt(dx * dx + dz * dz) >= item.r, `decor {n} {item.model} sur {rect.x},{rect.z}`)
		end
		assert(math.abs(item.x) <= Layout.IslandWidth / 2 - 2 and math.abs(item.z) <= Layout.IslandDepth / 2 - 2, `decor {n} hors ile`)
	end
end)
test("decor de la mine : ni cristaux ni ponts, sur l'ile", function()
	for n, item in Layout.mineDecor() do
		local d = math.sqrt(item.x ^ 2 + item.z ^ 2)
		assert(d + item.r <= Layout.MineRadius, `bord {n}`)
		for i, c in Economy.Crystals do
			local zx, zz = Layout.zoneCenter(i, #Economy.Crystals)
			for _, o in Layout.crystalOffsets(c.count) do
				local dx, dz = item.x - zx - o.x, item.z - zz - o.z
				assert(math.sqrt(dx * dx + dz * dz) >= item.r + 2.3, `cristal {n} {i}`)
			end
		end
		for slot = 1, Layout.IslandCount do
			local cx, cz = Layout.islandCenter(slot)
			local ux, uz = cx / Layout.IslandDistance, cz / Layout.IslandDistance
			if item.x * ux + item.z * uz > 0 then
				assert(math.abs(item.x * uz - item.z * ux) >= item.r + Layout.BridgeWidth / 2, `pont {n} {slot}`)
			end
		end
	end
end)

print(`{passed} reussis, {failed} echecs`)
if failed > 0 then error("tests en echec") end
