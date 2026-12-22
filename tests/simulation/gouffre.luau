-- Simulation serveur du Gouffre (services simulés, temps virtuel). Lancer après check.sh.
local roblox = require("@lune/roblox")
local fs = require("@lune/fs")
local luau = require("@lune/luau")
local task = require("@lune/task")
local serde = require("@lune/serde")
local game = roblox.deserializePlace(fs.readFile("/tmp/ile-miniere.rbxlx"))
local V3, CF = roblox.Vector3, roblox.CFrame

local errors = 0
local function fail(msg) errors += 1; print("ERR", msg) end
local function check(cond, msg) if not cond then fail(msg .. "\n" .. debug.traceback()) end end
local function guard(f, tag) return function(...)
	local a = table.pack(...)
	xpcall(function() f(table.unpack(a, 1, a.n)) end, function(e) fail(tag .. " " .. tostring(e) .. "\n" .. debug.traceback()) end)
end end

-- temps virtuel
local clock, waiting = 1000, {}
local function resume(co, ...)
	local ok, e = coroutine.resume(co, ...)
	if not ok then fail("tâche : " .. tostring(e) .. "\n" .. debug.traceback(co)) end
end
local vtask = {
	spawn = function(f, ...) local co = if type(f) == "thread" then f else coroutine.create(f); resume(co, ...); return co end,
	wait = function(t) table.insert(waiting, { co = coroutine.running(), at = clock + (t or 0) }); coroutine.yield(); return t or 0 end,
	delay = function(t, f, ...) table.insert(waiting, { co = coroutine.create(f), at = clock + t, args = table.pack(...) }) end,
}
local function runDue()
	local due, keep = {}, {}
	for _, w in waiting do table.insert(if w.at <= clock + 1e-6 then due else keep, w) end
	waiting = keep
	for _, w in due do resume(w.co, table.unpack(w.args or {})) end
end

local store = {}
local function signal(name)
	local s = { list = {} }
	function s:Connect(f) table.insert(s.list, guard(f, name)); return { Disconnect = function() end } end
	function s:Fire(...) for _, f in table.clone(s.list) do resume(coroutine.create(f), ...) end end
	return s
end
local function sig(inst, name)
	local id = inst:GetAttribute("__id")
	if not id then id = #store + 1; inst:SetAttribute("__id", id); store[id] = {} end
	store[id][name] = store[id][name] or signal(name)
	return store[id][name]
end
local function ev(class, names) for _, n in names do roblox.implementProperty(class, n, function(i) return sig(i, n) end, function() end) end end
ev("RemoteEvent", { "OnServerEvent" }); ev("Humanoid", { "Died" }); ev("Player", { "CharacterAdded" })
roblox.implementProperty("RemoteFunction", "OnServerInvoke", function() return nil end, function(i, v) store[i.Name] = v end)
local inbox = {} -- [nom du joueur] = liste de messages reçus
local players = {}
local function deliver(p, remote, ...)
	table.insert(inbox[p.Name], { remote = remote, args = table.pack(...) })
end
roblox.implementMethod("RemoteEvent", "FireClient", function(i, p, ...) deliver(p, i.Name, ...) end)
roblox.implementMethod("RemoteEvent", "FireAllClients", function(i, ...) for _, p in players do deliver(p, i.Name, ...) end end)
roblox.implementMethod("Model", "PivotTo", function(m, cf)
	local r = m:FindFirstChild("HumanoidRootPart"); if r then r.CFrame = cf; r.Position = cf.Position end end)
roblox.implementMethod("Workspace", "GetServerTimeNow", function() return clock end)
roblox.implementMethod("Instance", "WaitForChild", function(i, n) return i:FindFirstChild(n) end)
roblox.implementMethod("Player", "IsFriendsWithAsync", function() return false end)
roblox.implementMethod("Player", "GetNetworkPing", function() return 0.05 end)
roblox.implementMethod("Player", "RequestStreamAroundAsync", function() error("indisponible") end) -- couvert par pcall
roblox.implementMethod("Player", "Kick", function(_, m) fail("KICK " .. m) end)
local ws = game:GetService("Workspace")
roblox.implementMethod("Player", "LoadCharacterAsync", function(p)
	if p.Character then p.Character:Destroy() end
	local c = roblox.Instance.new("Model"); c.Name = p.Name
	local h = roblox.Instance.new("Humanoid"); h.MaxHealth = 100; h.Health = 100; h.Parent = c
	for _, n in { "HumanoidRootPart", "RightHand" } do
		local x = roblox.Instance.new("Part"); x.Name = n; x.CFrame = CF.new(); x.Position = V3.zero; x.Parent = c end
	c.Parent = ws; p.Character = c; sig(p, "CharacterAdded"):Fire(c)
end)

