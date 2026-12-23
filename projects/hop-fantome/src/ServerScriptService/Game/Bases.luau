--!strict
-- Bases des joueurs : attribution, réserve d'âmes, collecte, socles et allers-retours. Règles : docs/BASES.md.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Base = require(ReplicatedStorage.Config.Base)
local Net = require(ReplicatedStorage.Shared.Net)
local Bodies = require(script.Parent.Bodies)
local Economy = require(script.Parent.Economy)
local Plot = require(script.Parent.Logic.Plot)
local Sessions = require(script.Parent.Sessions)

local Bases = {}

local CHECK_EVERY = 0.25
local REFRESH_EVERY = 1
local COLLECT_EVERY = 10 -- en restant sur la dalle
local BUY_EVERY = 0.3
local GO_EVERY = 1
local ARRIVAL = 4 -- studs devant l'entrée

type State = {
	index: number?,
	residents: { string },
	rate: number,
	collectedAt: number,
	boughtAt: number,
	wentAt: number,
}

local states: { [Player]: State } = {}
local owners: { [number]: Player } = {}
local waiting: { Player } = {}
local sinceCheck, sinceRefresh = 0, 0

local function set(player: Player, name: string, value: any)
	if player:GetAttribute(name) ~= value then
		player:SetAttribute(name, value)
	end
end

local function assign(player: Player, index: number)
	owners[index] = player
	states[player].index = index
	set(player, "BaseIndex", index)
end

-- Verse la production depuis `baseAt`. Rien tant que le profil n'est pas chargé.
local function settle(session: Sessions.Session, state: State)
	if not session.loaded then
		return
	end
	local profile = session.profile
	local now = os.time()
	if now > profile.baseAt then
		profile.basePot = Plot.accrue(profile.basePot, state.rate, now - profile.baseAt)
		profile.baseAt = now
	end
end

local function settleIn(session: Sessions.Session, state: State)
	state.residents = Base.residents(session.profile.album, session.profile.slots)
	state.rate = Base.rate(state.residents)
end

local function publish(session: Sessions.Session, state: State)
	local player = session.player
	set(player, "BaseSlots", session.profile.slots)
	set(player, "BaseAnimals", table.concat(state.residents, ","))
	set(player, "BaseRate", math.round(state.rate * 10) / 10)
	set(player, "BasePot", math.floor(session.profile.basePot))
end

function Bases.join(player: Player)
	states[player] = { index = nil, residents = {}, rate = 0, collectedAt = 0, boughtAt = 0, wentAt = 0 }
	local index = Plot.firstFree(owners)
	if index then
		assign(player, index)
	else
		table.insert(waiting, player)
	end
end

-- Profil chargé : les animaux s'installent et le temps passé hors ligne est compté une fois.
function Bases.load(session: Sessions.Session)
	local state = states[session.player]
	if state then
		settleIn(session, state)
		settle(session, state)
		publish(session, state)
		if not state.index then
			Net.Notice:FireClient(session.player, "info", "Toutes les bases sont prises : la prochaine libre sera pour toi.")
		end
	end
end

-- L'album ou les socles ont changé : solde à l'ancien rythme, puis nouveaux résidents.
function Bases.refresh(session: Sessions.Session)
	local state = states[session.player]
	if state and session.loaded then
		settle(session, state)
		settleIn(session, state)
		publish(session, state)
	end
end

-- Départ, avant la sauvegarde : solde la réserve et donne la base au suivant.
function Bases.leave(session: Sessions.Session)
	local player = session.player
	local state = states[player]
	if not state then
		return
	end
	settle(session, state)
	states[player] = nil
	local queued = table.find(waiting, player)
	if queued then
		table.remove(waiting, queued)
	end
	local index = state.index
	if index then
		owners[index] = nil
		set(player, "BaseIndex", nil)
		local following = table.remove(waiting, 1)
		if following then
			assign(following, index)
			Net.Notice:FireClient(following, "bien", "Une base s'est libérée : elle est à toi !")
		end
	end
end

-- Hors série, chargé et sans retour à l'autel en attente.
local function isFree(session: Sessions.Session): boolean
	return session.loaded and not session.closing and not session.run and not session.returning
end

local function collect(session: Sessions.Session, state: State, now: number)
	local profile = session.profile
	local amount = math.floor(profile.basePot)
	if not state.index or amount < 1 or now - state.collectedAt < COLLECT_EVERY or not isFree(session) then
		return
	end
	local feet = Bodies.feet(session.player) -- nil si mort
	if not feet or not Plot.onPad(state.index, feet) then
		return
	end
	state.collectedAt = now
	profile.basePot -= amount
	profile.souls += amount
	publish(session, state)
	Economy.push(session)
	Net.BaseCollected:FireClient(session.player, amount)
end

local function buySlot(player: Player): (boolean, string)
	local session, state = Sessions.get(player), states[player]
	if not session or not state or not session.loaded then
		return false, "Chargement en cours..."
	end
	local now = os.clock()
	if now - state.boughtAt < BUY_EVERY then
		return false, "Doucement !"
	end
	state.boughtAt = now
	if not isFree(session) then
		return false, "Termine d'abord ta série."
	end
	local feet = Bodies.feet(player)
	if not state.index or not feet or not Plot.inside(state.index, feet) then
		return false, "Va dans ta base pour acheter un socle."
	end
	local profile = session.profile
	local cost = Base.slotCost(profile.slots)
	if not cost then
		return false, "Tous tes socles sont débloqués."
	end
	if profile.souls < cost then
		return false, "Pas assez d'âmes."
	end
	profile.souls -= cost
	profile.slots += 1
	Bases.refresh(session)
	Economy.push(session)
	return true, "Nouveau socle débloqué !"
end

local function go(player: Player, toBase: unknown)
	local session, state = Sessions.get(player), states[player]
	if not session or not state or type(toBase) ~= "boolean" then
		return
	end
	local now = os.clock()
	if now - state.wentAt < GO_EVERY then
		return
	end
	if not isFree(session) or session.flying then
		return
	end
	state.wentAt = now
	if not toBase then
		Bodies.toAltar(player)
	elseif state.index then
		local origin = Base.origin(state.index)
		Bodies.teleport(player, (origin * CFrame.new(0, 0, ARRIVAL)).Position, origin.LookVector)
	else
		Net.Notice:FireClient(player, "info", "Toutes les bases sont prises : la prochaine libre sera pour toi.")
	end
end

function Bases.step(dt: number)
	sinceCheck += dt
	sinceRefresh += dt
	if sinceCheck < CHECK_EVERY then
		return
	end
	sinceCheck = 0
	local refresh = sinceRefresh >= REFRESH_EVERY
	if refresh then
		sinceRefresh = 0
	end
	local now = os.clock()
	for player, session in Sessions.all() do
		local state = states[player]
		if not state or not session.loaded or session.closing then
			continue
		end
		if refresh then
			settle(session, state)
			set(player, "BasePot", math.floor(session.profile.basePot))
		end
		collect(session, state, now)
	end
end

function Bases.start()
	Net.BuySlot.OnServerInvoke = buySlot
	Net.GoBase.OnServerEvent:Connect(go)
end

return Bases