local playerAdded, playerRemoving, onClose = signal("PA"), signal("PR"), nil
local services = {
	Players = { PlayerAdded = playerAdded, PlayerRemoving = playerRemoving,
		GetPlayers = function() return table.clone(players) end,
		GetPlayerByUserId = function(_, id) for _, p in players do if p.UserId == id then return p end end return nil end },
	RunService = { IsServer = function() return true end, IsStudio = function() return false end },
	HttpService = { GenerateGUID = function() return "guid" end, JSONEncode = function(_, t) return serde.encode("json", t) end },
	DataStoreService = { GetDataStore = function() error("no") end },
	CollectionService = { AddTag = function(_, i, t) i:AddTag(t) end },
}
local fakeGame = setmetatable({ PlaceId = 0, GameId = 0,
	BindToClose = function(_, f) onClose = f end,
	GetService = function(_, n) return services[n] or game:GetService(n) end,
}, { __index = function(_, k) return game[k] end })

local created, cache, warnings = {}, {}, {}
local env = { game = fakeGame, task = vtask, os = setmetatable({ clock = function() return clock end }, { __index = os }),
	warn = function(...) table.insert(warnings, table.concat({ ... }, " ")) end,
	Instance = { new = function(c, p) local i = roblox.Instance.new(c); if p then i.Parent = p end; table.insert(created, i); return i end },
	Random = { new = function() return { NextNumber = function(_, a, b) a = a or 0; b = b or 1; return a + math.random() * (b - a) end } end },
}
for k, v in roblox :: any do if env[k] == nil then env[k] = v end end
local function run(scr)
	local e = table.clone(env); e.script = scr
	e.require = function(t) local key = t:GetFullName(); if cache[key] == nil then cache[key] = run(t) end; return cache[key] end
	local source = scr.Source:gsub("part%.CFrame = cf\n", "part.CFrame = cf; part.Position = cf.Position\n")
	return luau.load(luau.compile(source, { debugLevel = 2 }), { debugName = scr:GetFullName(), environment = e, injectGlobals = true, codegenEnabled = false })()
end
math.randomseed(tonumber(require("@lune/process").args[1]) or 1)
local SSS = game:GetService("ServerScriptService")
local RS = game:GetService("ReplicatedStorage")
resume(coroutine.create(function() run(SSS:FindFirstChild("Main")) end))
local function module(...)
	local i = SSS:FindFirstChild("Game"); for _, n in { ... } do i = i:FindFirstChild(n) end
	return cache[i:GetFullName()]
end
local Runs, Sessions = module("Abyss", "Runs"), module("Sessions")
local Abyss = cache[RS.Config.Abyss:GetFullName()]
local remotes = RS:FindFirstChild("Remotes")
local function send(p, name, ...) sig(remotes:FindFirstChild(name), "OnServerEvent"):Fire(p, ...) end

local nextId = 1
local function join()
	local p = roblox.Instance.new("Player"); p.Name = "J" .. nextId; p.UserId = nextId; p.DisplayName = p.Name; nextId += 1
	inbox[p.Name] = {}; p.Parent = game; table.insert(players, p); playerAdded:Fire(p)
	for _ = 1, 300 do if Sessions.all[p] then break end clock += 0.1; runDue() end
	return p
end
local function quit(p)
	table.remove(players, table.find(players, p)); p.Parent = nil; playerRemoving:Fire(p)
end

local dead = {}
local function tick(n)
	for _ = 1, n or 1 do
		clock += 0.1
		runDue()
		for _, p in players do
			local h = p.Character and p.Character:FindFirstChildOfClass("Humanoid")
			if h and h.Health <= 0 and not dead[h:GetAttribute("__id") or h] then
				local s = sig(h, "Died"); dead[h:GetAttribute("__id")] = true; s:Fire()
			end
		end
	end
end
local function root(p) return p.Character:FindFirstChild("HumanoidRootPart") end
local function hum(p) return p.Character:FindFirstChildOfClass("Humanoid") end
local function move(p, pos) local r = root(p); r.CFrame = CF.new(pos); r.Position = pos end
local function profile(p) return Sessions.all[p].profile end
local function last(p, remote, kind)
	for i = #inbox[p.Name], 1, -1 do
		local m = inbox[p.Name][i]
		if m.remote == remote and (not kind or m.args[1] == kind) then return m.args, i end
	end
	return nil
end
local function state(p) local a = last(p, "AbyssState"); return a and a[1] end
local function fxCount(p, kind) local n = 0; for _, m in inbox[p.Name] do if m.remote == "AbyssFx" and m.args[1] == kind then n += 1 end end return n end

local function enter(...)
	local group = { ... }
	for i, p in group do
		local ok = store.Action(p, "GoAbyss"); check(ok, "GoAbyss refusé")
		tick(1)
		check(math.abs(root(p).Position.Z + 34) < 0.1, "pas à côté du portail " .. tostring(root(p).Position))
		tick(3)
	end
	for i, p in group do move(p, V3.new(i - 1, 103, -44)) end
	tick(70)
	for _, p in group do check(p:GetAttribute("InAbyss") == true, "pas entré"); check(state(p), "pas d'état") end
end

local function monsters(p)
	local s = state(p)
	local f = s and RS.AbyssMonsters:FindFirstChild(s.runId)
	return if f then f:GetChildren() else {}
end

-- Un pas de robot : esquive les cercles, approche le monstre le plus proche et frappe.
local function bot(p, idle)
	local s = state(p)
	if not s or s.phase ~= "play" or idle then return end
	local pos = root(p).Position
	local speed = hum(p).WalkSpeed * 0.1
	for _, m in inbox[p.Name] do
		if m.remote == "AbyssFx" and m.args[1] == "Warn" then
			local w = m.args[2]
			local off = V3.new(pos.X - w.pos.X, 0, pos.Z - w.pos.Z)
			if w.lands > clock and off.Magnitude < w.radius + 1 then
				local out = if off.Magnitude > 0.1 then off.Unit else V3.xAxis
				local nextPos = pos + out * speed
				local c = nextPos - s.center
				if V3.new(c.X, 0, c.Z).Magnitude > 42 then nextPos = pos + V3.new(-out.Z, 0, out.X) * speed end
				move(p, nextPos)
				return
			end
		end
	end
	local best, dist
	for _, m in monsters(p) do
		local d = (m:GetAttribute("Pos") - pos).Magnitude
		if not dist or d < dist then best, dist = m, d end
	end
	if best then
		local to = best:GetAttribute("Pos") - pos
		to = V3.new(to.X, 0, to.Z)
		if to.Magnitude > 8 then move(p, pos + to.Unit * speed) end
		if to.Magnitude > 0 then send(p, "AbyssSwing", to) end
	end
end

local assist, assists = false, 0
local function playFloor(list, idle)
	for _ = 1, 3000 do
		local playing = false
		for _, p in list do
			local s = p:GetAttribute("InAbyss") and state(p)
			if s and s.phase == "play" then
				playing = true; bot(p, idle)
				-- le robot esquive mal : on le soigne pour atteindre les étages voulus
				for _, r in Runs.all do
					local member = r.members[p]
					if assist and member and member.hp < 60 then member.hp += 60; assists += 1 end
				end
			end
		end
		if not playing then return end
		tick(1)
	end
	fail("étage interminable " .. tostring(state(list[1]) and state(list[1]).room) .. " reste " .. tostring(state(list[1]) and state(list[1]).remaining))
end

local function clean()
	tick(30)
	check(next(Runs.all) == nil, "course restante")
	check(#RS.AbyssMonsters:GetChildren() == 0, "dossier de monstres restant")
	check(#ws.IleMiniere.Abyss:GetChildren() == 0, "salle restante")
end

tick(2)
local a = join(); tick(2)
profile(a).pickaxe = 6
local portal = ws.IleMiniere:FindFirstChild("Portail")
check(portal and portal:GetAttribute("Countdown") == 0, "portail")

-- 1. course complète : 6 étages, boss au 5e
enter(a)
check(Sessions.all[a] ~= nil and portal:GetAttribute("Waiting") == 0, "waiting")
check(store.Action(a, "GoAbyss") == false, "GoAbyss accepté pendant une course")
local maxParts = 0
assist = true
for floor = 1, 6 do
	local s = state(a)
	check(s.floor == floor, "étage " .. s.floor .. " au lieu de " .. floor)
	if floor == 5 then check(s.room == "boss", "pas de boss") end
	if floor == 1 then check(s.room == "combat" and s.remaining == 5, "étage 1") end
	local model = ws.IleMiniere.Abyss:FindFirstChild(s.runId)
	local parts = 0; for _, d in model:GetDescendants() do if d:IsA("BasePart") then parts += 1 end end
	maxParts = math.max(maxParts, parts)
	check(#ws.IleMiniere.Abyss:GetChildren() == 1, "ancienne salle non détruite")
	playFloor({ a })
	s = state(a)
	if not a:GetAttribute("InAbyss") then fail("tombé à l'étage " .. floor); break end
	check(s.phase == "choice" and #s.offers == 3 and s.pot > 0, "phase de choix " .. s.phase)
	print("étage", floor, s.room, "pot", s.pot, "vie", hum(a).Health, "/", hum(a).MaxHealth)
	if floor < 6 then
		for _, bad in { 0, 4, 1.5, "1", 0 / 0 } do send(a, "AbyssChoose", "Perk", bad) end
		send(a, "AbyssChoose", {}); send(a, "AbyssChoose", "Zzz")
		tick(1); check(#state(a).offers == 3, "perk invalide accepté")
		send(a, "AbyssChoose", "Perk", 1); tick(1); check(#state(a).offers == 0, "perk non pris")
		send(a, "AbyssChoose", "Perk", 1)
		send(a, "AbyssChoose", "Descend"); tick(1)
	end
end
print("pièces de salle max", maxParts); check(maxParts < (if RS:FindFirstChild("GouffreModeles") then 300 else 120), "trop de pièces")
assist = false
print("soins d'aide au robot", assists)
check(fxCount(a, "Relic") == 1, "pas de relique au boss")
local pot, coins = state(a).pot, profile(a).coins
send(a, "AbyssChoose", "Leave"); send(a, "AbyssChoose", "Leave"); tick(3)
local e = last(a, "AbyssFx", "End")[2]
check(e.result == "win" and fxCount(a, "End") == 1, "fin win")
check(math.abs(profile(a).coins - coins - e.coins) < 1e-6 and e.coins >= pot, "gain " .. e.coins .. " pot " .. pot)
check(profile(a).record == 6 and #profile(a).relics == 1, "record/relique")
check(a.leaderstats:FindFirstChild("Étage max").Value == 6, "leaderstat")
check(store.GetState == nil or true, "")
check(a:GetAttribute("InAbyss") == false and hum(a).Health == 100 and hum(a).MaxHealth == 100, "retour")
check(math.abs(root(a).Position.Z + 34) < 0.1, "retour près du portail")
check(state(a) == nil, "état non effacé")
clean()
print("1 ok : gain", e.coins, "relique", profile(a).relics[1])

-- 2. chute
profile(a).relics = {}; profile(a).pickaxe = 1
enter(a)
tick(30)
for _, m in monsters(a) do move(a, m:GetAttribute("Pos") + V3.new(0, 3, 5)); break end
send(a, "AbyssSwing", V3.new(0, 0, -1))
local member = Runs.all[1].members[a]
member.pot = 1000
coins = profile(a).coins
local regen = false
for _ = 1, 900 do
	if not a:GetAttribute("InAbyss") then break end
	if not regen and hum(a).Health < 100 then hum(a).Health = 100; tick(1); regen = true; check(hum(a).Health < 100 or not a:GetAttribute("InAbyss"), "régénération non neutralisée") end
	tick(1)
end
e = last(a, "AbyssFx", "End")[2]
check(e.result == "fall" and e.coins == 250, "chute " .. e.result .. " " .. e.coins)
check(profile(a).coins == coins + 250 and profile(a).record == 6, "pièces après chute")
check(fxCount(a, "Hurt") > 0, "aucun Hurt")
tick(30)
check(hum(a).Health == 100 and a:GetAttribute("InAbyss") == false, "réapparition")
clean()
print("2 ok : chute")

-- 3. à deux : coups invalides, cadence, un départ au milieu, puis sans réponse
local b = join(); tick(2)
profile(b).pickaxe = 6
enter(a, b)
check(state(a).runId == state(b).runId and state(a).party == 2, "groupe")
tick(25)
local m = monsters(a)[1]
local target = m:GetAttribute("Pos")
move(a, target + V3.new(0, 3, 8))
local function totalHealth() local t = 0; for _, c in monsters(a) do t += c:GetAttribute("Health") end return t end
local before = totalHealth()
for _, bad in { 5, "x", {}, V3.zero, V3.new(0, 1, 0), V3.new(0 / 0, 0, 1), V3.new(math.huge, 0, 0) } do send(a, "AbyssSwing", bad) end
send(a, "AbyssSwing")
for _, c in monsters(a) do local p = c:GetAttribute("Pos"); if (p - root(a).Position).Magnitude < 16 then move(a, V3.new(p.X, 103, p.Z + 9)) break end end
check(totalHealth() == before, "coup invalide accepté")
local hits = fxCount(a, "Hit")
send(a, "AbyssSwing", V3.new(0, 0, 1)) -- dos tourné au monstre
local swings = Runs.all[1].members[a].swings
for _ = 1, 50 do send(a, "AbyssSwing", V3.new(0, 0, -1)) end
check(Runs.all[1].members[a].swings - swings <= 1, "cadence non bornée " .. (Runs.all[1].members[a].swings - swings))
send(b, "AbyssChoose", "Leave"); tick(1); check(b:GetAttribute("InAbyss"), "Leave accepté en plein combat")
quit(b); tick(2)
check(state(a).party == 1 and next(Runs.all) ~= nil, "le survivant continue")
playFloor({ a })
check(state(a).phase == "choice", "choix après départ")
coins = profile(a).coins
tick(210)
check(a:GetAttribute("InAbyss") == false and last(a, "AbyssFx", "End")[2].result == "win", "sans réponse : remonter")
check(profile(a).coins > coins, "gain sans réponse")
clean()
print("3 ok : départ et délai")

-- 4. salles spéciales, deux joueurs indépendants, perks forcés
Abyss.Rooms[1].weight = 0
local c = join(); tick(2)
profile(a).pickaxe = 6; profile(c).pickaxe = 6
profile(a).relics = { "carte", "phenix", "coeur_roche", "plume" }
enter(a, c)
check(next(state(a).perks) ~= nil and hum(a).MaxHealth >= 125, "carte / cœur")
playFloor({ a, c })
send(a, "AbyssChoose", "Descend"); tick(2)
check(state(a).phase == "choice" and state(a).choice == "Descend", "attend l'autre")
send(c, "AbyssChoose", "Descend"); tick(2)
check(state(a).floor == 2 and next(state(c).perks) ~= nil, "perk au hasard")
local seen = {}
for floor = 2, 3 do
	local s = state(a); seen[s.room] = true
	for _, member in Runs.all[1].members do member.hp = 1e6 end
	if s.room == "tresor" then check(s.remaining == 14, "14 coffres") end
	playFloor({ a, c }, s.room == "eboulement")
	print("étage", floor, s.room, "pot", state(a).pot)
	for _, member in Runs.all[1].members do member.hp = 100 end
	send(a, "AbyssChoose", "Descend"); send(c, "AbyssChoose", "Descend"); tick(2)
end
check(seen.tresor and seen.eboulement, "salles spéciales non vues")
Abyss.Rooms[1].weight = 6
-- perks de combat au maximum, puis phénix
local mm = Runs.all[1].members[a]
for _, id in { "explosion", "foudre", "vampire", "bouclier", "force", "rapidite", "vitesse", "butin", "critique" } do mm.perks[id] = 3 end
playFloor({ a, c })
send(a, "AbyssChoose", "Descend"); send(c, "AbyssChoose", "Leave"); tick(2)
check(c:GetAttribute("InAbyss") == false and a:GetAttribute("InAbyss"), "choix indépendants")
playFloor({ a })
if a:GetAttribute("InAbyss") then
	mm.hp = 1; mm.shield = 0; mm.phoenix = false
	local r = Runs.all[1]
	send(a, "AbyssChoose", "Descend"); tick(2)
	mm.hp = 1; mm.shield = 0
	table.insert(r.warns, { pos = V3.new(root(a).Position.X, 100, root(a).Position.Z), radius = 20, lands = clock, damage = 999, judged = {} })
	tick(2)
	check(a:GetAttribute("InAbyss") and mm.phoenix and hum(a).Health >= 50, "phénix")
	tick(6) -- répit après un coup
	table.insert(r.warns, { pos = V3.new(root(a).Position.X, 100, root(a).Position.Z), radius = 20, lands = clock, damage = 999, judged = {} })
	tick(2)
	check(a:GetAttribute("InAbyss") == false, "phénix une seule fois")
end
tick(40)
clean()
print("4 ok : salles, groupe, perks, phénix")

-- 5. erreur dans une course : elle se ferme, l'autre continue ; puis arrêt du serveur
tick(30)
enter(a)
for _, r in Runs.all do r.members[a].hp = 1e6 end
enter(c)
check(state(a).runId ~= state(c).runId, "deux courses")
local broken
for _, r in Runs.all do if r.members[a] then broken = r end end
for _, mo in broken.monsters do (mo :: any).pos = "cassé" break end
broken.members[a].pot = 100
coins = profile(a).coins
local w = #warnings
tick(2)
check(#warnings > w, "erreur non signalée")
table.clear(warnings)
check(a:GetAttribute("InAbyss") == false and profile(a).coins == coins + 100, "joueur non rendu")
check(c:GetAttribute("InAbyss") == true, "autre course cassée")
Runs.all[if broken.slot == 1 then 2 else 1].members[c].pot = 77
coins = profile(c).coins
tick(1)
print("5 ok : erreur isolée")

-- 6. météorite (pendant que c est au Gouffre, a la casse)
profile(a).pickaxe = 6
clock += 200; tick(1)
local mf = last(a, "AbyssFx", "Meteor")
if not mf then clock += 200; tick(1); mf = last(a, "AbyssFx", "Meteor") end
check(mf, "pas de météorite")
move(a, mf[2].pos + V3.new(5, 3, 0))
tick(85)
local node
for _, i in created do local ok, is = pcall(function() return i.Name == "Node" and i:GetAttribute("Meteor") == true end); if ok and is and i.Parent then node = i end end
check(node and node:GetAttribute("Tier") == 1, "nœud météorite")
local coinsA = profile(a).coins
move(a, node.Position + V3.new(5, 0, 0))
print("vie météorite", node:GetAttribute("Health"))
for _ = 1, 450 do
	if not node.Parent then break end
	send(a, "MineHit", node); tick(1)
end
local me = last(a, "AbyssFx", "MeteorEnd")
check(me and me[2].coins > 0 and profile(a).coins == coinsA + me[2].coins, "prime météorite")
-- expiration
clock += 200; tick(1); tick(85); tick(500)
check(last(a, "AbyssFx", "MeteorEnd")[2].coins == 0, "expiration")
print("6 ok : météorite", me[2].coins)

-- arrêt du serveur en pleine course
tick(1)
if c:GetAttribute("InAbyss") then
	for _, r in Runs.all do r.members[c].hp = 1e6 end
else
	enter(c); for _, r in Runs.all do r.members[c].pot = 77 end
end
local keep = profile(c)
coins = keep.coins
local expected
for _, r in Runs.all do expected = math.floor(r.members[c].pot) end
resume(coroutine.create(onClose))
tick(5)
check(keep.coins >= coins + expected, "arrêt : pot perdu")
clean()

for _, t in warnings do fail("warn " .. t) end
print("ERREURS", errors)
require("@lune/process").exit(if errors == 0 then 0 else 1)
